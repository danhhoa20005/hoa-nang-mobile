import 'package:flutter/painting.dart';

/// Tùy chọn cỡ chữ hiển thị toàn ứng dụng (Nhỏ / Trung bình / To).
///
/// Giá trị mặc định là [medium] (`1.0`) để giữ nguyên bố cục chuẩn ban đầu và kết hợp
/// tự nhiên với hệ số phóng to cỡ chữ từ cài đặt trợ năng của hệ điều hành.
/// Mọi cơ chế tự thu nhỏ chữ trên toàn ứng dụng không bao giờ được nhỏ hơn [small] (`0.88`).
enum AppTextScale {
  small(storageCode: 'small', factor: 0.88),
  medium(storageCode: 'medium', factor: 1.0),
  large(storageCode: 'large', factor: 1.18);

  const AppTextScale({required this.storageCode, required this.factor});

  /// Hệ số cỡ chữ nhỏ nhất được phép trên toàn ứng dụng (bằng đúng mức [small]).
  static const double minAllowedFactor = 0.88;

  /// Mã lưu ổn định trong `PreferencesStorage` (không phụ thuộc ngôn ngữ hiển thị).
  final String storageCode;

  /// Hệ số nhân áp dụng lên kích thước chữ toàn ứng dụng.
  final double factor;

  /// Tính ngưỡng thu nhỏ cục bộ tối thiểu cho một văn bản đã áp [textScaler] để kích thước
  /// hiển thị cuối cùng không bao giờ nhỏ hơn cỡ [AppTextScale.small] (`baseFontSize * 0.88`).
  static double minShrinkScaleFor(TextScaler textScaler, {double baseFontSize = 14.0}) {
    final safeBase = baseFontSize > 0 ? baseFontSize : 14.0;
    final currentScaled = textScaler.scale(safeBase);
    if (currentScaled <= 0) return minAllowedFactor;
    final minAllowedPx = safeBase * minAllowedFactor;
    return (minAllowedPx / currentScaled).clamp(0.1, 1.0);
  }

  /// Kẹp [TextScaler] sao cho hệ số hiển thị không bao giờ rơi xuống dưới cỡ [AppTextScale.small].
  static TextScaler clampToMinimum(TextScaler scaler, {double extraFactor = 1.0, double maxFactor = 2.6}) {
    final effectiveFactor = ((scaler.scale(14.0) / 14.0) * extraFactor).clamp(minAllowedFactor, maxFactor);
    return TextScaler.linear(effectiveFactor);
  }

  /// Chuyển đổi an toàn từ chuỗi đã lưu; giá trị lạ/null rơi về [medium].
  static AppTextScale fromStorage(String? value) {
    for (final item in AppTextScale.values) {
      if (item.storageCode == value) return item;
    }
    return AppTextScale.medium;
  }
}
