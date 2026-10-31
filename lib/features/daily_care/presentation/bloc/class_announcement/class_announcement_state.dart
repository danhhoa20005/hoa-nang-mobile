import 'package:equatable/equatable.dart';
import '../../../domain/entities/classroom_announcement.dart';

/// Trạng thái tải danh sách thông báo lớp theo chuẩn 6 trạng thái màn hình (R11).
enum ClassAnnouncementLoadStatus { initial, loading, success, empty, failure }

/// Trạng thái tiến trình tạo thông báo lớp mới của giáo viên.
enum ClassAnnouncementSubmissionStatus { initial, submitting, success, failure }

/// Trạng thái bất biến của [ClassAnnouncementBloc].
final class ClassAnnouncementState extends Equatable {
  const ClassAnnouncementState({
    this.loadStatus = ClassAnnouncementLoadStatus.initial,
    this.submissionStatus = ClassAnnouncementSubmissionStatus.initial,
    this.activeClassroomId,
    this.requestGeneration = 0,
    this.announcements = const [],
    this.title = '',
    this.content = '',
    this.errorMessage,
  });

  /// Giới hạn độ dài tiêu đề theo hợp đồng máy chủ.
  static const int maxTitleLength = 160;

  /// Giới hạn độ dài nội dung theo hợp đồng máy chủ.
  static const int maxContentLength = 2000;

  /// Trạng thái tải danh sách thông báo lớp.
  final ClassAnnouncementLoadStatus loadStatus;

  /// Trạng thái gửi biểu mẫu tạo thông báo lớp.
  final ClassAnnouncementSubmissionStatus submissionStatus;

  /// Định danh lớp học đang chọn (chống rò rỉ dữ liệu khi đổi lớp).
  final String? activeClassroomId;

  /// Bộ đếm thế hệ truy vấn để bỏ qua phản hồi cũ đến muộn (R06).
  final int requestGeneration;

  /// Danh sách thông báo lớp hiện tại.
  final List<ClassroomAnnouncement> announcements;

  /// Tiêu đề thông báo đang soạn (tối đa 160 ký tự).
  final String title;

  /// Nội dung thông báo đang soạn (tối đa 2000 ký tự).
  final String content;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng.
  final String? errorMessage;

  /// Kiểm tra biểu mẫu tạo thông báo hợp lệ để cho phép nhấn nút gửi.
  bool get canSubmit {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();
    return trimmedTitle.isNotEmpty &&
        trimmedTitle.length <= maxTitleLength &&
        trimmedContent.isNotEmpty &&
        trimmedContent.length <= maxContentLength &&
        submissionStatus != ClassAnnouncementSubmissionStatus.submitting;
  }

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  ClassAnnouncementState copyWith({
    ClassAnnouncementLoadStatus? loadStatus,
    ClassAnnouncementSubmissionStatus? submissionStatus,
    String? activeClassroomId,
    int? requestGeneration,
    List<ClassroomAnnouncement>? announcements,
    String? title,
    String? content,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ClassAnnouncementState(
      loadStatus: loadStatus ?? this.loadStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      announcements: announcements ?? this.announcements,
      title: title ?? this.title,
      content: content ?? this.content,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    submissionStatus,
    activeClassroomId,
    requestGeneration,
    announcements,
    title,
    content,
    errorMessage,
  ];
}
