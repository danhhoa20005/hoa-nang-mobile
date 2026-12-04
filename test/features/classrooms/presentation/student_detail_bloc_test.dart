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
import 'package:school_mobile/features/classrooms/presentation/bloc/student_detail_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

final _now = DateTime(2026, 11, 30, 8);
const _detail = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01', className: 'Mầm 1'),
  allergies: ['Đậu phộng'],
  diseaseNote: 'Hen nhẹ',
  authorizedPickers: [AuthorizedPicker(id: 'p1', fullName: 'Nguyễn Văn Bố', phone: '0901234567', relationship: 'Bố')],
);
const _att = AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present');

void main() {
  late _MockStudentRepo studentRepo;
  late _MockAttendanceRepo attRepo;

  setUp(() {
    studentRepo = _MockStudentRepo();
    attRepo = _MockAttendanceRepo();
  });

  StudentDetailBloc build() => StudentDetailBloc(
    getStudentDetail: GetStudentDetail(studentRepo),
    getStudentAttendance: GetStudentAttendance(attRepo),
    clock: () => _now,
  );

  blocTest<StudentDetailBloc, StudentDetailState>(
    'tải song song hồ sơ và điểm danh 30 ngày gần nhất (2026-11-01 → 2026-11-30)',
    setUp: () {
      when(
        () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(
        () => attRepo.getStudentAttendance(
          's1',
          startDateKey: '2026-11-01',
          endDateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_att]));
    },
    build: build,
    act: (b) => b.add(const StudentDetailStarted('s1')),
    verify: (b) {
      expect(b.state.status, LoadStatus.success);
      expect(b.state.detail, _detail);
      expect(b.state.attendanceStatus, LoadStatus.success);
      expect(b.state.attendanceRecords, const [_att]);
    },
  );

  blocTest<StudentDetailBloc, StudentDetailState>(
    'lỗi 403/404 hồ sơ học sinh trả LoadStatus.failure đúng loại',
    setUp: () {
      when(
        () => studentRepo.getStudentDetail('s_other', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NotFoundFailure(message: 'Không tìm thấy học sinh')));
      when(
        () => attRepo.getStudentAttendance(
          's_other',
          startDateKey: '2026-11-01',
          endDateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(ForbiddenFailure()));
    },
    build: build,
    act: (b) => b.add(const StudentDetailStarted('s_other')),
    verify: (b) {
      expect(b.state.status, LoadStatus.failure);
      expect(b.state.failure, isA<NotFoundFailure>());
    },
  );

  blocTest<StudentDetailBloc, StudentDetailState>(
    'lỗi điểm danh độc lập không làm mất hồ sơ, thử lại riêng phần điểm danh thành công',
    setUp: () {
      var attCalls = 0;
      when(
        () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_detail));
      when(
        () => attRepo.getStudentAttendance(
          's1',
          startDateKey: '2026-11-01',
          endDateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        attCalls++;
        return attCalls == 1 ? const Result.failure(NetworkFailure()) : const Result.success([_att]);
      });
    },
    build: build,
    act: (b) async {
      b.add(const StudentDetailStarted('s1'));
      await Future<void>.delayed(Duration.zero);
      expect(b.state.status, LoadStatus.success);
      expect(b.state.attendanceStatus, LoadStatus.failure);
      b.add(const StudentDetailAttendanceRetried());
    },
    verify: (b) {
      expect(b.state.status, LoadStatus.success);
      expect(b.state.attendanceStatus, LoadStatus.success);
      expect(b.state.attendanceRecords, const [_att]);
    },
  );

  test('đổi studentId hủy request cũ và bỏ stale response', () async {
    final slowS1 = Completer<Result<StudentDetail>>();
    Cancellation? cancelS1;
    when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
      cancelS1 = inv.namedArguments[#cancellation] as Cancellation?;
      return slowS1.future;
    });
    when(
      () => attRepo.getStudentAttendance(
        any(),
        startDateKey: any(named: 'startDateKey'),
        endDateKey: any(named: 'endDateKey'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    const detail2 = StudentDetail(
      summary: StudentSummary(id: 's2', fullName: 'Bé Minh Khôi'),
    );
    when(
      () => studentRepo.getStudentDetail('s2', cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(detail2));

    final bloc = build();
    bloc.add(const StudentDetailStarted('s1'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const StudentDetailStarted('s2'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(cancelS1?.isCancelled, isTrue);
    slowS1.complete(const Result.success(_detail));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.detail?.summary.id, 's2');
    await bloc.close();
  });

  test('StudentDetailAttendanceRetried hủy retry cũ khi bấm lại hoặc khi đổi studentId', () async {
    final slowRetry = Completer<Result<List<AttendanceRecord>>>();
    Cancellation? retryCancel;
    when(
      () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success(_detail));
    var attCalls = 0;
    when(
      () => attRepo.getStudentAttendance(
        's1',
        startDateKey: '2026-11-01',
        endDateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) {
      attCalls++;
      if (attCalls == 1) return Future.value(const Result.failure(NetworkFailure()));
      if (attCalls == 2) {
        retryCancel = inv.namedArguments[#cancellation] as Cancellation?;
        return slowRetry.future;
      }
      return Future.value(const Result.success([_att]));
    });

    final bloc = build();
    bloc.add(const StudentDetailStarted('s1'));
    await Future<void>.delayed(const Duration(milliseconds: 10));
    bloc.add(const StudentDetailAttendanceRetried());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const StudentDetailAttendanceRetried());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(retryCancel?.isCancelled, isTrue);
    slowRetry.complete(const Result.failure(ServerFailure()));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.attendanceStatus, LoadStatus.success);
    expect(bloc.state.attendanceRecords, const [_att]);
    await bloc.close();
  });
}
