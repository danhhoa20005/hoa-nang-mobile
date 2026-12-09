import 'dart:collection';

import 'package:equatable/equatable.dart';

import '../../../../core/session/tenant_modules.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../entities/notification_item.dart';
import 'notifications_usecases.dart';

/// Lý do kết quả phân tích gói `data` của thông báo đẩy (`MF-21` / `MTEST-13..14` / `AUD-06`).
enum PushPayloadParseStatus {
  valid,
  unsupportedVersion,
  unknownType,
  malformedEventId,
  malformedScope,
  missingRequiredScope,
  expired,
  unsafeTarget,
}

/// Gói tín hiệu thông báo đẩy đã qua xác thực lược đồ `v = "1"` (thuần Dart, không giữ PII).
final class PushPayloadEnvelope extends Equatable {
  const PushPayloadEnvelope({
    required this.version,
    required this.type,
    required this.eventId,
    this.conversationId,
    this.notificationId,
    this.tenantId,
    this.recipientUserId,
    this.studentId,
    this.expiresAt,
  });

  final String version;
  final String type;
  final String eventId;
  final String? conversationId;
  final String? notificationId;
  final String? tenantId;
  final String? recipientUserId;
  final String? studentId;
  final DateTime? expiresAt;

  bool get isChatEvent => type == 'chat.message.created' || type == 'chat.refresh';

  @override
  List<Object?> get props => [
    version,
    type,
    eventId,
    conversationId,
    notificationId,
    tenantId,
    recipientUserId,
    studentId,
    expiresAt,
  ];
}

/// Kết quả phân tích gói `data` từ FCM.
final class PushPayloadParseResult extends Equatable {
  const PushPayloadParseResult._({required this.status, this.envelope});

  const PushPayloadParseResult.valid(PushPayloadEnvelope envelope)
    : this._(status: PushPayloadParseStatus.valid, envelope: envelope);

  const PushPayloadParseResult.rejected(PushPayloadParseStatus status) : this._(status: status);

  final PushPayloadParseStatus status;
  final PushPayloadEnvelope? envelope;

  bool get isValid => status == PushPayloadParseStatus.valid && envelope != null;

  @override
  List<Object?> get props => [status, envelope];
}

/// Ngữ cảnh phiên đăng nhập hiện hành dùng để kiểm tra chéo phạm vi sự kiện push trong RAM (`§7.3..7.4` / `AUD-06`).
final class PushSessionContext extends Equatable {
  const PushSessionContext({
    required this.tenantId,
    required this.userId,
    required this.role,
    this.position = '',
    this.enabledModules = const <String>{},
    this.moduleGateConfigured = false,
    this.allowedStudentIds,
    bool? childScopeVerified,
  }) : childScopeVerified = childScopeVerified ?? (allowedStudentIds != null);

  final String tenantId;
  final String userId;
  final UserRole role;
  final String position;
  final Set<String> enabledModules;
  final bool moduleGateConfigured;
  final Set<String>? allowedStudentIds;
  final bool childScopeVerified;

  bool get isAuthenticated => tenantId.isNotEmpty && userId.isNotEmpty && role != UserRole.unsupported;

  bool get isChildScopeVerified => childScopeVerified && allowedStudentIds != null;

  bool isModuleEnabled(String moduleKey) {
    if (!moduleGateConfigured) return true;
    return enabledModules.contains(moduleKey);
  }

  @override
  List<Object?> get props => [
    tenantId,
    userId,
    role,
    position,
    enabledModules,
    moduleGateConfigured,
    allowedStudentIds,
    childScopeVerified,
  ];
}

/// Scope đã xác minh bị đổi/mất hiệu lực phải hủy mọi đích push đang chờ của scope cũ.
/// Lần tải đầu chưa xác minh vẫn được giữ cold-start tap cho tới khi có danh sách con.
bool didVerifiedParentChildScopeChange(PushSessionContext? previous, PushSessionContext current) {
  if (previous == null || previous.role != UserRole.parent || !previous.isChildScopeVerified) return false;
  if (!current.isChildScopeVerified) return true;
  final before = previous.allowedStudentIds!;
  final after = current.allowedStudentIds!;
  return before.length != after.length || !before.containsAll(after);
}

/// Bộ phân tích nghiêm ngặt payload `data` phiên bản `v = "1"` (`§9.2`, `§9.3`, `MTEST-13`, `AUD-06`).
abstract final class PushPayloadParser {
  static const Set<String> supportedTypes = {
    'notification.refresh',
    'chat.refresh',
    'chat.message.created',
    'attendance.updated',
    'care.updated',
    'pickup.updated',
    'leave.requested',
    'leave.reviewed',
    'tuition.updated',
    'announcement.published',
    'staff.notice',
  };

  /// Nhóm tín hiệu làm mới tổng quát không chứa định danh tài nguyên con.
  static const Set<String> genericRefreshTypes = {'notification.refresh', 'chat.refresh'};

  /// Nhóm sự kiện gắn với hồ sơ học sinh cụ thể khi tài khoản đang ở vai trò Phụ huynh.
  static const Set<String> parentChildScopedTypes = {
    'attendance.updated',
    'care.updated',
    'pickup.updated',
    'leave.reviewed',
    'tuition.updated',
  };

  static final RegExp _opaqueIdPattern = RegExp(r'^[A-Za-z0-9_.:-]{4,128}$');
  static final RegExp _shortOpaquePattern = RegExp(r'^[A-Za-z0-9_.:-]{1,64}$');
  static final RegExp _mongoObjectIdPattern = RegExp(r'^[a-fA-F0-9]{24}$');
  static final RegExp _dangerousPathPattern = RegExp(
    r'(?:://|^//|\.\.|%2e%2e|%2f%2f|^javascript:|^data:|^file:|^mailto:|^tel:|/admin\b|/superadmin\b)',
    caseSensitive: false,
  );

  static const List<String> _urlLikeKeys = ['link', 'url', 'route', 'redirect', 'deepLink', 'target'];

  static (String?, bool) _parseOptionalScopeId(Map<String, String> data, String key) {
    if (!data.containsKey(key)) return (null, true);
    final raw = (data[key] ?? '').trim();
    if (raw.isEmpty || !_shortOpaquePattern.hasMatch(raw)) {
      return (null, false);
    }
    return (raw, true);
  }

  /// Xác thực lược đồ, trường phạm vi bắt buộc, hạn dùng `expiresAt` và từ chối mọi URL ngoài / path traversal.
  static PushPayloadParseResult parse(Map<String, String> data, {DateTime? now}) {
    final version = (data['v'] ?? '').trim();
    if (version != '1') {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.unsupportedVersion);
    }

    final eventId = (data['eventId'] ?? '').trim();
    if (!_opaqueIdPattern.hasMatch(eventId)) {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.malformedEventId);
    }

    final type = (data['type'] ?? '').trim();
    if (!supportedTypes.contains(type)) {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.unknownType);
    }

    for (final key in _urlLikeKeys) {
      final candidate = (data[key] ?? '').trim();
      if (candidate.isEmpty) continue;
      if (!candidate.startsWith('/') || _dangerousPathPattern.hasMatch(candidate)) {
        return const PushPayloadParseResult.rejected(PushPayloadParseStatus.unsafeTarget);
      }
    }

    DateTime? expiresAt;
    if (data.containsKey('expiresAt')) {
      final rawExpires = (data['expiresAt'] ?? '').trim();
      if (rawExpires.isEmpty) {
        return const PushPayloadParseResult.rejected(PushPayloadParseStatus.expired);
      }
      final parsed = DateTime.tryParse(rawExpires)?.toUtc();
      if (parsed == null) {
        return const PushPayloadParseResult.rejected(PushPayloadParseStatus.expired);
      }
      final referenceNow = (now ?? DateTime.now()).toUtc();
      if (!parsed.isAfter(referenceNow)) {
        return const PushPayloadParseResult.rejected(PushPayloadParseStatus.expired);
      }
      expiresAt = parsed;
    }

    String? conversationId;
    if (data.containsKey('conversationId')) {
      final rawConvId = (data['conversationId'] ?? '').trim();
      if (rawConvId.isEmpty || !_mongoObjectIdPattern.hasMatch(rawConvId)) {
        return const PushPayloadParseResult.rejected(PushPayloadParseStatus.unsafeTarget);
      }
      conversationId = rawConvId;
    }

    final (notificationId, notifOk) = _parseOptionalScopeId(data, 'notificationId');
    final (tenantId, tenantOk) = _parseOptionalScopeId(data, 'tenantId');
    final (recipientUserId, recipientOk) = _parseOptionalScopeId(data, 'recipientUserId');
    final (studentId, studentOk) = _parseOptionalScopeId(data, 'studentId');
    if (!notifOk || !tenantOk || !recipientOk || !studentOk) {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.malformedScope);
    }

    final isGenericRefresh = genericRefreshTypes.contains(type);
    if (!isGenericRefresh && tenantId == null) {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.missingRequiredScope);
    }
    if (type == 'chat.message.created' && conversationId == null) {
      return const PushPayloadParseResult.rejected(PushPayloadParseStatus.missingRequiredScope);
    }

    return PushPayloadParseResult.valid(
      PushPayloadEnvelope(
        version: version,
        type: type,
        eventId: eventId,
        conversationId: conversationId,
        notificationId: notificationId,
        tenantId: tenantId,
        recipientUserId: recipientUserId,
        studentId: studentId,
        expiresAt: expiresAt,
      ),
    );
  }
}

/// Kiểm tra xem sự kiện [envelope] có yêu cầu danh sách con đã xác minh khi người dùng là Phụ huynh hay không.
bool requiresVerifiedParentChildScope(PushPayloadEnvelope envelope, PushSessionContext session) =>
    session.role == UserRole.parent &&
    (envelope.studentId != null || PushPayloadParser.parentChildScopedTypes.contains(envelope.type));

/// Kiểm tra phạm vi âm tính (cross-tenant / sai người nhận / chưa xác minh hoặc sai học sinh của Phụ huynh)
/// trước khi cho phép bất kỳ invalidation hay điều hướng nào xảy ra (`MTEST-14` / `AUD-06`).
bool isPushEnvelopeAllowedInSession(PushPayloadEnvelope envelope, PushSessionContext session) {
  if (!session.isAuthenticated) return false;
  final isGenericRefresh = PushPayloadParser.genericRefreshTypes.contains(envelope.type);
  if (!isGenericRefresh && envelope.tenantId == null) {
    return false;
  }
  if (envelope.tenantId != null && envelope.tenantId != session.tenantId) {
    return false;
  }
  if (envelope.recipientUserId != null && envelope.recipientUserId != session.userId) {
    return false;
  }
  if (requiresVerifiedParentChildScope(envelope, session)) {
    if (!session.isChildScopeVerified) return false;
    final allowed = session.allowedStudentIds;
    if (allowed == null || allowed.isEmpty) return false;
    if (envelope.studentId != null && !allowed.contains(envelope.studentId)) {
      return false;
    }
  }
  return true;
}

/// Ánh xạ [PushPayloadEnvelope] đã kiểm chứng sang đích điều hướng nội bộ qua allowlist [resolveNotificationLink].
///
/// SECURITY:
/// - Không bao giờ tin URL trực tiếp từ payload; chỉ dựng canonical internal link từ `type` đã duyệt
///   rồi đi qua `resolveNotificationLink` (kiểm tra vai trò, chức danh phụ và `TenantModules`).
/// - Nếu phân hệ đích đang tắt nhưng hộp thư thông báo vẫn bật, trả về trang thông báo an toàn của đúng vai trò.
NotificationNavTarget? resolvePushTarget(PushPayloadEnvelope envelope, PushSessionContext session) {
  if (!isPushEnvelopeAllowedInSession(envelope, session)) return null;

  final (canonicalLink, metadata) = _canonicalLinkForType(envelope, session.role);
  if (canonicalLink != null) {
    final synthetic = AppNotification(
      id: envelope.notificationId ?? envelope.eventId,
      title: '',
      message: '',
      type: envelope.type,
      link: canonicalLink,
      isRead: false,
      metadata: metadata,
    );
    final target = resolveNotificationLink(
      synthetic,
      session.role,
      position: session.position,
      isModuleEnabled: session.isModuleEnabled,
    );
    if (target != null) return target;
  }

  return _safeNotificationsInboxFallback(session);
}

(String?, Map<String, String>) _canonicalLinkForType(PushPayloadEnvelope envelope, UserRole role) {
  return switch (envelope.type) {
    'chat.message.created' || 'chat.refresh' => (
      envelope.conversationId != null ? '/chat/conversations/${envelope.conversationId}' : '/chat',
      <String, String>{if (envelope.conversationId != null) 'conversationId': envelope.conversationId!},
    ),
    'attendance.updated' => ('/attendance', const <String, String>{}),
    'care.updated' =>
      role == UserRole.parent
          ? ('/parent-portal?tab=care', const <String, String>{'tab': 'care'})
          : (null, const <String, String>{}),
    'pickup.updated' => ('/pickups', const <String, String>{}),
    'leave.requested' || 'leave.reviewed' => ('/attendance/leave-requests', const <String, String>{}),
    'tuition.updated' => ('/finance', const <String, String>{}),
    'staff.notice' => ('/internal-notices', const <String, String>{}),
    'announcement.published' =>
      role == UserRole.parent
          ? ('/parent-portal?tab=announcements', const <String, String>{'tab': 'announcements'})
          : (null, const <String, String>{}),
    'notification.refresh' => (null, const <String, String>{}),
    _ => (null, const <String, String>{}),
  };
}

NotificationNavTarget? _safeNotificationsInboxFallback(PushSessionContext session) {
  if (!session.isModuleEnabled(TenantModules.notifications)) return null;
  final prefix = switch (session.role) {
    UserRole.parent => '/parent',
    UserRole.teacher => '/teacher',
    UserRole.principal => '/principal',
    UserRole.chef => '/chef',
    UserRole.accountant => '/accountant',
    UserRole.hr => '/hr',
    UserRole.guard => '/guard',
    UserRole.unsupported => '',
  };
  if (prefix.isEmpty) return null;
  final action = (session.role == UserRole.principal || session.role == UserRole.guard)
      ? NotificationNavAction.go
      : NotificationNavAction.push;
  return NotificationNavTarget(path: '$prefix/notifications', action: action);
}

/// Bộ chống xử lý trùng `eventId` giới hạn dung lượng trong RAM và gắn chặt với `generation` của phiên (`MF-22`).
class PushEventDeduplicator {
  PushEventDeduplicator({this.maxEntries = 128});

  final int maxEntries;
  int _generation = 0;
  final LinkedHashSet<String> _seen = LinkedHashSet<String>();

  int get generation => _generation;

  /// Trả về `true` nếu [eventId] chưa từng xử lý trong [eventGeneration] hiện hành và đánh dấu đã thấy.
  bool tryMarkSeen(int eventGeneration, String eventId) {
    final trimmed = eventId.trim();
    if (trimmed.isEmpty || eventGeneration != _generation) return false;
    if (_seen.contains(trimmed)) {
      // Làm mới vị trí LRU.
      _seen
        ..remove(trimmed)
        ..add(trimmed);
      return false;
    }
    if (_seen.length >= maxEntries) {
      _seen.remove(_seen.first);
    }
    _seen.add(trimmed);
    return true;
  }

  /// Sang thế hệ phiên mới (đăng xuất, hết phiên, đổi tài khoản/trường, đăng nhập lại) và xóa sạch lịch sử cũ.
  int advanceGeneration() {
    _seen.clear();
    return ++_generation;
  }
}
