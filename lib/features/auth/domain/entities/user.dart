import 'package:equatable/equatable.dart';

/// Vai trò người dùng được định nghĩa trong `UserSchema` của máy chủ Hoa Nắng.
enum UserRole {
  parent('parent', 'Phụ huynh'),
  teacher('teacher', 'Giáo viên'),
  admin('admin', 'Quản trị viên'),
  principal('principal', 'Hiệu trưởng'),
  accountant('accountant', 'Kế toán'),
  chef('chef', 'Nhà bếp'),
  guard('guard', 'Bảo vệ'),
  hr('hr', 'Nhân sự'),
  unknown('unknown', 'Chưa xác định');

  const UserRole(this.rawValue, this.vietnameseLabel);

  final String rawValue;
  final String vietnameseLabel;

  /// Kiểm tra vai trò có được hỗ trợ trong phạm vi ứng dụng di động hay không.
  bool get isSupportedInMvp =>
      this == UserRole.parent ||
      this == UserRole.teacher ||
      this == UserRole.guard;

  static UserRole fromRaw(String? value) {
    for (final role in UserRole.values) {
      if (role.rawValue == value) return role;
    }
    return UserRole.unknown;
  }
}

/// Thực thể Người dùng đã xác thực từ `/api/auth/login` hoặc `/api/auth/me`.
class User extends Equatable {
  const User({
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

  /// Định danh MongoDB `_id` của tài khoản.
  final String id;

  /// Tên đăng nhập.
  final String username;

  /// Vai trò đã được máy chủ xác minh.
  final UserRole role;

  /// Họ và tên hiển thị (`profile.fullName`).
  final String fullName;

  /// Số điện thoại liên hệ (`profile.phone`).
  final String phone;

  /// Địa chỉ email (`profile.email`).
  final String email;

  /// Địa chỉ cư trú (`profile.address`).
  final String address;

  /// Trạng thái tài khoản (`active`, `inactive`, `suspended`, `locked`).
  final String status;

  /// Danh sách `studentId` đã được nhà trường liên kết (`parentInfo.studentIds`).
  final List<String> linkedStudentIds;

  /// Danh sách tên quyền chi tiết (`permissions`).
  final List<String> permissions;

  /// Kiểm tra tài khoản có vai trò Phụ huynh (`parent`) hay không.
  bool get isParent => role == UserRole.parent;

  /// Kiểm tra tài khoản có vai trò Giáo viên (`teacher`) hay không.
  bool get isTeacher => role == UserRole.teacher;

  /// Kiểm tra tài khoản có vai trò Bảo vệ trực cổng (`guard`) hay không.
  bool get isGuard => role == UserRole.guard;

  /// Kiểm tra tài khoản thuộc nhóm Quản trị/Nhân sự web (`!role.isSupportedInMvp`).
  bool get isAdminOrStaff => !role.isSupportedInMvp;

  @override
  List<Object?> get props => [
    id,
    username,
    role,
    fullName,
    phone,
    email,
    address,
    status,
    linkedStudentIds,
    permissions,
  ];
}
