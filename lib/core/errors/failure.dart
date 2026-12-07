import 'package:equatable/equatable.dart';

/// Lỗi nghiệp vụ/hạ tầng đã được chuẩn hóa để tầng presentation hiển thị.
///
/// NOTE: Mọi lỗi API được quy về một [Failure] cụ thể. Không bao giờ quy lỗi
/// thành danh sách rỗng hoặc dữ liệu thành công giả (yêu cầu bảo mật & UX).
sealed class Failure extends Equatable {
  const Failure({this.message, this.code});

  /// Thông điệp do server trả về (đã là tiếng Việt thân thiện), có thể null.
  final String? message;

  /// Mã lỗi máy đọc được từ backend, ví dụ `SCHOOL_CODE_REQUIRED`.
  final String? code;

  /// SECURITY: true khi backend khẳng định phiên/token không còn hợp lệ (cả 401
  /// hết hạn/thu hồi và 403 khóa trường/thu hồi phiên toàn trường/lệch tenant).
  bool get isSessionInvalidated => false;

  /// true khi hệ thống đang bật chế độ bảo trì toàn cục (`503 MAINTENANCE_MODE`).
  bool get isMaintenanceMode => this is MaintenanceFailure || code == 'MAINTENANCE_MODE';

  @override
  List<Object?> get props => [runtimeType, message, code];
}

/// Không có kết nối mạng hoặc không tới được máy chủ.
final class NetworkFailure extends Failure {
  const NetworkFailure({super.message});
}

/// Hết thời gian chờ. Với thao tác ghi, kết quả trên server là CHƯA RÕ.
final class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message, this.isMutation = false});

  /// SECURITY/NOTE: true khi request là POST/PUT/PATCH/DELETE — UI phải tải lại
  /// để xác minh trước khi cho phép gửi lại, tránh ghi trùng.
  final bool isMutation;

  @override
  List<Object?> get props => [...super.props, isMutation];
}

/// 400 — dữ liệu gửi lên không hợp lệ.
final class BadRequestFailure extends Failure {
  const BadRequestFailure({super.message, super.code});
}

/// 401 — phiên không hợp lệ hoặc thông tin đăng nhập sai.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.message, super.code});

  /// Lỗi do phiên hết hạn/bị thu hồi (khác với nhập sai mật khẩu khi login).
  bool get isSessionInvalid =>
      const {
        'TOKEN_INVALID',
        'SESSION_REVOKED',
        'USER_INACTIVE',
        'AUTH_VERSION_MISMATCH',
        'TENANT_NOT_FOUND',
        'TENANT_AUTH_REVOKED',
      }.contains(code) ||
      code == null;

  @override
  bool get isSessionInvalidated => isSessionInvalid;
}

/// 403 — không có quyền hoặc chức năng bị khóa cho trường.
final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.message, super.code});

  bool get isModuleDisabled => code == 'MODULE_DISABLED_BY_SUPERADMIN';
  bool get isTenantSuspended => code == 'TENANT_SUSPENDED';

  /// SECURITY: khớp `schoolAuthMiddleware.js` — các mã 403 thu hồi/khóa phiên.
  bool get isSessionRevoked =>
      const {'TENANT_SUSPENDED', 'TENANT_AUTH_REVOKED', 'TENANT_MISMATCH', 'INVALID_TOKEN_PURPOSE'}.contains(code);

  @override
  bool get isSessionInvalidated => isSessionRevoked;
}

/// 404 — không tìm thấy (hoặc server che giấu dữ liệu ngoài phạm vi).
final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message, super.code});
}

/// 409 — xung đột dữ liệu (đã tồn tại, trạng thái đã đổi...).
final class ConflictFailure extends Failure {
  const ConflictFailure({super.message, super.code});
}

/// 422 — vi phạm điều kiện nghiệp vụ.
final class ValidationFailure extends Failure {
  const ValidationFailure({super.message, super.code});
}

/// 429 — gửi quá nhiều yêu cầu.
final class RateLimitedFailure extends Failure {
  const RateLimitedFailure({super.message, this.retryAfter});

  final Duration? retryAfter;

  @override
  List<Object?> get props => [...super.props, retryAfter];
}

/// 501 hoặc module chưa bật cho chế độ SaaS hiện tại.
final class ModuleUnavailableFailure extends Failure {
  const ModuleUnavailableFailure({super.message, super.code});
}

/// 503 bảo trì.
final class MaintenanceFailure extends Failure {
  const MaintenanceFailure({super.message, super.code});
}

/// 5xx còn lại.
final class ServerFailure extends Failure {
  const ServerFailure({super.message, super.code, this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Response sai cấu trúc so với hợp đồng đã xác minh.
final class MalformedResponseFailure extends Failure {
  const MalformedResponseFailure({super.message});
}

/// Request bị hủy (đổi trẻ/lớp, đăng xuất). UI không hiển thị lỗi này.
final class CancelledFailure extends Failure {
  const CancelledFailure();
}

/// Lỗi truy cập bộ nhớ bảo mật thiết bị (Keychain/Keystore).
///
/// SECURITY (HN-R04): Tách riêng khỏi lỗi mạng để không làm sập luồng khởi động
/// và báo rõ cho người dùng khi không thể đọc/ghi/xóa JWT trên thiết bị.
final class StorageFailure extends Failure {
  const StorageFailure({super.message, super.code});
}

/// Lỗi chưa phân loại.
final class UnknownFailure extends Failure {
  const UnknownFailure({super.message, super.code});
}
