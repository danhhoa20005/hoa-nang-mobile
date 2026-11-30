import '../../../../core/network/api_response.dart';
import '../../domain/entities/profile_change_request.dart';

/// Mapper DTO cho `/student-profile-change-requests`.
abstract final class ProfileRequestMapper {
  static ProfileChangeRequest fromJson(JsonMap json) {
    final changesMap = json.obj('changes') ?? const <String, Object?>{};
    final entries = <ProfileChangeEntry>[];
    for (final entry in changesMap.entries) {
      entries.add(ProfileChangeEntry(field: entry.key, displayValue: _formatValue(entry.value)));
    }
    return ProfileChangeRequest(
      id: json.id('_id') ?? '',
      studentId: json.id('studentId') ?? '',
      studentName: json.strOr('studentName'),
      className: json.strOr('className'),
      changes: List<ProfileChangeEntry>.unmodifiable(entries),
      status: json.strOr('status', 'pending'),
      reviewNote: json.strOr('reviewNote'),
      reviewerName: json.strOr('reviewerName'),
      createdAt: json.dateTime('createdAt'),
      reviewedAt: json.dateTime('reviewedAt'),
    );
  }

  static String _formatValue(Object? value) {
    if (value == null) return '—';
    if (value is String) return value.trim().isEmpty ? '—' : value.trim();
    if (value is num || value is bool) return value.toString();
    if (value is List<Object?>) {
      if (value.isEmpty) return '—';
      final parts = value.map(_formatItem).where((s) => s.isNotEmpty).toList(growable: false);
      return parts.isEmpty ? '—' : parts.join('; ');
    }
    if (value is Map<String, Object?>) {
      final formatted = _formatMap(value);
      return formatted.isEmpty ? '—' : formatted;
    }
    return '—';
  }

  static String _formatItem(Object? item) {
    if (item is String) return item.trim();
    if (item is Map<String, Object?>) return _formatMap(item);
    return item?.toString() ?? '';
  }

  static String _formatMap(JsonMap map) {
    // NOTE: Ưu tiên đọc đúng các trường chuẩn của allergies/disease/emergencyContact/authorizedPickers.
    final preferred = [
      map.str('fullName'),
      map.str('allergen'),
      map.str('name'),
      map.str('relationship'),
      map.str('phone'),
      map.str('vehicleType'),
      map.str('vehiclePlate'),
      map.str('description'),
      map.str('medication'),
      map.str('note'),
    ].whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList(growable: false);
    if (preferred.isNotEmpty) return preferred.join(' · ');

    final fallback = map.entries
        .where((e) => e.key != '_id' && e.key != 'isActive' && e.value != null)
        .map((e) => '${e.value}'.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    return fallback.join(' · ');
  }
}
