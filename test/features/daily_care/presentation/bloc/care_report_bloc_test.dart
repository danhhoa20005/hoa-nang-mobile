import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/entities/class_care_report.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/entities/classroom_announcement.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/entities/student_daily_report.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/usecases/get_class_care_reports_usecase.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/usecases/get_student_daily_reports_usecase.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/usecases/save_class_care_report_usecase.dart';
import 'package:hoa_nang_mobile/features/daily_care/domain/usecases/save_student_daily_report_usecase.dart';
import 'package:hoa_nang_mobile/features/daily_care/presentation/bloc/care_report/care_report_bloc.dart';
import 'package:hoa_nang_mobile/features/daily_care/presentation/bloc/care_report/care_report_event.dart';
import 'package:hoa_nang_mobile/features/daily_care/presentation/bloc/care_report/care_report_state.dart';

class _FakeDailyCareRepository implements DailyCareRepository {
  @override
  Future<List<StudentDailyReport>> getStudentDailyReports(
    String studentId,
  ) async => const [];

  @override
  Future<StudentDailyReport> saveStudentDailyReport({
    required String studentId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
  }) async {
    return StudentDailyReport(
      id: 'sdr_01',
      reportDate: reportDate,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
      recordedByName: 'Cô Trần Thu Hà',
    );
  }

  @override
  Future<List<ClassCareReport>> getClassCareReports({
    String? classroomId,
  }) async => const [];

  @override
  Future<ClassCareReport> saveClassCareReport({
    required String classroomId,
    required String reportDate,
    required String activities,
    required String meals,
    required String sleep,
    required String health,
    List<StudentPrivateNote> studentNotes = const [],
  }) async {
    return ClassCareReport(
      id: 'ccr_01',
      classroomId: classroomId,
      className: 'Lớp Mầm 1',
      reportDate: reportDate,
      dateKey: reportDate,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
      recordedByName: 'Cô Trần Thu Hà',
      studentNotes: studentNotes,
    );
  }

  @override
  Future<List<ClassroomAnnouncement>> getClassAnnouncements({
    String? classroomId,
  }) => throw UnimplementedError();

  @override
  Future<ClassroomAnnouncement> createClassAnnouncement({
    required String classroomId,
    required String title,
    required String content,
  }) => throw UnimplementedError();
}

void main() {
  group(
    'CareReportBloc — Sổ chăm sóc cá nhân & sổ chăm sóc lớp (M2-07, M3-04)',
    () {
      late _FakeDailyCareRepository repo;
      late CareReportBloc bloc;

      setUp(() {
        repo = _FakeDailyCareRepository();
        bloc = CareReportBloc(
          getStudentDailyReportsUseCase: GetStudentDailyReportsUseCase(repo),
          getClassCareReportsUseCase: GetClassCareReportsUseCase(repo),
          saveStudentDailyReportUseCase: SaveStudentDailyReportUseCase(repo),
          saveClassCareReportUseCase: SaveClassCareReportUseCase(repo),
          initialClassroomId: 'cls_mam_1',
        );
      });

      tearDown(() => bloc.close());

      blocTest<CareReportBloc, CareReportState>(
        'chặn lưu sổ chăm sóc nếu ngày báo cáo nằm ở tương lai',
        build: () => bloc,
        act: (b) {
          b.add(
            const CareReportFieldChanged(
              classroomId: 'cls_mam_1',
              reportDate: '2099-12-31',
              activities: 'Tập thể dục buổi sáng',
              meals: 'Ăn hết suất cháo cá hồi',
              sleep: 'Ngủ trưa 2 tiếng ngon giấc',
              health: 'Sức khỏe bình thường',
            ),
          );
          b.add(const CareReportSubmitted());
        },
        verify: (b) {
          expect(b.state.submissionStatus, CareReportSubmissionStatus.failure);
          expect(
            b.state.errorMessage,
            'Không được ghi sổ chăm sóc cho ngày trong tương lai.',
          );
        },
      );

      blocTest<CareReportBloc, CareReportState>(
        'lưu thành công sổ chăm sóc lớp kèm lưu ý riêng từng trẻ',
        build: () => bloc,
        act: (b) {
          b.add(
            const CareReportFieldChanged(
              classroomId: 'cls_mam_1',
              reportDate: '2026-10-29',
              activities: 'Vẽ tranh gia đình',
              meals: 'Ăn hết suất cơm trưa',
              sleep: 'Ngủ ngoan từ 11h30 đến 14h00',
              health: 'Bình thường',
            ),
          );
          b.add(
            const CareReportPrivateNoteUpserted(
              studentId: 'st_01',
              studentName: 'Bé Minh An',
              note: 'Bé uống thêm 150ml sữa chiều',
            ),
          );
          b.add(const CareReportSubmitted());
        },
        verify: (b) {
          expect(b.state.submissionStatus, CareReportSubmissionStatus.success);
          expect(b.state.classReports.length, 1);
          expect(b.state.classReports.first.studentNotes.length, 1);
        },
      );
    },
  );
}
