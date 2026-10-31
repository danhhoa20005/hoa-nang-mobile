/// Các chuỗi văn bản tiếng Việt dùng chung trên toàn ứng dụng Hoa Nắng Mobile.
abstract final class AppStrings {
  static const String appName = 'Mầm Non Hoa Nắng';
  static const String appSubtitle =
      'Cổng thông tin Phụ huynh & Giáo viên trường Mầm non Hoa Nắng';

  // --- Trạng thái chung ---
  static const String loading = 'Đang tải dữ liệu...';
  static const String retry = 'Thử lại';
  static const String cancel = 'Hủy';
  static const String confirm = 'Xác nhận';
  static const String save = 'Lưu lại';
  static const String close = 'Đóng';
  static const String emptyDefault = 'Chưa có dữ liệu để hiển thị.';

  // --- Thông báo lỗi chuẩn ---
  static const String networkError =
      'Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc dữ liệu di động.';
  static const String timeoutError =
      'Kết nối tới máy chủ quá thời gian chờ. Vui lòng thử lại.';
  static const String unauthorizedError =
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  static const String forbiddenError =
      'Bạn không có quyền thực hiện thao tác hoặc truy cập dữ liệu này.';
  static const String parentStudentNotLinkedError =
      'Tài khoản phụ huynh chưa được liên kết với hồ sơ học sinh. Vui lòng liên hệ nhà trường.';
  static const String rateLimitError =
      'Có quá nhiều lần thử trong thời gian ngắn. Vui lòng thử lại sau ít phút.';
  static const String serverError =
      'Hệ thống đang bận hoặc gặp sự cố tạm thời. Vui lòng thử lại sau.';
  static const String unexpectedError =
      'Đã xảy ra lỗi không xác định. Vui lòng thử lại.';
}
