/// Tùy chọn cỡ chữ hiển thị toàn ứng dụng (Nhỏ / Trung bình / To).
///
/// Giá trị mặc định là [medium] (`1.0`) để giữ nguyên bố cục chuẩn ban đầu và kết hợp
/// tự nhiên với hệ số phóng to cỡ chữ từ cài đặt trợ năng của hệ điều hành.
enum AppTextScale {
  small(storageCode: 'small', factor: 0.88),
  medium(storageCode: 'medium', factor: 1.0),
  large(storageCode: 'large', factor: 1.18);

  const AppTextScale({required this.storageCode, required this.factor});

  /// Mã lưu ổn định trong `PreferencesStorage` (không phụ thuộc ngôn ngữ hiển thị).
  final String storageCode;

  /// Hệ số nhân áp dụng lên kích thước chữ toàn ứng dụng.
  final double factor;

  /// Chuyển đổi an toàn từ chuỗi đã lưu; giá trị lạ/null rơi về [medium].
  static AppTextScale fromStorage(String? value) {
    for (final item in AppTextScale.values) {
      if (item.storageCode == value) return item;
    }
    return AppTextScale.medium;
  }
}
