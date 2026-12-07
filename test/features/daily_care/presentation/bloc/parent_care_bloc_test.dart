import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

final _now = DateTime(2026, 11, 30, 10, 0);

const _classReport = ClassCareReport(
  id: 'cr1',
  classroomId: 'c1',
  className: 'Mầm 1',
  dateKey: '2026-11-30',
  content: CareContent(activities: 'Vẽ tranh', meals: 'Ăn hết'),
  studentNotes: [
    StudentCareNote(studentId: 's1', studentName: 'Gia Hân', note: 'Bé ngoan'),
    StudentCareNote(studentId: 's2', studentName: 'Trẻ khác', note: 'Không được lộ'),
  ],
  recordedByName: 'Cô Mai',
);

const _personalReport = StudentDailyReport(
  id: 'dr1',
  dateKey: '2026-11-29',
  content: CareContent(health: 'Khỏe mạnh'),
  recordedByName: 'Cô Mai',
);

void main() {
  late _MockCareRepo repo;

  setUp(() => repo = _MockCareRepo());

  ParentCareBloc build() => ParentCareBloc(
    getClassReports: GetClassCareReports(repo),
    getDailyReports: GetStudentDailyReports(repo),
    now: () => _now,
  );

  group('ParentCareBloc', () {
    blocTest<ParentCareBloc, ParentCareState>(
      'gộp 2 nguồn thành công và chỉ gắn lưu ý riêng đúng studentId',
      setUp: () {
        when(
          () => repo.getClassCareReports('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_classReport]));
        when(
          () => repo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_personalReport]));
      },
      build: build,
      act: (b) => b.add(const ParentCareStudentChanged(studentId: 's1', classroomId: 'c1')),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.filterDateKey, '2026-11-30');
        expect(b.state.timeline.length, 2);
        expect(b.state.timeline.first.dateKey, '2026-11-30');
        expect(b.state.timeline.first.privateNote?.studentId, 's1');
        expect(b.state.timeline.first.privateNote?.note, 'Bé ngoan');
        expect(b.state.lastUpdated, _now);
      },
    );

    blocTest<ParentCareBloc, ParentCareState>(
      'lỗi từng nguồn độc lập: sổ lớp lỗi vẫn hiển thị nhật ký riêng nhưng KHÔNG tăng lastUpdated (PT-04)',
      setUp: () {
        when(
          () => repo.getClassCareReports('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(statusCode: 500)));
        when(
          () => repo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_personalReport]));
      },
      build: build,
      act: (b) => b.add(const ParentCareStudentChanged(studentId: 's1', classroomId: 'c1')),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.classFailure, isA<ServerFailure>());
        expect(b.state.personalFailure, isNull);
        expect(b.state.lastUpdated, isNull);
        expect(b.state.timeline.single.personal?.id, 'dr1');
      },
    );

    blocTest<ParentCareBloc, ParentCareState>(
      'P-04: bảo toàn filterDateKey đã chọn khi đổi con và chặn gọi getStudentDailyReports khi tắt students',
      setUp: () {
        when(
          () => repo.getClassCareReports(any(), cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([_classReport]));
      },
      build: () => ParentCareBloc(
        getClassReports: GetClassCareReports(repo),
        getDailyReports: GetStudentDailyReports(repo),
        now: () => _now,
        isModuleEnabled: (m) => m != 'students',
      ),
      act: (b) async {
        b.add(const ParentCareFilterChanged('2026-11-29'));
        b.add(const ParentCareStudentChanged(studentId: 's1', classroomId: 'c1'));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        b.add(const ParentCareStudentChanged(studentId: 's2', classroomId: 'c1'));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.studentId, 's2');
        expect(b.state.filterDateKey, '2026-11-29');
        expect(b.state.lastUpdated, _now);
        verifyNever(() => repo.getStudentDailyReports(any(), cancellation: any(named: 'cancellation')));
      },
    );

    blocTest<ParentCareBloc, ParentCareState>(
      'cả hai nguồn đều lỗi và chưa có dữ liệu → LoadStatus.failure',
      setUp: () {
        when(
          () => repo.getClassCareReports('c1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
        when(
          () => repo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(NetworkFailure()));
      },
      build: build,
      act: (b) => b.add(const ParentCareStudentChanged(studentId: 's1', classroomId: 'c1')),
      verify: (b) => expect(b.state.status, LoadStatus.failure),
    );

    blocTest<ParentCareBloc, ParentCareState>(
      'đổi con hủy request cũ (Cancellation) và không nhận response cũ',
      setUp: () {
        final slowClass = Completer<Result<List<ClassCareReport>>>();
        final slowDaily = Completer<Result<List<StudentDailyReport>>>();
        when(() => repo.getClassCareReports('c1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slowClass.isCompleted) slowClass.complete(const Result.success([_classReport]));
          });
          return slowClass.future;
        });
        when(() => repo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slowDaily.isCompleted) slowDaily.complete(const Result.success([_personalReport]));
          });
          return slowDaily.future;
        });
        when(
          () => repo.getClassCareReports('c2', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
        when(
          () => repo.getStudentDailyReports('s2', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      act: (b) async {
        b.add(const ParentCareStudentChanged(studentId: 's1', classroomId: 'c1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const ParentCareStudentChanged(studentId: 's2', classroomId: 'c2'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.studentId, 's2');
        expect(b.state.status, LoadStatus.empty);
        expect(b.state.timeline, isEmpty);
      },
    );

    blocTest<ParentCareBloc, ParentCareState>(
      'lọc theo ngày giữ đúng ngày đã chọn',
      build: build,
      seed: () => const ParentCareState(
        studentId: 's1',
        classroomId: 'c1',
        status: LoadStatus.success,
        classReports: [_classReport],
        personalReports: [_personalReport],
      ),
      act: (b) => b.add(const ParentCareFilterChanged('2026-11-29')),
      verify: (b) {
        expect(b.state.visibleDays.length, 1);
        expect(b.state.visibleDays.single.dateKey, '2026-11-29');
      },
    );
  });
}
