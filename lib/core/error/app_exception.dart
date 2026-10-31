import 'package:equatable/equatable.dart';

/// Phân loại mã lỗi chuẩn trong miền ứng dụng Hoa Nắng Mobile.
enum AppErrorCode {
  /// Lỗi dữ liệu đầu vào không hợp lệ (HTTP 400 / 422).
  validation,

  /// Phiên đăng nhập không hợp lệ hoặc đã hết hạn (HTTP 401).
  unauthorized,

  /// Không đủ quyền truy cập bản ghi hoặc chức năng (HTTP 403).
  forbidden,

  /// Tài khoản phụ huynh chưa được nhà trường gắn hồ sơ học sinh (`PARENT_STUDENT_NOT_LINKED`).
  parentStudentNotLinked,

  /// Không tìm thấy dữ liệu yêu cầu (HTTP 404).
  notFound,

  /// Xung đột dữ liệu hoặc thao tác trùng lặp (HTTP 409).
  conflict,

  /// Vượt quá giới hạn số lần gọi API (HTTP 429).
  rateLimited,

  /// Mất kết nối mạng hoặc không phân giải được máy chủ.
  network,

  /// Quá thời gian chờ phản hồi từ máy chủ.
  timeout,

  /// Lỗi máy chủ nội bộ (HTTP 5xx) hoặc lỗi giải mã dữ liệu.
  server,
}

/// Ngoại lệ chuẩn hóa của ứng dụng, tách biệt thông báo cho người dùng
/// và nguyên nhân kỹ thuật nội bộ.
class AppException extends Equatable implements Exception {
  const AppException({
    required this.code,
    required this.userMessage,
    this.statusCode,
    this.technicalCause,
  });

  /// Mã phân loại lỗi nghiệp vụ/hạ tầng.
  final AppErrorCode code;

  /// Thông báo tiếng Việt an toàn, rõ nghĩa để hiển thị trực tiếp cho người dùng.
  final String userMessage;

  /// Mã trạng thái HTTP trả về từ máy chủ (nếu có).
  final int? statusCode;

  /// Nguyên nhân kỹ thuật nội bộ (chỉ phục vụ gỡ lỗi an toàn, không hiện lên UI).
  final String? technicalCause;

  @override
  List<Object?> get props => [code, userMessage, statusCode];
}
