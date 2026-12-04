import '../../../../l10n/gen/pure_l10n.dart';

/// Quy tắc phân quyền cấp bậc & bảo vệ nghiệp vụ cho vai trò Nhân sự (HR).
///
/// NOTE: Thuần Dart (không import Flutter) để dùng thống nhất ở cả tầng domain,
/// data (chặn trước khi gọi API) và presentation (ẩn/khóa nút & lọc dropdown).
/// Khớp 100% `systemUserController.js`, `hrController.js` và
/// `internalCommunicationController.js`.
abstract final class HrHierarchyGuard {
  /// Các nhóm vai trò HR được phép gán khi tạo/đổi vai trò tài khoản nội bộ.
  ///
  /// SECURITY: `admin` bị loại hoàn toàn; `principal` chỉ hợp lệ khi kèm
  /// `position == 'vice_principal'` (Phó Hiệu trưởng).
  static const List<String> hrAssignableRoles = ['teacher', 'chef', 'accountant', 'hr', 'guard', 'principal'];

  /// Danh mục chức danh hợp lệ theo từng nhóm vai trò mà HR được phép gán.
  ///
  /// SECURITY: Tuyệt đối loại `'principal'` (Hiệu trưởng) khỏi lựa chọn của HR.
  static const Map<String, List<String>> hrPositionsByRole = {
    'principal': ['vice_principal'],
    'teacher': ['teacher', 'head_teacher', 'assistant_teacher', 'youth_leader'],
    'accountant': ['accountant', 'chief_accountant'],
    'chef': ['chef', 'head_chef', 'kitchen_helper'],
    'hr': ['hr', 'office_admin'],
    'guard': ['security', 'nurse', 'cleaner', 'maintenance', 'driver'],
  };

  /// Toàn bộ chức danh hồ sơ nhân sự mà HR được phép tạo/bổ nhiệm (không có `principal`/`admin`).
  static const List<String> hrAssignablePositions = [
    'vice_principal',
    'head_teacher',
    'teacher',
    'assistant_teacher',
    'youth_leader',
    'chief_accountant',
    'accountant',
    'head_chef',
    'chef',
    'kitchen_helper',
    'hr',
    'office_admin',
    'security',
    'nurse',
    'cleaner',
    'maintenance',
    'driver',
  ];

  /// Nhãn bản địa hóa cho nhóm vai trò tài khoản nội bộ.
  static Map<String, String> get roleLabels => {
    'admin': PureL10n.pHrRoleAdmin(),
    'principal': PureL10n.pHrRolePrincipal(),
    'teacher': PureL10n.pHrRoleTeacher(),
    'accountant': PureL10n.pHrRoleAccountant(),
    'chef': PureL10n.pHrRoleChef(),
    'hr': PureL10n.pHrRoleHr(),
    'guard': PureL10n.pHrRoleGuard(),
  };

  static String roleLabel(String role) => roleLabels[role] ?? role;

  /// Danh sách chức danh hợp lệ mà HR được chọn khi gán [role].
  static List<String> validPositionsForHrRole(String role) => hrPositionsByRole[role] ?? const [];

  /// Chức danh mặc định an toàn khi HR chọn một [role].
  static String defaultPositionForHrRole(String role) {
    final list = validPositionsForHrRole(role);
    return list.isNotEmpty ? list.first : 'teacher';
  }

  /// Quy đổi chức danh sang `payrollRole` khớp `ACCOUNT_ROLE_BY_POSITION` của backend.
  static String payrollRoleFromPosition(String position) => switch (position) {
    'principal' || 'vice_principal' => 'principal',
    'youth_leader' || 'head_teacher' || 'teacher' || 'assistant_teacher' => 'teacher',
    'chief_accountant' || 'accountant' => 'accountant',
    'head_chef' || 'chef' || 'kitchen_helper' => 'chef',
    'hr' || 'office_admin' => 'hr',
    'security' || 'nurse' || 'cleaner' || 'maintenance' || 'driver' => 'guard',
    _ => 'teacher',
  };

  /// Kiểm tra HR có được phép gán cặp ([role], [position]) hay không.
  static bool canHrAssignRole(String role, {String position = ''}) {
    if (role == 'admin') return false;
    if (role == 'principal') return position == 'vice_principal';
    if (!hrPositionsByRole.containsKey(role)) return false;
    if (position.isEmpty) return true;
    return hrPositionsByRole[role]!.contains(position);
  }

  /// Kiểm tra HR có được phép bổ nhiệm chức danh [position] trên hồ sơ nhân sự hay không.
  static bool canHrAssignEmployeePosition(String position) {
    if (position == 'admin' || position == 'principal') return false;
    return hrAssignablePositions.contains(position);
  }

  /// Lý do bị khóa khi HR muốn sửa/đổi vai trò/vô hiệu hóa một tài khoản nội bộ;
  /// trả `null` nếu được phép thao tác.
  static String? accountRestrictionReason({
    required String targetId,
    required String targetRole,
    required String targetPosition,
    String? currentUserId,
  }) {
    if (currentUserId != null && currentUserId.isNotEmpty && targetId == currentUserId) {
      return PureL10n.pHrGuardSelfAccount();
    }
    if (targetRole == 'admin') {
      return PureL10n.pHrGuardAdminAccount();
    }
    if (targetRole == 'principal' && targetPosition != 'vice_principal') {
      return PureL10n.pHrGuardPrincipalAccount();
    }
    return null;
  }

  static bool canHrManageAccount({
    required String targetId,
    required String targetRole,
    required String targetPosition,
    String? currentUserId,
  }) =>
      accountRestrictionReason(
        targetId: targetId,
        targetRole: targetRole,
        targetPosition: targetPosition,
        currentUserId: currentUserId,
      ) ==
      null;

  /// Lý do bị khóa khi HR muốn sửa hoặc cho nghỉ việc một hồ sơ nhân sự;
  /// trả `null` nếu được phép.
  static String? employeeRestrictionReason({
    required String position,
    required String payrollRole,
    String? linkedRole,
    String? linkedUserId,
    String? currentUserId,
    bool forResign = false,
  }) {
    if (linkedRole == 'admin') {
      return PureL10n.pHrGuardAdminProfile();
    }
    final isPrincipalHead =
        position == 'principal' && (payrollRole == 'principal' || linkedRole == 'principal' || linkedRole == null);
    if (isPrincipalHead) {
      return PureL10n.pHrGuardPrincipalProfile();
    }
    if (forResign && currentUserId != null && currentUserId.isNotEmpty && linkedUserId == currentUserId) {
      return PureL10n.pHrGuardSelfResign();
    }
    return null;
  }

  static bool canHrManageEmployee({
    required String position,
    required String payrollRole,
    String? linkedRole,
    String? linkedUserId,
    String? currentUserId,
    bool forResign = false,
  }) =>
      employeeRestrictionReason(
        position: position,
        payrollRole: payrollRole,
        linkedRole: linkedRole,
        linkedUserId: linkedUserId,
        currentUserId: currentUserId,
        forResign: forResign,
      ) ==
      null;
}

/// Ràng buộc gửi thông báo nội bộ cho vai trò HR (`internalCommunicationController.js`).
///
/// SECURITY: Backend trả 403 nếu HR gửi `category == 'directive'` hoặc
/// `priority` thuộc `['high', 'urgent']`.
abstract final class HrAnnouncementGuard {
  static const List<String> allowedCategories = ['general', 'meeting', 'shift'];
  static const String allowedPriority = 'normal';

  static const List<String> targetRoleOptions = ['teacher', 'chef', 'accountant', 'guard', 'hr', 'principal'];

  static bool isAllowedForHr({required String category, required String priority}) =>
      allowedCategories.contains(category) && priority == allowedPriority;

  static bool requiresEventAt(String category) => category == 'meeting' || category == 'shift';

  static String categoryLabel(String category) => switch (category) {
    'general' => PureL10n.pHrAnnCatGeneral(),
    'meeting' => PureL10n.pHrAnnCatMeeting(),
    'shift' => PureL10n.pHrAnnCatShift(),
    'directive' => PureL10n.pHrAnnCatDirective(),
    _ => category,
  };

  static String priorityLabel(String priority) => switch (priority) {
    'normal' => PureL10n.pHrAnnPrioNormal(),
    'high' => PureL10n.pHrAnnPrioHigh(),
    'urgent' => PureL10n.pHrAnnPrioUrgent(),
    _ => priority,
  };
}
