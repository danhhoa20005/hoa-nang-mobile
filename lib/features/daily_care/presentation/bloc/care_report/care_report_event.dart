import 'package:equatable/equatable.dart';

/// Tập hợp các sự kiện của [CareReportBloc] quản lý Sổ chăm sóc cá nhân và lớp học.
sealed class CareReportEvent extends Equatable {
  const CareReportEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu tải danh sách sổ chăm sóc cá nhân và/hoặc sổ chăm sóc lớp.
///
/// - **Nguồn kích hoạt**: Khởi tạo từ [DailyCarePage], khi đổi học sinh/lớp hoặc nhấn
///   nút "Thử lại" / làm mới trên [DailyCareForm].
/// - **Dữ liệu truyền vào**: [studentId] (định danh học sinh) và [classroomId] (định danh lớp).
/// - **Kết quả mong đợi**: Xóa dữ liệu cũ nếu đổi phạm vi, tăng `requestGeneration`, gọi
///   [GetStudentDailyReportsUseCase] và [GetClassCareReportsUseCase], sau đó cập nhật
///   [CareReportState.loadStatus] sang `success`, `empty` hoặc `failure`.
final class CareReportsRequested extends CareReportEvent {
  const CareReportsRequested({this.studentId, this.classroomId});

  /// Mã định danh học sinh cần xem sổ chăm sóc cá nhân.
  final String? studentId;

  /// Mã định danh lớp học cần xem sổ chăm sóc chung.
  final String? classroomId;

  @override
  List<Object?> get props => [studentId, classroomId];
}

/// Sự kiện khởi tạo phạm vi hoặc cập nhật các trường nhận xét trên [SaveCareReportForm].
///
/// - **Nguồn kích hoạt**: Khi khởi tạo [SaveCareReportPage] hoặc khi giáo viên thay đổi
///   ngày báo cáo, Hoạt động, Bữa ăn, Giấc ngủ, Sức khỏe trên [SaveCareReportForm].
/// - **Dữ liệu truyền vào**: Khóa phạm vi [studentId], [classroomId] và các trường văn bản.
/// - **Kết quả mong đợi**: Cập nhật bản nháp trong [CareReportState] và xóa lỗi cũ.
final class CareReportFieldChanged extends CareReportEvent {
  const CareReportFieldChanged({
    this.studentId,
    this.classroomId,
    this.reportDate,
    this.activities,
    this.meals,
    this.sleep,
    this.health,
  });

  /// Mã học sinh (nếu ghi sổ chăm sóc cá nhân).
  final String? studentId;

  /// Mã lớp học được báo cáo.
  final String? classroomId;

  /// Ngày báo cáo `YYYY-MM-DD`.
  final String? reportDate;

  /// Nội dung nhận xét hoạt động học tập/vui chơi.
  final String? activities;

  /// Nội dung nhận xét bữa ăn.
  final String? meals;

  /// Nội dung nhận xét giấc ngủ.
  final String? sleep;

  /// Nội dung nhận xét sức khỏe.
  final String? health;

  @override
  List<Object?> get props => [
    studentId,
    classroomId,
    reportDate,
    activities,
    meals,
    sleep,
    health,
  ];
}

/// Sự kiện thêm hoặc cập nhật ghi chú riêng cho một học sinh trong sổ chăm sóc lớp.
///
/// - **Nguồn kích hoạt**: Từ [StudentPrivateNoteField] trên [SaveCareReportForm] khi
///   giáo viên thêm hoặc sửa lưu ý riêng cho trẻ.
/// - **Dữ liệu truyền vào**: [studentId], [studentName] và nội dung [note].
/// - **Kết quả mong đợi**: Cập nhật danh sách [CareReportState.studentNotes].
final class CareReportPrivateNoteUpserted extends CareReportEvent {
  const CareReportPrivateNoteUpserted({
    required this.studentId,
    this.studentName = '',
    required this.note,
  });

  /// Mã học sinh nhận lưu ý riêng.
  final String studentId;

  /// Họ tên học sinh hiển thị trên danh sách.
  final String studentName;

  /// Nội dung ghi chú riêng.
  final String note;

  @override
  List<Object?> get props => [studentId, studentName, note];
}

/// Sự kiện xóa một ghi chú riêng của học sinh khỏi bản nháp sổ chăm sóc lớp.
///
/// - **Nguồn kích hoạt**: Khi giáo viên nhấn nút xóa ghi chú trên [StudentPrivateNoteField].
/// - **Dữ liệu truyền vào**: [studentId] cần xóa khỏi danh sách ghi chú riêng.
/// - **Kết quả mong đợi**: Loại bỏ phần tử tương ứng khỏi [CareReportState.studentNotes].
final class CareReportPrivateNoteRemoved extends CareReportEvent {
  const CareReportPrivateNoteRemoved(this.studentId);

  /// Mã học sinh cần xóa ghi chú riêng.
  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện gửi biểu mẫu lưu sổ chăm sóc cá nhân hoặc sổ chăm sóc lớp lên máy chủ.
///
/// - **Nguồn kích hoạt**: Khi giáo viên nhấn nút "Lưu báo cáo chăm sóc" trên [SaveCareReportForm].
/// - **Dữ liệu truyền vào**: Sử dụng dữ liệu bản nháp hiện tại trong [CareReportState].
/// - **Kết quả mong đợi**: Gọi [SaveStudentDailyReportUseCase] (nếu có `activeStudentId`)
///   hoặc [SaveClassCareReportUseCase], chuyển `submissionStatus` sang `submitting` -> `success`/`failure`.
final class CareReportSubmitted extends CareReportEvent {
  const CareReportSubmitted();
}
