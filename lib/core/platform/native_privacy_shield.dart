import 'package:flutter/services.dart';

/// Cầu nối điều khiển lớp bảo vệ màn hình cấp hệ điều hành (HN-R11):
/// - Android: bật/tắt `WindowManager.LayoutParams.FLAG_SECURE` để ẩn nội dung trên Recents.
/// - iOS: bật/tắt lớp mờ native `UIVisualEffectView` ngay khi `sceneWillResignActive`.
///
/// NOTE: Nuốt riêng [MissingPluginException] để môi trường widget test hoặc nền tảng
/// không hỗ trợ không bị lỗi; mọi lời gọi đều idempotent theo trạng thái [_lastValue].
class NativePrivacyShield {
  NativePrivacyShield({MethodChannel? channel}) : _channel = channel ?? const MethodChannel(channelName);

  static const String channelName = 'vn.hoanang.school/privacy_shield';

  final MethodChannel _channel;
  bool? _lastValue;

  Future<void> setProtected(bool enabled) async {
    if (_lastValue == enabled) return;
    _lastValue = enabled;
    try {
      await _channel.invokeMethod<void>('setProtected', {'protected': enabled});
    } on MissingPluginException {
      // NOTE: Chạy trong widget test hoặc nền tảng chưa đăng ký channel native.
    } on PlatformException {
      // Cho phép thử đồng bộ lại ở lần chuyển trạng thái kế tiếp.
      _lastValue = null;
    }
  }
}
