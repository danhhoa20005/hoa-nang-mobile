import '../../domain/entities/user.dart';

/// Mô hình dữ liệu chuyển đổi JSON ↔ [User] đối chiếu từ `authController.js`.
class UserModel {
  const UserModel({
    required this.id,
    required this.username,
    required this.role,
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.status = 'active',
    this.linkedStudentIds = const [],
    this.permissions = const [],
  });

  final String id;
  final String username;
  final String role;
  final String fullName;
  final String phone;
  final String email;
  final String address;
  final String status;
  final List<String> linkedStudentIds;
  final List<String> permissions;

  /// Giải mã an toàn từ JSON của `/api/auth/login` (`user`) hoặc `/api/auth/me`.
  factory UserModel.fromJson(Map<String, dynamic> rawJson) {
    final json = rawJson['user'] is Map<String, dynamic>
        ? rawJson['user'] as Map<String, dynamic>
        : rawJson;

    final profile = json['profile'] is Map<String, dynamic>
        ? json['profile'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final parentInfo = json['parentInfo'] is Map<String, dynamic>
        ? json['parentInfo'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawStudentIds = parentInfo['studentIds'] ?? json['studentIds'];
    final studentIds = <String>[];
    if (rawStudentIds is List) {
      for (final item in rawStudentIds) {
        if (item is String && item.isNotEmpty) {
          studentIds.add(item);
        } else if (item is Map<String, dynamic> && item['_id'] != null) {
          studentIds.add(item['_id'].toString());
        }
      }
    }

    final rawPermissions = json['permissions'];
    final parsedPermissions = <String>[];
    if (rawPermissions is List) {
      for (final item in rawPermissions) {
        if (item is String && item.isNotEmpty) {
          parsedPermissions.add(item);
        } else if (item is Map<String, dynamic> && item['name'] is String) {
          parsedPermissions.add(item['name'] as String);
        }
      }
    }

    final username = (json['username'] ?? '').toString().trim();
    final fullName = (profile['fullName'] ?? json['fullName'] ?? username)
        .toString()
        .trim();

    return UserModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      username: username,
      role: (json['role'] ?? 'unknown').toString(),
      fullName: fullName.isEmpty ? username : fullName,
      phone: (profile['phone'] ?? json['phone'] ?? '').toString(),
      email: (profile['email'] ?? json['email'] ?? '').toString(),
      address: (profile['address'] ?? json['address'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
      linkedStudentIds: studentIds,
      permissions: parsedPermissions,
    );
  }

  /// Chuyển đổi sang thực thể miền [User].
  User toEntity() {
    return User(
      id: id,
      username: username,
      role: UserRole.fromRaw(role),
      fullName: fullName,
      phone: phone,
      email: email,
      address: address,
      status: status,
      linkedStudentIds: linkedStudentIds,
      permissions: permissions,
    );
  }
}
