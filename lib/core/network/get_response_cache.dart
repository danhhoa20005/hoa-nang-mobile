/// Bộ nhớ đệm phản hồi `GET` ngắn hạn trong bộ nhớ (Short-TTL In-Memory Cache)
/// giúp giảm tải truy vấn lặp lại trong khoảng thời gian ngắn và tự động xóa sạch
/// ngay khi có bất kỳ thao tác ghi (`POST`, `PUT`, `PATCH`) nào diễn ra.
class GetResponseCache {
  GetResponseCache({this.ttl = const Duration(seconds: 15)});

  final Duration ttl;
  final Map<String, _CacheEntry> _entries = <String, _CacheEntry>{};

  /// Sinh khóa chuẩn hóa từ đường dẫn API và bộ tham số truy vấn.
  static String buildKey(String path, Map<String, dynamic>? queryParameters) {
    if (queryParameters == null || queryParameters.isEmpty) {
      return path;
    }
    final sortedKeys = queryParameters.keys.toList()..sort();
    final queryPart = sortedKeys
        .where((key) => queryParameters[key] != null)
        .map((key) => '$key=${queryParameters[key]}')
        .join('&');
    return queryPart.isEmpty ? path : '$path?$queryPart';
  }

  /// Đọc dữ liệu từ bộ nhớ đệm nếu còn hạn `ttl`.
  dynamic read(String key, {DateTime? now}) {
    final entry = _entries[key];
    if (entry == null) return null;
    final currentTime = now ?? DateTime.now();
    if (currentTime.isAfter(entry.expiresAt)) {
      _entries.remove(key);
      return null;
    }
    return entry.data;
  }

  /// Lưu dữ liệu phản hồi `GET` vào bộ nhớ đệm kèm thời điểm hết hạn.
  void write(String key, dynamic data, {DateTime? now}) {
    final currentTime = now ?? DateTime.now();
    _entries[key] = _CacheEntry(data: data, expiresAt: currentTime.add(ttl));
  }

  /// Xóa toàn bộ bộ nhớ đệm (được gọi tự động sau `POST`, `PUT`, `PATCH` hoặc đăng xuất).
  void clear() {
    _entries.clear();
  }
}

class _CacheEntry {
  const _CacheEntry({required this.data, required this.expiresAt});

  final dynamic data;
  final DateTime expiresAt;
}
