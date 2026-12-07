import '../errors/app_exception.dart';
import '../errors/failure.dart';

/// Kiểu JSON object đã decode.
typedef JsonMap = Map<String, Object?>;

/// Bộ đọc JSON an toàn kiểu cho mapper DTO.
///
/// NOTE: Backend Mongoose trả `_id` và có thể populate (ID là string hoặc
/// object `{_id, ...}`). Các hàm dưới đây chấp nhận cả hai dạng và không bao
/// giờ ném lỗi kiểu khi trường tùy chọn vắng mặt.
extension JsonReader on JsonMap {
  String? str(String key) {
    final v = this[key];
    if (v == null) return null;
    if (v is String) return v;
    if (v is num || v is bool) return v.toString();
    return null;
  }

  String strOr(String key, [String fallback = '']) => str(key) ?? fallback;

  /// Đọc ID dạng string hoặc object populate `{_id}`.
  String? id(String key) {
    final v = this[key];
    if (v is String) return v.isEmpty ? null : v;
    if (v is Map<String, Object?>) return v.str('_id') ?? v.str('id');
    return null;
  }

  int? integer(String key) {
    final v = this[key];
    if (v is int) return v;
    if (v is num) return v.isFinite ? v.round() : null;
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  int intOr(String key, [int fallback = 0]) => integer(key) ?? fallback;

  /// Đọc trường số tiền bắt buộc; báo [MalformedResponseFailure] thay vì âm thầm
  /// mặc định thành 0 khi dữ liệu tài chính từ API bị thiếu hoặc sai kiểu (HN-014).
  int requireMoney(String key) {
    final parsed = _parseStrictMoney(this[key]);
    if (parsed == null) {
      throw AppException(MalformedResponseFailure(message: 'Invalid monetary value for field $key'));
    }
    return parsed;
  }

  /// Đọc trường số tiền tùy chọn: nếu vắng mặt/null trả [fallback], nhưng nếu có
  /// giá trị sai kiểu hoặc NaN/Infinity vẫn báo [MalformedResponseFailure] (HN-014).
  int optionalMoney(String key, [int fallback = 0]) {
    if (!containsKey(key) || this[key] == null) return fallback;
    return requireMoney(key);
  }

  /// Đọc trường số tiền bắt buộc không âm (`>= 0`); từ chối số âm bằng [MalformedResponseFailure].
  int requireNonNegativeMoney(String key) {
    final value = requireMoney(key);
    if (value < 0) {
      throw AppException(MalformedResponseFailure(message: 'Negative monetary value for field $key'));
    }
    return value;
  }

  /// Đọc trường số tiền tùy chọn không âm (`>= 0`), giữ nguyên `null` khi trường vắng mặt/null
  /// để UI phân biệt rõ "chưa có số liệu" với `0 ₫`.
  int? nullableNonNegativeMoney(String key) {
    if (!containsKey(key) || this[key] == null) return null;
    return requireNonNegativeMoney(key);
  }

  /// Đọc trường số tiền tùy chọn không âm (`>= 0`), trả [fallback] khi vắng mặt/null.
  int optionalNonNegativeMoney(String key, [int fallback = 0]) => nullableNonNegativeMoney(key) ?? fallback;

  static int? _parseStrictMoney(Object? raw) {
    if (raw is int) return raw;
    if (raw is double) return raw.isFinite ? raw.round() : null;
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      final asInt = int.tryParse(trimmed);
      if (asInt != null) return asInt;
      final asDouble = double.tryParse(trimmed);
      if (asDouble != null && asDouble.isFinite) return asDouble.round();
    }
    return null;
  }

  bool boolOr(String key, [bool fallback = false]) {
    final v = this[key];
    return v is bool ? v : fallback;
  }

  DateTime? dateTime(String key) {
    final v = str(key);
    if (v == null || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  JsonMap? obj(String key) {
    final v = this[key];
    return v is Map<String, Object?> ? v : null;
  }

  List<JsonMap> objList(String key) {
    final v = this[key];
    if (v is! List<Object?>) return const [];
    return v.whereType<Map<String, Object?>>().toList(growable: false);
  }

  List<String> strList(String key) {
    final v = this[key];
    if (v is! List<Object?>) return const [];
    return v
        .map((e) => e is Map<String, Object?> ? (e.str('_id') ?? e.str('name')) : e?.toString())
        .whereType<String>()
        .toList(growable: false);
  }
}

/// Lấy `data` dạng list từ envelope, ném [MalformedResponseFailure] nếu sai.
List<JsonMap> requireDataList(Object? body) {
  final map = requireMap(body);
  final data = map['data'];
  if (data is! List<Object?>) throw const AppException(MalformedResponseFailure(message: 'Missing data list'));
  return data.whereType<Map<String, Object?>>().toList(growable: false);
}

/// Lấy `data` dạng object từ envelope.
JsonMap requireDataMap(Object? body) {
  final map = requireMap(body);
  final data = map['data'];
  if (data is! Map<String, Object?>) throw const AppException(MalformedResponseFailure(message: 'Missing data object'));
  return data;
}

JsonMap requireMap(Object? body) {
  if (body is Map<String, Object?>) return body;
  throw const AppException(MalformedResponseFailure(message: 'Response is not a JSON object'));
}

/// Thông tin phân trang chuẩn `{page,limit,total,totalPages}`.
class PageInfo {
  const PageInfo({required this.page, required this.limit, required this.total, required this.totalPages});

  factory PageInfo.fromJson(JsonMap? json, {int fallbackCount = 0}) {
    if (json == null) return PageInfo(page: 1, limit: fallbackCount, total: fallbackCount, totalPages: 1);
    return PageInfo(
      page: json.intOr('page', 1),
      limit: json.intOr('limit', fallbackCount),
      total: json.intOr('total', fallbackCount),
      totalPages: json.intOr('totalPages', 1),
    );
  }

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
