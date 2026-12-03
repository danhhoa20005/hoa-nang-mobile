import 'package:equatable/equatable.dart';

/// Tài khoản nội bộ trường (`GET /system/accounts`).
class InternalAccount extends Equatable {
  const InternalAccount({
    required this.id,
    required this.username,
    required this.role,
    required this.position,
    required this.fullName,
    required this.status,
    this.phone = '',
    this.email = '',
    this.campus = '',
    this.departmentCode = '',
    this.departmentName = '',
    this.employeeCode = '',
    this.createdAt,
    this.lastLogin,
  });

  final String id;
  final String username;
  final String role;
  final String position;
  final String fullName;
  final String status;
  final String phone;
  final String email;
  final String campus;
  final String departmentCode;
  final String departmentName;
  final String employeeCode;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  bool get isActive => status == 'active';

  @override
  List<Object?> get props => [
    id,
    username,
    role,
    position,
    fullName,
    status,
    phone,
    email,
    campus,
    departmentCode,
    departmentName,
    employeeCode,
    createdAt,
    lastLogin,
  ];
}

/// Dữ liệu tạo tài khoản nội bộ mới (`POST /system/accounts`).
class InternalAccountCreateInput extends Equatable {
  const InternalAccountCreateInput({
    required this.username,
    required this.password,
    required this.fullName,
    required this.role,
    required this.position,
    this.phone = '',
    this.email = '',
    this.campus = '',
  });

  final String username;
  final String password;
  final String fullName;
  final String role;
  final String position;
  final String phone;
  final String email;
  final String campus;

  @override
  List<Object?> get props => [username, password, fullName, role, position, phone, email, campus];
}

/// Dữ liệu cập nhật thông tin tài khoản nội bộ (`PATCH /system/accounts/:id`).
class InternalAccountUpdateInput extends Equatable {
  const InternalAccountUpdateInput({
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.status,
    this.password,
  });

  final String fullName;
  final String phone;
  final String email;
  final String? status;
  final String? password;

  @override
  List<Object?> get props => [fullName, phone, email, status, password];
}

/// Kết quả đồng bộ tài khoản nội bộ ↔ hồ sơ nhân sự (`POST /hr/staff-accounts/sync`).
class StaffAccountSyncResult extends Equatable {
  const StaffAccountSyncResult({required this.createdCount, required this.existingCount, required this.message});

  final int createdCount;
  final int existingCount;
  final String message;

  @override
  List<Object?> get props => [createdCount, existingCount, message];
}
