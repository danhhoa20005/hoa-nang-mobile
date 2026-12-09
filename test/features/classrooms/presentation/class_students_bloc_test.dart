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
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_students_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAttendanceRepo extends Mock implements AttendanceRepository {}

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

final _now = DateTime(2026, 11, 30, 8);
const _s1 = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', studentCode: 'HS01');
const _s2 = StudentSummary(id: 's2', fullName: 'Bé Minh Khôi', studentCode: 'HS02');
const _s3 = StudentSummary(id: 's3', fullName: 'Bé Bảo An', studentCode: 'HS03');
const _att1 = AttendanceRecord(id: 'a1', studentId: 's1', dateKey: '2026-11-30', rawStatus: 'present');
const _att2 = AttendanceRecord(id: 'a2', studentId: 's2', dateKey: '2026-11-30', rawStatus: 'absent');

void main() {
  late _MockStudentRepo studentRepo;
  late _MockAttendanceRepo attRepo;
  late _MockClassroomRepo classroomRepo;

  setUp(() {
    studentRepo = _MockStudentRepo();
    attRepo = _MockAttendanceRepo();
    classroomRepo = _MockClassroomRepo();
  });

  ClassStudentsBloc build({Duration debounce = const Duration(milliseconds: 25), bool withDietary = false}) =>
      ClassStudentsBloc(
        getClassStudents: GetClassStudents(studentRepo),
        getClassAttendance: GetClassAttendance(attRepo),
        getDietaryAlerts: withDietary ? GetClassroomDietaryAlertMap(classroomRepo) : null,
        clock: () => _now,
        debounceDuration: debounce,
      );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'tải danh sách lớp kết hợp điểm danh hôm nay và lọc theo chip trạng thái',
    setUp: () {
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(StudentPage(items: [_s1, _s2], page: 1, hasMore: true, total: 3)));
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_att1, _att2]));
    },
    build: build,
    act: (b) async {
      b.add(const ClassStudentsScopeChanged('c1'));
      await Future<void>.delayed(Duration.zero);
      b.add(const ClassStudentsFilterChanged(AttendanceStatusFilter.absent));
    },
    verify: (b) {
      expect(b.state.status, LoadStatus.success);
      expect(b.state.countFor(AttendanceStatusFilter.all), 2);
      expect(b.state.countFor(AttendanceStatusFilter.present), 1);
      expect(b.state.countFor(AttendanceStatusFilter.absent), 1);
      expect(b.state.visibleStudents, const [_s2]);
    },
  );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'tải kèm map cảnh báo dị ứng/y tế của lớp và đánh dấu createForbidden khi 403',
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
      ).thenAnswer((_) async => const Result.success([_att1]));
      when(() => classroomRepo.getClassroomDietaryAlertMap('c1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success({
          's1': ClassroomStudentDietFlag(allergensSummary: 'Tôm, Sữa bò', hasMedicalNote: true),
        }),
      );
    },
    build: () => build(withDietary: true),
    act: (b) async {
      b.add(const ClassStudentsScopeChanged('c1'));
      await Future<void>.delayed(Duration.zero);
      b.add(const ClassStudentsCreateForbiddenMarked());
    },
    verify: (b) {
      expect(b.state.dietFlagFor('s1')?.allergensSummary, 'Tôm, Sữa bò');
      expect(b.state.dietFlagFor('s1')?.hasMedicalNote, isTrue);
      expect(b.state.dietFlagFor('s2'), isNull);
      expect(b.state.createForbidden, isTrue);
    },
  );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'tìm kiếm có debounce + restartable: gõ liên tiếp chỉ gửi từ khóa cuối cùng',
    setUp: () {
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: any(named: 'search'),
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
    },
    build: build,
    seed: () => const ClassStudentsState(classroomId: 'c1', status: LoadStatus.success, students: [_s1, _s2]),
    act: (b) {
      b
        ..add(const ClassStudentsSearchChanged('g'))
        ..add(const ClassStudentsSearchChanged('gi'))
        ..add(const ClassStudentsSearchChanged('gia han'));
    },
    wait: const Duration(milliseconds: 60),
    verify: (b) {
      expect(b.state.search, 'gia han');
      verify(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: 'gia han',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
      verifyNever(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: 'g',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      );
    },
  );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'phân trang load more (droppable) nối thêm trang 2, bỏ trùng và chặn bấm đúp',
    setUp: () {
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return const Result.success(StudentPage(items: [_s2, _s3], page: 2, hasMore: false, total: 3));
      });
    },
    build: build,
    seed: () => const ClassStudentsState(
      classroomId: 'c1',
      status: LoadStatus.success,
      students: [_s1, _s2],
      page: 1,
      hasMore: true,
      total: 3,
    ),
    act: (b) {
      b
        ..add(const ClassStudentsNextPageRequested())
        ..add(const ClassStudentsNextPageRequested());
    },
    wait: const Duration(milliseconds: 60),
    verify: (b) {
      expect(b.state.students, const [_s1, _s2, _s3]);
      expect(b.state.page, 2);
      expect(b.state.hasMore, isFalse);
      verify(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 2,
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1);
    },
  );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'lỗi điểm danh hôm nay không che danh sách học sinh (vẫn hiển thị học sinh + attendanceFailure)',
    setUp: () {
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
    },
    build: build,
    act: (b) => b.add(const ClassStudentsScopeChanged('c1')),
    verify: (b) {
      expect(b.state.status, LoadStatus.success);
      expect(b.state.students, const [_s1]);
      expect(b.state.attendanceFailure, const NetworkFailure());
      expect(b.state.lastUpdated, isNull);
    },
  );

  blocTest<ClassStudentsBloc, ClassStudentsState>(
    'T-04: lỗi nguồn dị ứng ghi nhận dietaryFailure độc lập với attendanceFailure và xóa sạch khi refresh thành công',
    setUp: () {
      var calls = 0;
      when(
        () => studentRepo.getClassStudents(
          classroomId: 'c1',
          search: '',
          page: 1,
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
      when(
        () => attRepo.getClassAttendance(
          'c1',
          dateKey: '2026-11-30',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_att1]));
      when(() => classroomRepo.getClassroomDietaryAlertMap('c1', cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async {
            calls++;
            return calls == 1
                ? const Result.failure(ServerFailure(message: 'Dị ứng tạm lỗi'))
                : const Result.success({'s1': ClassroomStudentDietFlag(allergensSummary: 'Tôm')});
          });
    },
    build: () => build(withDietary: true),
    act: (b) async {
      b.add(const ClassStudentsScopeChanged('c1'));
      await Future<void>.delayed(Duration.zero);
      expect(b.state.dietaryFailure, isA<ServerFailure>());
      expect(b.state.attendanceFailure, isNull);
      expect(b.state.lastUpdated, isNull);
      b.add(const ClassStudentsRefreshed());
    },
    verify: (b) {
      expect(b.state.dietaryFailure, isNull);
      expect(b.state.dietFlagFor('s1')?.allergensSummary, 'Tôm');
      expect(b.state.lastUpdated, _now);
    },
  );

  test('đổi lớp nhanh hủy request lớp cũ và bỏ stale response', () async {
    final slowA = Completer<Result<StudentPage>>();
    Cancellation? cancelA;
    when(
      () => studentRepo.getClassStudents(
        classroomId: 'cA',
        search: '',
        page: 1,
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((inv) {
      cancelA = inv.namedArguments[#cancellation] as Cancellation?;
      return slowA.future;
    });
    when(
      () => attRepo.getClassAttendance(
        'cA',
        dateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));
    when(
      () => studentRepo.getClassStudents(
        classroomId: 'cB',
        search: '',
        page: 1,
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(StudentPage(items: [_s3], page: 1, hasMore: false, total: 1)));
    when(
      () => attRepo.getClassAttendance(
        'cB',
        dateKey: '2026-11-30',
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success([]));

    final bloc = build();
    bloc.add(const ClassStudentsScopeChanged('cA'));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const ClassStudentsScopeChanged('cB'));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(cancelA?.isCancelled, isTrue);
    slowA.complete(const Result.success(StudentPage(items: [_s1], page: 1, hasMore: false, total: 1)));
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(bloc.state.classroomId, 'cB');
    expect(bloc.state.students, const [_s3]);
    await bloc.close();
  });
}
