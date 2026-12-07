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
import 'package:school_mobile/features/health/presentation/bloc/student_health_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockCareRepo extends Mock implements DailyCareRepository {}

final _now = DateTime(2026, 11, 30, 9, 0);

StudentDetail _detail(String id, String name) => StudentDetail(
  summary: StudentSummary(id: id, fullName: name, studentCode: 'HS01', className: 'Lớp Mầm 1'),
  address: 'Số 10 Cầu Giấy',
  bloodType: 'O+',
  allergies: const ['Tôm'],
  growthRecords: [
    GrowthRecord(date: DateTime(2026, 9, 1), heightCm: 95, weightKg: 14.2),
    GrowthRecord(date: DateTime(2026, 11, 1), heightCm: 97.5, weightKg: 15.0),
  ],
  vaccinations: [VaccinationRecord(name: 'Cúm mùa', date: DateTime(2026, 10, 1))],
  emergencyContactName: 'Mẹ bé',
  emergencyContactPhone: '0901234567',
);

void main() {
  late _MockStudentRepo repo;

  setUp(() => repo = _MockStudentRepo());

  StudentHealthBloc build() => StudentHealthBloc(GetStudentDetail(repo), clock: () => _now);

  group('StudentHealthBloc', () {
    blocTest<StudentHealthBloc, StudentHealthState>(
      'tải thành công → loading rồi success với detail và lastUpdated',
      setUp: () => when(
        () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => Result.success(_detail('s1', 'Bé A'))),
      build: build,
      act: (b) => b.add(const StudentHealthRequested('s1')),
      expect: () => [
        const StudentHealthState(status: LoadStatus.loading, studentId: 's1'),
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: _detail('s1', 'Bé A'),
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<StudentHealthBloc, StudentHealthState>(
      'lỗi mạng khi tải lần đầu → failure',
      setUp: () => when(
        () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      act: (b) => b.add(const StudentHealthRequested('s1')),
      expect: () => [
        const StudentHealthState(status: LoadStatus.loading, studentId: 's1'),
        const StudentHealthState(status: LoadStatus.failure, studentId: 's1', failure: NetworkFailure()),
      ],
    );

    blocTest<StudentHealthBloc, StudentHealthState>(
      'refresh lỗi khi đã có dữ liệu → giữ detail, status=success, đặt failure để hiện SnackBar',
      setUp: () => when(
        () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => StudentHealthState(
        status: LoadStatus.success,
        studentId: 's1',
        detail: _detail('s1', 'Bé A'),
        lastUpdated: _now,
      ),
      act: (b) => b.add(const StudentHealthRefreshed('s1')),
      expect: () => [
        StudentHealthState(
          status: LoadStatus.refreshing,
          studentId: 's1',
          detail: _detail('s1', 'Bé A'),
          lastUpdated: _now,
        ),
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: _detail('s1', 'Bé A'),
          failure: const NetworkFailure(),
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<StudentHealthBloc, StudentHealthState>(
      'đổi con liên tiếp → hủy request cũ (Cancellation) và không ghi đè sang con mới',
      setUp: () {
        when(() => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) async {
          final cancel = inv.namedArguments[#cancellation] as Cancellation?;
          await Future<void>.delayed(const Duration(milliseconds: 50));
          if (cancel?.isCancelled ?? false) return const Result.failure(CancelledFailure());
          return Result.success(_detail('s1', 'Bé A'));
        });
        when(() => repo.getStudentDetail('s2', cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return Result.success(_detail('s2', 'Bé B'));
        });
      },
      build: build,
      act: (b) async {
        b.add(const StudentHealthRequested('s1'));
        await Future<void>.delayed(const Duration(milliseconds: 5));
        b.add(const StudentHealthRequested('s2'));
      },
      wait: const Duration(milliseconds: 80),
      expect: () => [
        const StudentHealthState(status: LoadStatus.loading, studentId: 's1'),
        const StudentHealthState(status: LoadStatus.loading, studentId: 's2'),
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's2',
          detail: _detail('s2', 'Bé B'),
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<StudentHealthBloc, StudentHealthState>(
      'STT 17: tải song song chi tiết học sinh và lịch sử chuyển lớp',
      setUp: () {
        when(
          () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(_detail('s1', 'Bé A')));
        when(() => repo.getStudentTransferHistory('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success([
            StudentTransferRecord(
              id: 'tr-1',
              fromClassName: 'Lớp Mầm 1',
              toClassName: 'Lớp Chồi 1',
              schoolYear: '2026-2027',
              effectiveDate: DateTime(2026, 9, 5),
            ),
          ]),
        );
      },
      build: () => StudentHealthBloc(
        GetStudentDetail(repo),
        getTransferHistory: GetStudentTransferHistory(repo),
        clock: () => _now,
      ),
      act: (b) => b.add(const StudentHealthRequested('s1')),
      expect: () => [
        const StudentHealthState(
          status: LoadStatus.loading,
          transferHistoryStatus: LoadStatus.loading,
          studentId: 's1',
        ),
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: _detail('s1', 'Bé A'),
          transferHistory: [
            StudentTransferRecord(
              id: 'tr-1',
              fromClassName: 'Lớp Mầm 1',
              toClassName: 'Lớp Chồi 1',
              schoolYear: '2026-2027',
              effectiveDate: DateTime(2026, 9, 5),
            ),
          ],
          transferHistoryStatus: LoadStatus.success,
          lastUpdated: _now,
        ),
      ],
    );

    blocTest<StudentHealthBloc, StudentHealthState>(
      'STT 17: lỗi 403/mạng ở API transfer-history không làm hỏng trang hồ sơ học sinh',
      setUp: () {
        when(
          () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(_detail('s1', 'Bé A')));
        when(
          () => repo.getStudentTransferHistory('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.failure(ForbiddenFailure()));
      },
      build: () => StudentHealthBloc(
        GetStudentDetail(repo),
        getTransferHistory: GetStudentTransferHistory(repo),
        clock: () => _now,
      ),
      act: (b) => b.add(const StudentHealthRequested('s1')),
      expect: () => [
        const StudentHealthState(
          status: LoadStatus.loading,
          transferHistoryStatus: LoadStatus.loading,
          studentId: 's1',
        ),
        StudentHealthState(
          status: LoadStatus.success,
          studentId: 's1',
          detail: _detail('s1', 'Bé A'),
          transferHistoryStatus: LoadStatus.failure,
          transferHistoryFailure: const ForbiddenFailure(),
          lastUpdated: _now,
        ),
      ],
    );

    test(
      'P-08: tải độc lập ghi nhận sức khỏe hôm nay, tôn trọng cổng daily_care và lỗi độc lập không phá detail',
      () async {
        final careRepo = _MockCareRepo();
        when(
          () => repo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => Result.success(_detail('s1', 'Bé A')));
        when(() => careRepo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => Result.success([
            const StudentDailyReport(
              id: 'dr-old',
              dateKey: '2026-11-29',
              content: CareContent(health: 'Hôm qua ho nhẹ'),
            ),
            StudentDailyReport(
              id: 'dr-today',
              dateKey: '2026-11-30',
              content: const CareContent(health: 'Sáng nay tỉnh táo, thân nhiệt 36.7°C'),
              recordedByName: 'Cô Mai',
              sentAt: DateTime.utc(2026, 11, 30, 2, 0),
            ),
          ]),
        );

        final bloc = StudentHealthBloc(
          GetStudentDetail(repo),
          getDailyReports: GetStudentDailyReports(careRepo),
          clock: () => DateTime.utc(2026, 11, 30, 3, 0),
        );
        bloc.add(const StudentHealthRequested('s1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.todayHealthStatus, LoadStatus.success);
        expect(bloc.state.todayHealthReport?.content.health, 'Sáng nay tỉnh táo, thân nhiệt 36.7°C');
        expect(bloc.state.lastUpdated, DateTime.utc(2026, 11, 30, 3, 0));
        await bloc.close();

        // Khi daily_care tắt -> không gọi getStudentDailyReports.
        clearInteractions(careRepo);
        final gatedBloc = StudentHealthBloc(
          GetStudentDetail(repo),
          getDailyReports: GetStudentDailyReports(careRepo),
          isModuleEnabled: (m) => m != 'daily_care',
          clock: () => DateTime.utc(2026, 11, 30, 3, 0),
        );
        gatedBloc.add(const StudentHealthRequested('s1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        verifyNever(() => careRepo.getStudentDailyReports(any(), cancellation: any(named: 'cancellation')));
        await gatedBloc.close();
      },
    );
  });
}
