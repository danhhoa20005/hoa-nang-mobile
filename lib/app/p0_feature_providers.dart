import 'package:flutter_bloc/flutter_bloc.dart';
import '../core/network/api_client.dart';
import '../features/attendance/data/datasources/attendance_remote_data_source.dart';
import '../features/attendance/data/repositories/attendance_repository_impl.dart';
import '../features/attendance/domain/usecases/create_leave_request_usecase.dart';
import '../features/attendance/domain/usecases/get_class_attendance_usecase.dart';
import '../features/attendance/domain/usecases/get_leave_requests_usecase.dart';
import '../features/attendance/domain/usecases/get_student_attendance_usecase.dart';
import '../features/attendance/domain/usecases/submit_bulk_attendance_usecase.dart';
import '../features/attendance/domain/usecases/update_attendance_record_usecase.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/change_password_usecase.dart';
import '../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/classrooms/data/datasources/classroom_remote_data_source.dart';
import '../features/classrooms/data/repositories/classroom_repository_impl.dart';
import '../features/classrooms/domain/usecases/get_assigned_classrooms_usecase.dart';
import '../features/classrooms/domain/usecases/get_classroom_detail_usecase.dart';
import '../features/daily_care/data/datasources/daily_care_remote_data_source.dart';
import '../features/daily_care/data/repositories/daily_care_repository_impl.dart';
import '../features/daily_care/domain/usecases/create_class_announcement_usecase.dart';
import '../features/daily_care/domain/usecases/get_class_announcements_usecase.dart';
import '../features/daily_care/domain/usecases/get_class_care_reports_usecase.dart';
import '../features/daily_care/domain/usecases/get_student_daily_reports_usecase.dart';
import '../features/daily_care/domain/usecases/save_class_care_report_usecase.dart';
import '../features/daily_care/domain/usecases/save_student_daily_report_usecase.dart';
import '../features/notifications/data/datasources/notification_remote_data_source.dart';
import '../features/notifications/data/repositories/notification_repository_impl.dart';
import '../features/notifications/domain/usecases/get_notifications_usecase.dart';
import '../features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import '../features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import '../features/pickup/data/datasources/pickup_remote_data_source.dart';
import '../features/pickup/data/repositories/pickup_repository_impl.dart';
import '../features/pickup/domain/usecases/cancel_pickup_record_usecase.dart';
import '../features/pickup/domain/usecases/confirm_pickup_record_usecase.dart';
import '../features/pickup/domain/usecases/create_pickup_record_usecase.dart';
import '../features/pickup/domain/usecases/get_pickup_records_usecase.dart';
import '../features/students/data/datasources/student_remote_data_source.dart';
import '../features/students/data/repositories/student_repository_impl.dart';
import '../features/students/domain/usecases/get_student_detail_usecase.dart';
import '../features/students/domain/usecases/get_student_transfer_history_usecase.dart';
import '../features/students/domain/usecases/get_students_usecase.dart';
import '../features/students/domain/usecases/update_student_teacher_note_usecase.dart';
import '../features/tuition/data/datasources/tuition_remote_data_source.dart';
import '../features/tuition/data/repositories/tuition_repository_impl.dart';
import '../features/tuition/domain/usecases/get_invoice_adjustments_usecase.dart';
import '../features/tuition/domain/usecases/get_invoice_payments_usecase.dart';
import '../features/tuition/domain/usecases/get_payment_receipt_usecase.dart';
import '../features/tuition/domain/usecases/get_student_tuition_usecase.dart';

/// Nhóm khởi tạo các `RepositoryProvider` cho 8 phân hệ cốt lõi giai đoạn P0
/// (`auth`, `students`, `classrooms`, `attendance`, `daily_care`, `pickup`, `tuition`, `notifications`).
abstract final class P0FeatureProviders {
  static List<RepositoryProvider<dynamic>> build({
    required ApiClient apiClient,
    required AuthRepository authRepo,
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required LogoutUseCase logoutUseCase,
  }) {
    final studentRepo = StudentRepositoryImpl(
      remoteDataSource: StudentRemoteDataSourceImpl(apiClient),
    );
    final classroomRepo = ClassroomRepositoryImpl(
      remoteDataSource: ClassroomRemoteDataSourceImpl(apiClient),
    );
    final attendanceRepo = AttendanceRepositoryImpl(
      remoteDataSource: AttendanceRemoteDataSourceImpl(apiClient),
    );
    final dailyCareRepo = DailyCareRepositoryImpl(
      remoteDataSource: DailyCareRemoteDataSourceImpl(apiClient),
    );
    final pickupRepo = PickupRepositoryImpl(
      remoteDataSource: PickupRemoteDataSourceImpl(apiClient),
    );
    final tuitionRepo = TuitionRepositoryImpl(
      remoteDataSource: TuitionRemoteDataSourceImpl(apiClient),
    );
    final notificationRepo = NotificationRepositoryImpl(
      remoteDataSource: NotificationRemoteDataSourceImpl(apiClient),
    );

    final providers = [
      RepositoryProvider.value(value: LoginUseCase(authRepo)),
      RepositoryProvider.value(value: getCurrentUserUseCase),
      RepositoryProvider.value(value: ChangePasswordUseCase(authRepo)),
      RepositoryProvider.value(value: logoutUseCase),
      RepositoryProvider.value(value: GetStudentsUseCase(studentRepo)),
      RepositoryProvider.value(value: GetStudentDetailUseCase(studentRepo)),
      RepositoryProvider.value(
        value: UpdateStudentTeacherNoteUseCase(studentRepo),
      ),
      RepositoryProvider.value(
        value: GetStudentTransferHistoryUseCase(studentRepo),
      ),
      RepositoryProvider.value(
        value: GetAssignedClassroomsUseCase(classroomRepo),
      ),
      RepositoryProvider.value(value: GetClassroomDetailUseCase(classroomRepo)),
      RepositoryProvider.value(
        value: GetStudentAttendanceUseCase(attendanceRepo),
      ),
      RepositoryProvider.value(
        value: GetClassAttendanceUseCase(attendanceRepo),
      ),
      RepositoryProvider.value(
        value: SubmitBulkAttendanceUseCase(attendanceRepo),
      ),
      RepositoryProvider.value(
        value: UpdateAttendanceRecordUseCase(attendanceRepo),
      ),
      RepositoryProvider.value(value: GetLeaveRequestsUseCase(attendanceRepo)),
      RepositoryProvider.value(
        value: CreateLeaveRequestUseCase(attendanceRepo),
      ),
      RepositoryProvider.value(
        value: GetStudentDailyReportsUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(
        value: SaveStudentDailyReportUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(
        value: GetClassCareReportsUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(
        value: SaveClassCareReportUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(
        value: GetClassAnnouncementsUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(
        value: CreateClassAnnouncementUseCase(dailyCareRepo),
      ),
      RepositoryProvider.value(value: GetPickupRecordsUseCase(pickupRepo)),
      RepositoryProvider.value(value: CreatePickupRecordUseCase(pickupRepo)),
      RepositoryProvider.value(value: CancelPickupRecordUseCase(pickupRepo)),
      RepositoryProvider.value(value: ConfirmPickupRecordUseCase(pickupRepo)),
      RepositoryProvider.value(value: GetStudentTuitionUseCase(tuitionRepo)),
      RepositoryProvider.value(value: GetInvoicePaymentsUseCase(tuitionRepo)),
      RepositoryProvider.value(
        value: GetInvoiceAdjustmentsUseCase(tuitionRepo),
      ),
      RepositoryProvider.value(value: GetPaymentReceiptUseCase(tuitionRepo)),
      RepositoryProvider.value(
        value: GetNotificationsUseCase(notificationRepo),
      ),
      RepositoryProvider.value(
        value: MarkNotificationReadUseCase(notificationRepo),
      ),
      RepositoryProvider.value(
        value: MarkAllNotificationsReadUseCase(notificationRepo),
      ),
    ];
    return providers;
  }
}
