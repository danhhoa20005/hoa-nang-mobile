// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get classroomsSwitchClass => 'Choose class';

  @override
  String classroomsStudentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count students', one: '1 student');
    return '$_temp0';
  }

  @override
  String get classroomsNoClasses => 'You have not been assigned to any class.';

  @override
  String get appName => 'Hoa Nang School';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSend => 'Send';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonSearch => 'Search';

  @override
  String get commonToday => 'Today';

  @override
  String get commonNote => 'Note';

  @override
  String get commonOptional => 'Optional';

  @override
  String commonUpdatedAt(String time) {
    return 'Updated at $time';
  }

  @override
  String get commonStaleData => 'Data may be outdated — pull down to refresh';

  @override
  String get commonOffline => 'You are offline. Displayed data may not be up to date.';

  @override
  String get commonDiscardTitle => 'Discard unsaved changes?';

  @override
  String get commonDiscardMessage => 'The changes you entered will be lost.';

  @override
  String get commonDiscard => 'Discard';

  @override
  String get commonKeepEditing => 'Keep editing';

  @override
  String get commonEmptyTitle => 'Nothing here yet';

  @override
  String get commonRequiredField => 'This field is required';

  @override
  String get commonNotAvailable => '—';

  @override
  String get errorNetwork => 'Cannot reach the server. Check your connection and try again.';

  @override
  String get errorTimeout => 'The server took too long to respond. Please retry.';

  @override
  String get errorTimeoutMutation => 'Result unknown. Refresh to verify before sending again.';

  @override
  String get errorBadRequest => 'Invalid data.';

  @override
  String get errorUnauthorized => 'Your session is no longer valid.';

  @override
  String get errorForbidden => 'You do not have permission to access this feature.';

  @override
  String get errorModuleDisabled => 'This module is not enabled for your school.';

  @override
  String get errorNotFound => 'Not found, or outside your access scope.';

  @override
  String get errorConflict => 'Data has changed. Please refresh.';

  @override
  String get errorValidation => 'The information does not meet requirements.';

  @override
  String get errorRateLimited => 'Too many requests. Please wait a moment.';

  @override
  String get errorModuleUnavailable => 'This feature is not available yet.';

  @override
  String get errorMaintenance => 'The system is under maintenance. Please come back later.';

  @override
  String get errorServer => 'Server error. Please try again later.';

  @override
  String get errorMalformed => 'Unexpected response format.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginSubtitle => 'For parents and teachers';

  @override
  String get authUsername => 'Username';

  @override
  String get authPassword => 'Password';

  @override
  String get authSchoolCode => 'School code';

  @override
  String get authSchoolCodeHint => 'e.g. HOANANG-A';

  @override
  String get authSchoolCodeRequired => 'This account exists in several schools. Please enter the school code.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSubmit => 'Sign in';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authForgotPasswordMessage =>
      'Please contact the school office to reset your password. Self-service reset is not supported.';

  @override
  String get authNoRegistration => 'Accounts are issued by the school. Self-registration is not supported.';

  @override
  String get authInvalidCredentials => 'Incorrect username or password.';

  @override
  String get authAccountLocked => 'This account is locked. Please contact the school.';

  @override
  String get authTenantSuspended => 'This school is suspended. Please contact the school.';

  @override
  String get authSessionExpired => 'Your session has expired. Please sign in again.';

  @override
  String get authLoggedOut => 'You have signed out.';

  @override
  String get authPasswordChangedRelogin => 'Password changed. Please sign in again.';

  @override
  String get authEmptyCredentials => 'Please enter username and password.';

  @override
  String get authSplashConnecting => 'Checking your session…';

  @override
  String get authSplashOffline => 'Cannot reach the server to verify your session.';

  @override
  String get authUnsupportedRoleTitle => 'Role not supported';

  @override
  String authUnsupportedRoleMessage(String role) {
    return 'The mobile app is for parents and teachers. Role \"$role\" should use the school\'s web portal.';
  }

  @override
  String get authLogout => 'Sign out';

  @override
  String get authLogoutConfirm => 'Sign out from this device?';

  @override
  String get authContactSchool => 'Contact school';

  @override
  String get passwordTitle => 'Change password';

  @override
  String get passwordCurrent => 'Current password';

  @override
  String get passwordNew => 'New password';

  @override
  String get passwordConfirm => 'Confirm new password';

  @override
  String get passwordRule => '8–72 characters and different from the current password.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get passwordLength => 'New password must be 8–72 characters.';

  @override
  String get passwordSame => 'New password must differ from the current one.';

  @override
  String get passwordWrongCurrent => 'Current password is incorrect.';

  @override
  String get passwordSubmit => 'Update password';

  @override
  String get navHome => 'Home';

  @override
  String get navCareBook => 'Care book';

  @override
  String get navPickup => 'Pickup';

  @override
  String get navMessages => 'Messages';

  @override
  String get navAccount => 'Account';

  @override
  String get navToday => 'Today';

  @override
  String get navClass => 'Class';

  @override
  String get navCare => 'Care';

  @override
  String get navPersonal => 'Me';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusLate => 'Late';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusAbsentPermission => 'Excused';

  @override
  String get statusNotRecorded => 'Not recorded';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusScheduled => 'Scheduled';

  @override
  String get statusConfirmed => 'Handed over';

  @override
  String get statusResponded => 'Responded';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusPartial => 'Partially paid';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get studentsSwitchChild => 'Choose child';

  @override
  String get studentsNoChildren => 'This account is not linked to any student. Please contact the school.';

  @override
  String get studentsLoadChildrenError => 'Could not load your children';
}
