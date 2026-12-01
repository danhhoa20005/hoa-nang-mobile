import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/student_daily_report_bloc.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

void main() {
  late _MockCareRepo repo;

  setUpAll(() => registerFallbackValue(const CareContent()));
  setUp(() => repo = _MockCareRepo());

  StudentDailyReportBloc build() =>
      StudentDailyReportBloc(getReports: GetStudentDailyReports(repo), saveReport: SaveStudentDailyReport(repo));

  group('StudentDailyReportBloc', () {
    blocTest<StudentDailyReportBloc, StudentDailyReportState>(
      'tải nhật ký đã có đúng ngày và lưu thành công',
      setUp: () {
        when(() => repo.getStudentDailyReports('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success([
            StudentDailyReport(
              id: 'd1',
              dateKey: '2026-11-30',
              content: CareContent(sleep: 'Ngủ ngon'),
            ),
          ]),
        );
        when(
          () => repo.saveStudentDailyReport(
            studentId: 's1',
            dateKey: '2026-11-30',
            content: any(named: 'content'),
          ),
        ).thenAnswer((_) async => const Result.success('Đã lưu'));
      },
      build: build,
      act: (b) async {
        b.add(const StudentDailyReportStarted(studentId: 's1', dateKey: '2026-11-30'));
        await Future<void>.delayed(const Duration(milliseconds: 15));
        b.add(const StudentDailyReportSubmitted(CareContent(sleep: 'Ngủ 2 tiếng')));
      },
      wait: const Duration(milliseconds: 30),
      verify: (b) {
        expect(b.state.existing?.content.sleep, 'Ngủ ngon');
        expect(b.state.submitStatus, SubmitStatus.success);
      },
    );

    blocTest<StudentDailyReportBloc, StudentDailyReportState>(
      'nội dung rỗng → ValidationFailure(CARE_EMPTY), không gọi API',
      build: build,
      seed: () => const StudentDailyReportState(studentId: 's1', dateKey: '2026-11-30', status: LoadStatus.success),
      act: (b) => b.add(const StudentDailyReportSubmitted(CareContent())),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.failure);
        expect(b.state.submitFailure, const ValidationFailure(code: 'CARE_EMPTY'));
        verifyNever(
          () => repo.saveStudentDailyReport(
            studentId: any(named: 'studentId'),
            dateKey: any(named: 'dateKey'),
            content: any(named: 'content'),
          ),
        );
      },
    );

    blocTest<StudentDailyReportBloc, StudentDailyReportState>(
      'bấm lưu liên tiếp bị chặn bởi droppable',
      setUp: () {
        when(
          () => repo.saveStudentDailyReport(
            studentId: 's1',
            dateKey: '2026-11-30',
            content: any(named: 'content'),
          ),
        ).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 25));
          return const Result.success('OK');
        });
      },
      build: build,
      seed: () => const StudentDailyReportState(studentId: 's1', dateKey: '2026-11-30', status: LoadStatus.success),
      act: (b) {
        b
          ..add(const StudentDailyReportSubmitted(CareContent(health: 'Tốt')))
          ..add(const StudentDailyReportSubmitted(CareContent(health: 'Tốt')));
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(
        () => repo.saveStudentDailyReport(
          studentId: 's1',
          dateKey: '2026-11-30',
          content: any(named: 'content'),
        ),
      ).called(1),
    );
  });
}
