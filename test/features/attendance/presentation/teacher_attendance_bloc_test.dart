import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';
import 'package:school_mobile/features/attendance/domain/repositories/attendance_repository.dart';
import 'package:school_mobile/features/attendance/domain/usecases/attendance_usecases.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

final _now = DateTime(2026, 11, 30, 8);
const _s1 = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01');
const _s2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02');
const _rec2 = AttendanceRecord(
  id: 'r2',
  studentId: 's2',
  dateKey: '2026-11-30',
  rawStatus: 'present',
  note: 'Bình thường',
);

void main() {
  late _MockStudentRepo studentRepo;
  late _MockAttendanceRepo attRepo;

  setUpAll(() => registerFallbackValue(AttendanceStatus.present));

  setUp(() {
    studentRepo = _MockStudentRepo();
    attRepo = _MockAttendanceRepo();
  });

  TeacherAttendanceBloc build() => TeacherAttendanceBloc(
    getClassStudents: GetClassStudents(studentRepo),
    getClassAttendance: GetClassAttendance(attRepo),
    saveClassAttendance: SaveClassAttendance(attRepo),
    clock: () => _now,
  );

  void stubClassLoad(String classroomId, List<StudentSummary> students, List<AttendanceRecord> records) {
    when(
      () => studentRepo.getClassStudents(
        classroomId: classroomId,
        search: '',
        page: 1,
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer(
      (_) async => Result.success(StudentPage(items: students, page: 1, hasMore: false, total: students.length)),
    );
    when(
      () => attRepo.getClassAttendance(
        classroomId,
        dateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => Result.success(records));
  }

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'chặn ngày tương lai về hôm nay, Có mặt tất cả chỉ điền bé chưa có trạng thái',
    setUp: () => stubClassLoad('c1', const [_s1, _s2], const [_rec2]),
    build: build,
    act: (b) async {
      b.add(const TeacherAttendanceScopeChanged(classroomId: 'c1', dateKey: '2026-12-15'));
      await Future<void>.delayed(Duration.zero);
      b.add(const TeacherAttendanceAllPresentMarked());
    },
    verify: (b) {
      expect(b.state.dateKey, '2026-11-30');
      expect(b.state.rows[0].draftStatus, AttendanceStatus.present);
      expect(b.state.rows[0].isDirty, isTrue);
      expect(b.state.rows[1].draftStatus, AttendanceStatus.present);
      expect(b.state.rows[1].isDirty, isFalse);
      expect(b.state.dirtyCount, 1);
    },
  );

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'TeacherAttendanceBulkMarkUndone hoàn tác các bé chưa chấm về null',
    build: build,
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      rows: [
        AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present),
        AttendanceRow(student: _s2, record: _rec2, draftStatus: AttendanceStatus.present),
      ],
    ),
    act: (b) => b.add(const TeacherAttendanceBulkMarkUndone({'s1': null})),
    verify: (b) {
      expect(b.state.rows[0].draftStatus, isNull);
      expect(b.state.rows[0].isDirty, isFalse);
      expect(b.state.rows[1].draftStatus, AttendanceStatus.present);
    },
  );

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'lưu diff (bulk tạo mới + PUT sửa cũ), giữ draft cho dòng lỗi và reload từ server',
    setUp: () {
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(StudentPage(items: [_s1, _s2], page: 1, hasMore: false, total: 2)),
      );
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        // Reload sau khi lưu: s1 đã có trên server (r1), s2 giữ nguyên vì PUT lỗi.
        (_) async => const Result.success([
          AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
          _rec2,
        ]),
      );
      when(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          changes: any(named: 'changes'),
        ),
      ).thenAnswer(
        (_) async => const Result.success([
          AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
        ]),
      );
      when(
        () => attRepo.update('r2', status: AttendanceStatus.late, note: 'Muộn xe'),
      ).thenAnswer((_) async => const Result.failure(ServerFailure(message: 'Lỗi cập nhật')));
    },
    build: build,
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      rows: [
        AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present),
        AttendanceRow(student: _s2, record: _rec2, draftStatus: AttendanceStatus.late, draftNote: 'Muộn xe'),
      ],
    ),
    act: (b) => b.add(const TeacherAttendanceSubmitted()),
    verify: (b) {
      expect(b.state.submitStatus, SubmitStatus.failure);
      expect(b.state.outcome?.savedCount, 1);
      expect(b.state.outcome?.failedCount, 1);
      expect(b.state.rowResults['s2']?.status, RowSaveStatus.failed);
      // s1 đã reload từ server (không còn dirty); s2 giữ bản nháp để sửa/gửi lại riêng dòng đó.
      expect(b.state.rows[0].isDirty, isFalse);
      expect(b.state.rows[0].record?.id, 'r1');
      expect(b.state.rows[1].isDirty, isTrue);
      expect(b.state.rows[1].draftStatus, AttendanceStatus.late);
      verify(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          changes: any(named: 'changes'),
        ),
      ).called(1);
      verify(() => attRepo.update('r2', status: AttendanceStatus.late, note: 'Muộn xe')).called(1);
    },
  );

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'chặn double submit bằng droppable(): bấm lưu 2 lần liên tiếp chỉ gọi API 1 lần',
    setUp: () {
      stubClassLoad(
        'c1',
        const [_s1],
        const [AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present')],
      );
      when(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          changes: any(named: 'changes'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return const Result.success([
          AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
        ]);
      });
    },
    build: build,
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      rows: [AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present)],
    ),
    act: (b) {
      b
        ..add(const TeacherAttendanceSubmitted())
        ..add(const TeacherAttendanceSubmitted());
    },
    wait: const Duration(milliseconds: 80),
    verify: (b) {
      expect(b.state.submitStatus, SubmitStatus.success);
      verify(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          changes: any(named: 'changes'),
        ),
      ).called(1);
    },
  );

  blocTest<TeacherAttendanceBloc, TeacherAttendanceState>(
    'timeout khi lưu báo hasUnknown và tải lại dữ liệu thật từ server',
    setUp: () {
      stubClassLoad('c1', const [_s1], const []);
      when(
        () => attRepo.createBulk(
          classroomId: 'c1',
          dateKey: '2026-11-30',
          changes: any(named: 'changes'),
        ),
      ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
    },
    build: build,
    seed: () => const TeacherAttendanceState(
      classroomId: 'c1',
      dateKey: '2026-11-30',
      status: LoadStatus.success,
      rows: [AttendanceRow(student: _s1, draftStatus: AttendanceStatus.present)],
    ),
    act: (b) => b.add(const TeacherAttendanceSubmitted()),
    verify: (b) {
      expect(b.state.outcome?.hasUnknown, isTrue);
      expect(b.state.rowResults['s1']?.status, RowSaveStatus.unknown);
      // B-06: Giữ bản nháp khi timeout và server chưa phản ánh bản ghi để giáo viên không mất dữ liệu nhập.
      expect(b.state.rows.single.isDirty, isTrue);
      expect(b.state.rows.single.draftStatus, AttendanceStatus.present);
    },
  );

  test('đổi lớp nhanh hủy request lớp cũ (stale response không ghi đè lớp mới)', () async {
    final slowClassA = Completer<Result<StudentPage>>();
    Cancellation? classACancel;
    when(
      () => studentRepo.getClassStudents(
        classroomId: 'cA',
        search: '',
        page: 1,
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) {
      classACancel = inv.namedArguments[#cancellation] as Cancellation?;
      return slowClassA.future;
    });
    when(
      () => attRepo.getClassAttendance(
        'cA',
        dateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    stubClassLoad('cB', const [_s2], const []);

    final bloc = build();
    bloc.add(const TeacherAttendanceScopeChanged(classroomId: 'cA', dateKey: '2026-11-30'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const TeacherAttendanceScopeChanged(classroomId: 'cB', dateKey: '2026-11-30'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(classACancel?.isCancelled, isTrue);
    slowClassA.complete(const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.classroomId, 'cB');
    expect(bloc.state.rows.single.student.id, 's2');
    await bloc.close();
  });

  group('Batch 3A regressions (STATE-03 / STATE-02)', () {
    test(
      'STATE-03: bỏ qua reload cùng scope khi đang submitting và không kẹt submitting khi đổi lớp giữa reload sau lưu',
      () async {
        final postSaveReload = Completer<Result<StudentPage>>();
        var loadCalls = 0;
        when(
          () => studentRepo.getClassStudents(
            classroomId: 'c1',
            search: '',
            page: 1,
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) {
          loadCalls++;
          if (loadCalls == 1) {
            return Future.value(const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
          }
          return postSaveReload.future;
        });
        when(
          () => attRepo.getClassAttendance(
            'c1',
            dateKey: '2026-11-30',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([]));
        final saveCompleter = Completer<Result<List<AttendanceRecord>>>();
        when(
          () => attRepo.createBulk(
            classroomId: 'c1',
            dateKey: '2026-11-30',
            changes: any(named: 'changes'),
          ),
        ).thenAnswer((_) => saveCompleter.future);
        stubClassLoad('c2', const [_s2], const []);

        final bloc = build();
        bloc.add(const TeacherAttendanceScopeChanged(classroomId: 'c1', dateKey: '2026-11-30'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc
          ..add(const TeacherAttendanceStatusChanged('s1', AttendanceStatus.present))
          ..add(const TeacherAttendanceSubmitted());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.isSubmitting, isTrue);

        // Reload cùng scope khi đang lưu phải bị bỏ qua (không tăng loadCalls).
        bloc.add(const TeacherAttendanceRefreshed());
        await Future<void>.delayed(Duration.zero);
        expect(loadCalls, 1);

        // Lưu xong, đang reload sau lưu thì đổi sang lớp c2 → không kẹt submitStatus=submitting.
        saveCompleter.complete(
          const Result.success([
            AttendanceRecord(id: 'r1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present'),
          ]),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const TeacherAttendanceScopeChanged(classroomId: 'c2', dateKey: '2026-11-30'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        postSaveReload.complete(const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.classroomId, 'c2');
        expect(bloc.state.submitStatus, SubmitStatus.idle);
        expect(bloc.state.isSubmitting, isFalse);

        // TeacherAttendanceScopeCleared xóa sạch dữ liệu lớp cũ.
        bloc.add(const TeacherAttendanceScopeCleared());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.classroomId, isNull);
        expect(bloc.state.rows, isEmpty);
        await bloc.close();
      },
    );
  });
}
