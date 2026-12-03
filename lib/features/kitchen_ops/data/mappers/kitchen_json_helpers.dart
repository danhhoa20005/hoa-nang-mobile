import '../../../../core/network/api_response.dart';

/// Tiện ích đọc số thực an toàn cho các trường định lượng/dinh dưỡng/tồn kho.
extension KitchenJsonX on JsonMap {
  double? doubleVal(String key) {
    final v = this[key];
    if (v is double) return v.isFinite ? v : null;
    if (v is int) return v.toDouble();
    if (v is String) {
      final parsed = double.tryParse(v.trim());
      return parsed != null && parsed.isFinite ? parsed : null;
    }
    return null;
  }

  double doubleOr(String key, [double fallback = 0]) => doubleVal(key) ?? fallback;
}
