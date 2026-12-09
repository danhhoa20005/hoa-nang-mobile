import 'package:flutter/services.dart';

/// Trình mở liên kết HTTPS công khai ra trình duyệt hệ thống bên ngoài ứng dụng (`HN9-014`).
///
/// SECURITY INVARIANT:
/// - Chỉ chấp nhận URL `https://` hợp lệ có tên miền FQDN công khai (từ chối `http://`, `file://`,
///   `javascript:`, IP nội bộ, `localhost`, `.local`, `.invalid`, `example.*`).
/// - Không ném ngoại lệ chưa bắt ra UI; trả `false` khi thiết bị không có trình duyệt để UI hỗ trợ sao chép dự phòng.
class ExternalLinkLauncher {
  const ExternalLinkLauncher({MethodChannel? channel}) : _channel = channel ?? defaultChannel;

  static const MethodChannel defaultChannel = MethodChannel('vn.kindexa.app/external_links');

  static final RegExp _ipv4Literal = RegExp(r'^\d{1,3}(?:\.\d{1,3}){3}$');

  final MethodChannel _channel;

  /// Kiểm tra xem [rawUrl] có phải địa chỉ HTTPS công khai hợp lệ (không phải host nội bộ/giả lập) hay không.
  static bool isValidPublicHttpsUrl(String? rawUrl) {
    final trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null || uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) return false;
    final host = uri.host.toLowerCase();
    if (host == 'localhost' || !host.contains('.')) return false;
    if (host.contains(':') || _ipv4Literal.hasMatch(host)) return false;
    if (host.endsWith('.local') || host.endsWith('.invalid') || host.endsWith('.test') || host.endsWith('.localhost')) {
      return false;
    }
    if (host == 'example.com' ||
        host == 'example.org' ||
        host == 'example.net' ||
        host.endsWith('.example.com') ||
        host.endsWith('.example.org') ||
        host.endsWith('.example.net') ||
        host.contains('example.edu')) {
      return false;
    }
    return true;
  }

  /// Mở [rawUrl] bằng trình duyệt ngoài của hệ điều hành. Trả `true` nếu mở thành công, `false` nếu bị chặn/lỗi.
  Future<bool> open(String? rawUrl) async {
    if (!isValidPublicHttpsUrl(rawUrl)) return false;
    final cleanUrl = rawUrl!.trim();
    try {
      final opened = await _channel.invokeMethod<bool>('openExternalUrl', <String, Object?>{'url': cleanUrl});
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
