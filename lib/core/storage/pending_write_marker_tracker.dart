import 'dart:convert';

import 'package:equatable/equatable.dart';

/// Các phân hệ nghiệp vụ nhạy cảm cần dấu vết khôi phục tối thiểu xuyên tiến trình (`KX-03`).
enum PendingWriteDomain {
  tuition('tuition'),
  expenses('expenses'),
  guardPickup('guard_pickup'),
  teacherPickup('teacher_pickup');

  const PendingWriteDomain(this.wireName);

  final String wireName;

  static PendingWriteDomain? fromWire(String? raw) {
    for (final value in PendingWriteDomain.values) {
      if (value.wireName == raw) return value;
    }
    return null;
  }
}

/// Danh tính phiên tối thiểu `(tenantId, userId)` để phân vùng dấu vết khôi phục (`AT-10`).
typedef PendingWriteAccountScope = ({String tenantId, String userId});

/// Hàm lấy danh tính phiên hiện tại từ tầng phiên xác thực mà không tạo phụ thuộc vòng.
typedef PendingWriteAccountResolver = PendingWriteAccountScope? Function();

/// Dấu vết thao tác ghi chưa xác minh tối thiểu, TUYỆT ĐỐI KHÔNG CHỨA PII (`KX-03`, `AT-09`).
///
/// INVARIANTS (`03-security-and-privacy.md` §2 & Constitution Principle I):
/// - Cấm tuyệt đối lưu tên trẻ, tên người đón, SĐT, ghi chú, mã OTP, số tiền học phí hay nội dung lương.
/// - Mọi trường chuỗi đều phải khớp mẫu định danh/mã kỹ thuật ASCII an toàn; giá trị chứa khoảng trắng
///   hoặc ký tự ngoài bảng mã định danh sẽ bị từ chối/rỗng hóa ngay khi khởi tạo.
final class PendingWriteMarker extends Equatable {
  PendingWriteMarker({
    required String tenantId,
    required String userId,
    required this.domain,
    required String operationKind,
    String targetId = '',
    String secondaryId = '',
    String classroomId = '',
    String scopeKey = '',
    String idempotencyKey = '',
    required this.recordedAtEpochMs,
    this.storageCorrupted = false,
  }) : tenantId = _requireOpaqueToken(tenantId, 'tenantId'),
       userId = _requireOpaqueToken(userId, 'userId'),
       operationKind = _requireKindToken(operationKind),
       targetId = _sanitizeOptionalOpaqueToken(targetId),
       secondaryId = _sanitizeOptionalOpaqueToken(secondaryId),
       classroomId = _sanitizeOptionalOpaqueToken(classroomId),
       scopeKey = _sanitizeScopeKey(scopeKey),
       idempotencyKey = _sanitizeOptionalOpaqueToken(idempotencyKey, maxLength: 120);

  /// Tạo marker khóa an toàn (fail-closed) khi Keychain/Keystore đọc lỗi hoặc dữ liệu bị hỏng.
  factory PendingWriteMarker.corrupted({
    required String tenantId,
    required String userId,
    required PendingWriteDomain domain,
    int recordedAtEpochMs = 0,
  }) {
    return PendingWriteMarker(
      tenantId: tenantId,
      userId: userId,
      domain: domain,
      operationKind: 'storage_corrupted',
      recordedAtEpochMs: recordedAtEpochMs,
      storageCorrupted: true,
    );
  }

  static final RegExp _opaqueIdPattern = RegExp(r'^[A-Za-z0-9._:-]{1,96}$');
  static final RegExp _idempotencyPattern = RegExp(r'^[A-Za-z0-9._:-]{1,120}$');
  static final RegExp _kindPattern = RegExp(r'^[a-z0-9_]{2,48}$');
  static final RegExp _scopeKeyPattern = RegExp(r'^[0-9]{2,4}-[0-9]{2}(?:-[0-9]{2})?$');

  final String tenantId;
  final String userId;
  final PendingWriteDomain domain;
  final String operationKind;
  final String targetId;
  final String secondaryId;
  final String classroomId;
  final String scopeKey;
  final String idempotencyKey;
  final int recordedAtEpochMs;
  final bool storageCorrupted;

  static String _requireOpaqueToken(String raw, String field) {
    final trimmed = raw.trim();
    if (!_opaqueIdPattern.hasMatch(trimmed)) {
      throw FormatException('Invalid non-PII opaque token for $field');
    }
    return trimmed;
  }

  static String _requireKindToken(String raw) {
    final trimmed = raw.trim();
    if (!_kindPattern.hasMatch(trimmed)) {
      throw const FormatException('Invalid pending write operationKind');
    }
    return trimmed;
  }

  static String _sanitizeOptionalOpaqueToken(String raw, {int maxLength = 96}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final pattern = maxLength == 120 ? _idempotencyPattern : _opaqueIdPattern;
    if (!pattern.hasMatch(trimmed)) return '';
    return trimmed;
  }

  static String _sanitizeScopeKey(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return _scopeKeyPattern.hasMatch(trimmed) ? trimmed : '';
  }

  String toJsonString() => jsonEncode(<String, Object>{
    'v': 1,
    'tenantId': tenantId,
    'userId': userId,
    'domain': domain.wireName,
    'kind': operationKind,
    'targetId': targetId,
    'secondaryId': secondaryId,
    'classroomId': classroomId,
    'scopeKey': scopeKey,
    'idempotencyKey': idempotencyKey,
    'recordedAtMs': recordedAtEpochMs,
  });

  static PendingWriteMarker fromJsonString(
    String raw, {
    required String expectedTenantId,
    required String expectedUserId,
    required PendingWriteDomain expectedDomain,
  }) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('PendingWriteMarker payload must be a JSON object');
    }
    if (decoded['v'] != 1) {
      throw const FormatException('Unsupported PendingWriteMarker schema version');
    }
    final tenantId = decoded['tenantId'];
    final userId = decoded['userId'];
    final domain = PendingWriteDomain.fromWire(decoded['domain'] is String ? decoded['domain'] as String : null);
    final kind = decoded['kind'];
    final recordedAt = decoded['recordedAtMs'];
    if (tenantId is! String ||
        userId is! String ||
        domain == null ||
        kind is! String ||
        recordedAt is! int ||
        tenantId != expectedTenantId ||
        userId != expectedUserId ||
        domain != expectedDomain) {
      throw const FormatException('PendingWriteMarker scope or type mismatch');
    }
    return PendingWriteMarker(
      tenantId: tenantId,
      userId: userId,
      domain: domain,
      operationKind: kind,
      targetId: _readStrictOptionalString(decoded, 'targetId', _opaqueIdPattern),
      secondaryId: _readStrictOptionalString(decoded, 'secondaryId', _opaqueIdPattern),
      classroomId: _readStrictOptionalString(decoded, 'classroomId', _opaqueIdPattern),
      scopeKey: _readStrictOptionalString(decoded, 'scopeKey', _scopeKeyPattern),
      idempotencyKey: _readStrictOptionalString(decoded, 'idempotencyKey', _idempotencyPattern),
      recordedAtEpochMs: recordedAt,
    );
  }

  static String _readStrictOptionalString(Map<dynamic, dynamic> map, String key, RegExp pattern) {
    final value = map[key];
    if (value == null) return '';
    if (value is! String) {
      throw FormatException('PendingWriteMarker field $key must be String');
    }
    if (value.isEmpty) return '';
    if (!pattern.hasMatch(value)) {
      throw FormatException('PendingWriteMarker field $key failed non-PII token validation');
    }
    return value;
  }

  @override
  List<Object?> get props => [
    tenantId,
    userId,
    domain,
    operationKind,
    targetId,
    secondaryId,
    classroomId,
    scopeKey,
    idempotencyKey,
    recordedAtEpochMs,
    storageCorrupted,
  ];
}

/// Cổng lưu trữ bền vững cho [PendingWriteMarker] được phân vùng chặt theo `(tenantId, userId, domain)`.
abstract interface class PendingWriteMarkerStorage {
  Future<PendingWriteMarker?> read({
    required String tenantId,
    required String userId,
    required PendingWriteDomain domain,
  });

  Future<void> write(PendingWriteMarker marker);

  Future<void> clear({required String tenantId, required String userId, required PendingWriteDomain domain});
}

/// Bộ theo dõi dấu vết thao tác ghi theo phiên hiện tại cho các BLoC nghiệp vụ (`KX-03`).
///
/// - Tự gắn `(tenantId, userId)` của phiên đang đăng nhập.
/// - Nếu chưa có phiên hợp lệ thì không đọc/ghi chéo tài khoản.
/// - Nếu tầng lưu trữ ném lỗi hoặc dữ liệu hỏng, trả về [PendingWriteMarker.corrupted] (fail-closed)
///   để BLoC giữ khóa đối soát thay vì mở khóa âm thầm.
class ScopedPendingWriteTracker {
  ScopedPendingWriteTracker({
    required PendingWriteMarkerStorage storage,
    required PendingWriteAccountResolver accountResolver,
    DateTime Function()? clock,
  }) : _storage = storage,
       _accountResolver = accountResolver,
       _clock = clock ?? DateTime.now;

  final PendingWriteMarkerStorage _storage;
  final PendingWriteAccountResolver _accountResolver;
  final DateTime Function() _clock;

  PendingWriteAccountScope? _validScope() {
    final scope = _accountResolver();
    if (scope == null) return null;
    final t = scope.tenantId.trim();
    final u = scope.userId.trim();
    if (!PendingWriteMarker._opaqueIdPattern.hasMatch(t) || !PendingWriteMarker._opaqueIdPattern.hasMatch(u)) {
      return null;
    }
    return (tenantId: t, userId: u);
  }

  Future<PendingWriteMarker?> read(PendingWriteDomain domain) async {
    final scope = _validScope();
    if (scope == null) return null;
    try {
      return await _storage.read(tenantId: scope.tenantId, userId: scope.userId, domain: domain);
    } on Object {
      return PendingWriteMarker.corrupted(
        tenantId: scope.tenantId,
        userId: scope.userId,
        domain: domain,
        recordedAtEpochMs: _clock().millisecondsSinceEpoch,
      );
    }
  }

  Future<PendingWriteMarker?> record({
    required PendingWriteDomain domain,
    required String operationKind,
    String targetId = '',
    String secondaryId = '',
    String classroomId = '',
    String scopeKey = '',
    String idempotencyKey = '',
  }) async {
    final scope = _validScope();
    if (scope == null) return null;
    final marker = PendingWriteMarker(
      tenantId: scope.tenantId,
      userId: scope.userId,
      domain: domain,
      operationKind: operationKind,
      targetId: targetId,
      secondaryId: secondaryId,
      classroomId: classroomId,
      scopeKey: scopeKey,
      idempotencyKey: idempotencyKey,
      recordedAtEpochMs: _clock().millisecondsSinceEpoch,
    );
    try {
      await _storage.write(marker);
    } on Object {
      // Nếu ghi đĩa lỗi, BLoC vẫn giữ khóa RAM trong phiên hiện tại.
    }
    return marker;
  }

  Future<void> clear(PendingWriteDomain domain, {PendingWriteAccountScope? explicitScope}) async {
    final scope = explicitScope ?? _validScope();
    if (scope == null) return;
    try {
      await _storage.clear(tenantId: scope.tenantId, userId: scope.userId, domain: domain);
    } on Object {
      // Giữ an toàn: nếu xóa thất bại, lần đọc tiếp theo vẫn thấy marker để yêu cầu đối soát lại.
    }
  }
}

/// Triển khai trong bộ nhớ phục vụ kiểm thử đơn vị và mô phỏng đóng tiến trình (`AT-08..10`).
class InMemoryPendingWriteMarkerStorage implements PendingWriteMarkerStorage {
  final Map<String, String> _rawEntries = <String, String>{};

  Map<String, String> get rawEntries => Map<String, String>.unmodifiable(_rawEntries);

  static String storageKey({required String tenantId, required String userId, required PendingWriteDomain domain}) =>
      'pending_write.v1.${tenantId.trim()}.${userId.trim()}.${domain.wireName}';

  void seedRawEntry(String key, String rawValue) {
    _rawEntries[key] = rawValue;
  }

  @override
  Future<PendingWriteMarker?> read({
    required String tenantId,
    required String userId,
    required PendingWriteDomain domain,
  }) async {
    final key = storageKey(tenantId: tenantId, userId: userId, domain: domain);
    final raw = _rawEntries[key];
    if (raw == null || raw.isEmpty) return null;
    return PendingWriteMarker.fromJsonString(
      raw,
      expectedTenantId: tenantId.trim(),
      expectedUserId: userId.trim(),
      expectedDomain: domain,
    );
  }

  @override
  Future<void> write(PendingWriteMarker marker) async {
    final key = storageKey(tenantId: marker.tenantId, userId: marker.userId, domain: marker.domain);
    _rawEntries[key] = marker.toJsonString();
  }

  @override
  Future<void> clear({required String tenantId, required String userId, required PendingWriteDomain domain}) async {
    final key = storageKey(tenantId: tenantId, userId: userId, domain: domain);
    _rawEntries.remove(key);
  }
}
