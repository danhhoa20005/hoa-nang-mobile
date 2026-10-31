import 'package:equatable/equatable.dart';

/// Tập hợp các sự kiện của [ClassAnnouncementBloc] quản lý Thông báo lớp học.
sealed class ClassAnnouncementEvent extends Equatable {
  const ClassAnnouncementEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện yêu cầu tải danh sách thông báo của lớp học.
///
/// - **Nguồn kích hoạt**: Khởi tạo từ [ClassAnnouncementsPage], khi đổi lớp hoặc nhấn
///   nút "Thử lại" / làm mới trên [ClassAnnouncementsForm].
/// - **Dữ liệu truyền vào**: [classroomId] (mã lớp học cần lọc, có thể `null` cho phụ huynh).
/// - **Kết quả mong đợi**: Xóa danh sách cũ, tăng `requestGeneration`, gọi
///   [GetClassAnnouncementsUseCase] và cập nhật `loadStatus` sang `success`, `empty` hoặc `failure`.
final class ClassAnnouncementsRequested extends ClassAnnouncementEvent {
  const ClassAnnouncementsRequested({this.classroomId});

  /// Mã lớp học cần tải thông báo.
  final String? classroomId;

  @override
  List<Object?> get props => [classroomId];
}

/// Sự kiện cập nhật phạm vi lớp hoặc nội dung bản nháp thông báo lớp.
///
/// - **Nguồn kích hoạt**: Khi khởi tạo [CreateAnnouncementPage] hoặc khi giáo viên
///   nhập Tiêu đề ([title]) và Nội dung ([content]) trên [CreateAnnouncementForm].
/// - **Dữ liệu truyền vào**: [classroomId], [title] (≤ 160 ký tự) và [content] (≤ 2000 ký tự).
/// - **Kết quả mong đợi**: Cập nhật bản nháp trong [ClassAnnouncementState] và xóa lỗi cũ.
final class ClassAnnouncementDraftChanged extends ClassAnnouncementEvent {
  const ClassAnnouncementDraftChanged({
    this.classroomId,
    this.title,
    this.content,
  });

  /// Mã lớp nhận thông báo.
  final String? classroomId;

  /// Tiêu đề thông báo đang soạn.
  final String? title;

  /// Nội dung chi tiết thông báo đang soạn.
  final String? content;

  @override
  List<Object?> get props => [classroomId, title, content];
}

/// Sự kiện gửi yêu cầu đăng thông báo lớp mới lên máy chủ.
///
/// - **Nguồn kích hoạt**: Khi giáo viên nhấn nút "Đăng thông báo" trên [CreateAnnouncementForm].
/// - **Dữ liệu truyền vào**: Đọc từ bản nháp trong [ClassAnnouncementState] (`activeClassroomId`,
///   `title` ≤ 160 ký tự, `content` ≤ 2000 ký tự).
/// - **Kết quả mong đợi**: Gọi [CreateClassAnnouncementUseCase] tới
///   `POST /api/class-communication/announcements`, chuyển `submissionStatus` sang `submitting`
///   rồi `success` hoặc `failure`.
final class ClassAnnouncementSubmitted extends ClassAnnouncementEvent {
  const ClassAnnouncementSubmitted();
}
