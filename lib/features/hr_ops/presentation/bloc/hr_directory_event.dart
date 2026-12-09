import 'package:equatable/equatable.dart';

import '../../domain/entities/hr_directory_entities.dart';

/// Phân đoạn trong Tab 1 (Hồ sơ nhân sự / Tài khoản nội bộ).
enum HrDirectorySegment { employees, accounts }

sealed class HrDirectoryEvent extends Equatable {
  const HrDirectoryEvent();

  @override
  List<Object?> get props => const [];
}

/// Nhóm sự kiện tải hoặc làm mới toàn bộ danh mục nhân sự & tài khoản (`restartable` chung).
sealed class HrDirectoryLoadEvent extends HrDirectoryEvent {
  const HrDirectoryLoadEvent();
}

final class HrDirectoryStarted extends HrDirectoryLoadEvent {
  const HrDirectoryStarted();
}

final class HrDirectoryRefreshed extends HrDirectoryLoadEvent {
  const HrDirectoryRefreshed();
}

/// Nhóm sự kiện cập nhật bộ lọc, tab, chế độ ẩn/hiện PII và xóa thông báo đồng bộ.
sealed class HrDirectoryUiStateEvent extends HrDirectoryEvent {
  const HrDirectoryUiStateEvent();
}

final class HrDirectorySegmentChanged extends HrDirectoryUiStateEvent {
  const HrDirectorySegmentChanged(this.segment);

  final HrDirectorySegment segment;

  @override
  List<Object?> get props => [segment];
}

final class HrDirectorySearchChanged extends HrDirectoryUiStateEvent {
  const HrDirectorySearchChanged(this.query, {this.resetFilters = false});

  final String query;
  final bool resetFilters;

  @override
  List<Object?> get props => [query, resetFilters];
}

final class HrDirectoryStatusFilterChanged extends HrDirectoryUiStateEvent {
  const HrDirectoryStatusFilterChanged(this.status);

  final String status;

  @override
  List<Object?> get props => [status];
}

final class HrDirectoryDepartmentFilterChanged extends HrDirectoryUiStateEvent {
  const HrDirectoryDepartmentFilterChanged(this.departmentId);

  final String? departmentId;

  @override
  List<Object?> get props => [departmentId];
}

final class HrDirectoryPrivacyToggled extends HrDirectoryUiStateEvent {
  const HrDirectoryPrivacyToggled();
}

final class HrDirectoryPrivacyHidden extends HrDirectoryUiStateEvent {
  const HrDirectoryPrivacyHidden();
}

final class HrEmployeeSaved extends HrDirectoryEvent {
  const HrEmployeeSaved({this.employeeId, required this.input, this.existingTarget});

  final String? employeeId;
  final EmployeeDraftInput input;
  final HrEmployee? existingTarget;

  @override
  List<Object?> get props => [employeeId, input, existingTarget];
}

final class HrEmployeeResigned extends HrDirectoryEvent {
  const HrEmployeeResigned({required this.employee, this.currentUserId, this.reason = ''});

  final HrEmployee employee;
  final String? currentUserId;
  final String reason;

  @override
  List<Object?> get props => [employee, currentUserId, reason];
}

final class HrEmployeeHistoryRequested extends HrDirectoryEvent {
  const HrEmployeeHistoryRequested(this.employeeId);

  final String employeeId;

  @override
  List<Object?> get props => [employeeId];
}

final class HrAccountsSyncRequested extends HrDirectoryEvent {
  const HrAccountsSyncRequested();
}

final class HrAccountCreated extends HrDirectoryEvent {
  const HrAccountCreated(this.input);

  final InternalAccountCreateInput input;

  @override
  List<Object?> get props => [input];
}

final class HrAccountUpdated extends HrDirectoryEvent {
  const HrAccountUpdated({required this.account, required this.input, this.currentUserId});

  final InternalAccount account;
  final InternalAccountUpdateInput input;
  final String? currentUserId;

  @override
  List<Object?> get props => [account, input, currentUserId];
}

final class HrAccountRoleChanged extends HrDirectoryEvent {
  const HrAccountRoleChanged({
    required this.account,
    required this.role,
    required this.position,
    this.releaseClassroomAssignments = false,
    this.currentUserId,
  });

  final InternalAccount account;
  final String role;
  final String position;
  final bool releaseClassroomAssignments;
  final String? currentUserId;

  @override
  List<Object?> get props => [account, role, position, releaseClassroomAssignments, currentUserId];
}

final class HrAccountDeactivated extends HrDirectoryEvent {
  const HrAccountDeactivated({required this.account, this.currentUserId});

  final InternalAccount account;
  final String? currentUserId;

  @override
  List<Object?> get props => [account, currentUserId];
}

final class HrDirectoryFeedbackCleared extends HrDirectoryUiStateEvent {
  const HrDirectoryFeedbackCleared();
}
