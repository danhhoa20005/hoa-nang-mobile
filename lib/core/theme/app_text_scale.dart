import 'dart:math' as math;

import 'package:flutter/painting.dart';

/// Tùy chọn cỡ chữ hiển thị toàn ứng dụng (Nhỏ / Trung bình / To).
///
/// Giá trị mặc định là [medium] (`1.0`) để giữ nguyên bố cục chuẩn ban đầu và kết hợp
/// tự nhiên với hệ số phóng to cỡ chữ phi tuyến từ cài đặt trợ năng của hệ điều hành.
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
  /// hiển thị sau biến đổi luôn đạt tối thiểu `0.88` kích thước đã phóng theo hệ điều hành
  /// (và không bao giờ thu nhỏ thêm khi đang ở [AppTextScale.small] `0.88x` — `HN9-011` / `FR-011`).
  static double minShrinkScaleFor(TextScaler textScaler, {double baseFontSize = 14.0}) {
    final safeBase = baseFontSize > 0 ? baseFontSize : 14.0;
    final currentScaled = textScaler.scale(safeBase);
    if (currentScaled <= 0) return minAllowedFactor;
    final targetFloorPx = math.max(safeBase * minAllowedFactor, currentScaled * minAllowedFactor);
    return (targetFloorPx / currentScaled).clamp(minAllowedFactor, 1.0);
  }

  /// Bảo toàn đường cong phi tuyến của [scaler] trong khi kẹp sàn tối thiểu ở mức [AppTextScale.small] (`AUD-13`).
  static TextScaler clampToMinimum(TextScaler scaler, {double extraFactor = 1.0, double? maxFactor}) {
    final effectiveMax = (maxFactor != null && maxFactor > 0) ? maxFactor : double.infinity;
    final scale14 = scaler.scale(14.0);
    final scale28 = scaler.scale(28.0);
    final osBodyFactor = scale14 / 14.0;
    // Khi người dùng bật phóng to trợ năng hệ điều hành (> 1.0x), lựa chọn cỡ chữ nhỏ trong app
    // không thu nhỏ ngược lại quyết định trợ năng của hệ điều hành (A13-T02).
    final effectiveExtra = (osBodyFactor > 1.0 && extraFactor < 1.0) ? 1.0 : extraFactor;
    if (effectiveExtra == 1.0) {
      return scaler.clamp(minScaleFactor: minAllowedFactor, maxScaleFactor: effectiveMax);
    }
    final isLinear = (scale28 - 2.0 * scale14).abs() < 1e-6;
    if (isLinear) {
      return TextScaler.linear(osBodyFactor * effectiveExtra)
          .clamp(minScaleFactor: minAllowedFactor, maxScaleFactor: effectiveMax);
    }
    final effectiveMin = math.min(effectiveMax, math.max(minAllowedFactor, effectiveExtra));
    return scaler.clamp(minScaleFactor: effectiveMin, maxScaleFactor: effectiveMax);
  }

  /// Chuyển đổi an toàn từ chuỗi đã lưu; giá trị lạ/null rơi về [medium].
  static AppTextScale fromStorage(String? value) {
    for (final item in AppTextScale.values) {
      if (item.storageCode == value) return item;
    }
    return AppTextScale.medium;
  }
}
