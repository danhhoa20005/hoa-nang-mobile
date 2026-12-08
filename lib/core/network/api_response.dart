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
  /// Giới hạn số nguyên JSON an toàn (`2^53 - 1`) tránh `double.round()` tràn hoặc mất chính xác.
  static const int maxSafeJsonInt = 9007199254740991;

  /// Giới hạn trần số tiền VND hợp lệ (`10^15` VND) chống `NaN`/`Infinity`/tràn số (`OPS-03`).
  static const int maxSafeVndMoney = 1000000000000000;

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

  /// Đọc số nguyên dung thứ (chấp nhận cả `double` làm tròn trong miền an toàn `<= 2^53 - 1`).
  /// Với các trường đếm/tiền tệ nhạy cảm không cho phép số thập phân, sử dụng [strictInt] hoặc [requireMoney].
  int? integer(String key) {
    final v = this[key];
    if (v is int) return v;
    if (v is num) {
      if (!v.isFinite || v.abs() > maxSafeJsonInt) return null;
      return v.round();
    }
    if (v is String) return int.tryParse(v.trim());
    return null;
  }

  int intOr(String key, [int fallback = 0]) => integer(key) ?? fallback;

  /// Đọc số nguyên nghiêm ngặt (`OPS-03` / `OPS-NEW-004`): từ chối số thực có phần thập phân (`3.7`),
  /// `NaN`, `Infinity` và số vượt quá [maxSafeJsonInt].
  int? strictInt(String key) {
    final v = this[key];
    if (v is int) return v;
    if (v is double) {
      if (!v.isFinite || v.abs() > maxSafeJsonInt || v != v.truncateToDouble()) return null;
      return v.toInt();
    }
    if (v is String) {
      final trimmed = v.trim();
      if (trimmed.isEmpty) return null;
      final parsedInt = int.tryParse(trimmed);
      if (parsedInt != null) return parsedInt;
      final parsedDouble = double.tryParse(trimmed);
      if (parsedDouble != null &&
          parsedDouble.isFinite &&
          parsedDouble.abs() <= maxSafeJsonInt &&
          parsedDouble == parsedDouble.truncateToDouble()) {
        return parsedDouble.toInt();
      }
    }
    return null;
  }

  /// Đọc số nguyên bắt buộc không âm (`>= 0`); ném [MalformedResponseFailure] nếu thiếu, âm hoặc có phần thập phân.
  int requireStrictNonNegativeInt(String key) {
    final value = strictInt(key);
    if (value == null || value < 0) {
      throw AppException(MalformedResponseFailure(message: 'Invalid non-negative integer for field $key'));
    }
    return value;
  }

  /// Đọc trường số tiền bắt buộc; báo [MalformedResponseFailure] thay vì âm thầm
  /// mặc định thành 0 hoặc làm tròn số lẻ thập phân/tràn số (`HN-014` / `OPS-03`).
  int requireMoney(String key) {
    final parsed = _parseStrictMoney(this[key]);
    if (parsed == null) {
      throw AppException(MalformedResponseFailure(message: 'Invalid monetary value for field $key'));
    }
    return parsed;
  }

  /// Đọc trường số tiền tùy chọn: nếu vắng mặt/null trả [fallback], nhưng nếu có
  /// giá trị sai kiểu, có số lẻ thập phân hoặc NaN/Infinity vẫn báo [MalformedResponseFailure].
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
    if (raw is int) return raw.abs() <= maxSafeVndMoney ? raw : null;
    if (raw is double) {
      if (!raw.isFinite || raw.abs() > maxSafeVndMoney || raw != raw.truncateToDouble()) return null;
      return raw.toInt();
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      final asInt = int.tryParse(trimmed);
      if (asInt != null) return asInt.abs() <= maxSafeVndMoney ? asInt : null;
      final asDouble = double.tryParse(trimmed);
      if (asDouble != null &&
          asDouble.isFinite &&
          asDouble.abs() <= maxSafeVndMoney &&
          asDouble == asDouble.truncateToDouble()) {
        return asDouble.toInt();
      }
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

  /// Đọc danh sách object nhạy cảm (`OPS-03` / `OPS-NEW-006`): nếu trường có mặt nhưng không phải `List`
  /// hoặc chứa phần tử không phải `Map`, ném [MalformedResponseFailure] thay vì âm thầm bỏ bản ghi.
  List<JsonMap> strictObjList(String key) {
    if (!containsKey(key) || this[key] == null) return const [];
    final v = this[key];
    if (v is! List<Object?>) {
      throw AppException(MalformedResponseFailure(message: 'Expected list for field $key'));
    }
    final result = <JsonMap>[];
    for (final item in v) {
      if (item is! Map<String, Object?>) {
        throw AppException(MalformedResponseFailure(message: 'Corrupted element in list field $key'));
      }
      result.add(item);
    }
    return List<JsonMap>.unmodifiable(result);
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

/// Lấy `data` dạng list từ envelope, ném [MalformedResponseFailure] nếu thiếu `data`.
List<JsonMap> requireDataList(Object? body) {
  final map = requireMap(body);
  final data = map['data'];
  if (data is! List<Object?>) throw const AppException(MalformedResponseFailure(message: 'Missing data list'));
  return data.whereType<Map<String, Object?>>().toList(growable: false);
}

/// Lấy `data` dạng list nghiêm ngặt cho các phân hệ an toàn trẻ em & tài chính (`OPS-03` / `OPS-NEW-006`):
/// từ chối toàn bộ payload nếu bất kỳ phần tử nào trong `data` bị hỏng (không phải JSON object).
List<JsonMap> requireStrictDataList(Object? body) {
  final map = requireMap(body);
  final data = map['data'];
  if (data is! List<Object?>) throw const AppException(MalformedResponseFailure(message: 'Missing data list'));
  final result = <JsonMap>[];
  for (final item in data) {
    if (item is! Map<String, Object?>) {
      throw const AppException(MalformedResponseFailure(message: 'Corrupted non-object item in data list'));
    }
    result.add(item);
  }
  return List<JsonMap>.unmodifiable(result);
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

/// Thông tin phân trang chuẩn `{page,limit,total,totalPages}` đã khử mâu thuẫn (`OPS-03` / `OPS-NEW-005`).
class PageInfo {
  const PageInfo({required this.page, required this.limit, required this.total, required this.totalPages});

  factory PageInfo.fromJson(JsonMap? json, {int fallbackCount = 0}) {
    final safeFallback = fallbackCount < 0 ? 0 : fallbackCount;
    if (json == null) {
      return PageInfo(page: 1, limit: safeFallback, total: safeFallback, totalPages: 1);
    }
    final rawPage = json.strictInt('page') ?? 1;
    final rawLimit = json.strictInt('limit') ?? safeFallback;
    final hasExplicitTotal = json.containsKey('total') && json['total'] != null;
    final rawTotal = hasExplicitTotal ? (json.strictInt('total') ?? 0) : safeFallback;
    final rawTotalPages = json.strictInt('totalPages') ?? 1;

    final safePage = rawPage < 1 ? 1 : rawPage;
    final safeLimit = rawLimit < 0 ? 0 : rawLimit;
    final safeTotal = rawTotal < 0 ? 0 : rawTotal;
    final safeTotalPages = (hasExplicitTotal && safeTotal == 0) ? 1 : (rawTotalPages < 1 ? 1 : rawTotalPages);

    return PageInfo(page: safePage, limit: safeLimit, total: safeTotal, totalPages: safeTotalPages);
  }

  final int page;
  final int limit;
  final int total;
  final int totalPages;

  bool get hasMore => page < totalPages;
}
