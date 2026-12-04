// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get announcementsTitle => 'Class announcements';

  @override
  String get announcementsNewTitle => 'New class announcement';

  @override
  String get announcementsNewAction => 'New announcement';

  @override
  String get announcementsEmptyTitle => 'No class announcements yet';

  @override
  String get announcementsEmptyMessage => 'Announcements from homeroom teachers will appear here.';

  @override
  String get announcementsTargetClass => 'Target classroom';

  @override
  String get announcementsTitleLabel => 'Announcement title';

  @override
  String get announcementsTitleHint => 'e.g. Weekend field trip schedule';

  @override
  String get announcementsTitleError => 'Title must be between 1 and 160 characters.';

  @override
  String get announcementsContentLabel => 'Content';

  @override
  String get announcementsContentHint => 'Write details for all parents in the class…';

  @override
  String get announcementsContentError => 'Content must be between 1 and 2000 characters.';

  @override
  String get announcementsSubmit => 'Send to class parents';

  @override
  String get announcementsConfirmTitle => 'Send class announcement?';

  @override
  String announcementsConfirmMessage(String className) {
    return 'This announcement will be sent to all parents in $className and cannot be recalled.';
  }

  @override
  String get announcementsCreatedSuccess => 'Announcement sent to class parents.';

  @override
  String announcementsByAuthor(String author, String time) {
    return '$author · $time';
  }

  @override
  String get attendanceParentTitle => 'Attendance';

  @override
  String get attendanceTeacherTitle => 'Class attendance';

  @override
  String get attendanceNoChild => 'No child is linked to this account yet.';

  @override
  String get attendanceRequestLeave => 'Request leave';

  @override
  String get attendancePrevMonth => 'Previous month';

  @override
  String get attendanceNextMonth => 'Next month';

  @override
  String get attendanceSummaryTitle => 'Monthly summary';

  @override
  String get attendanceCalendarTitle => 'Attendance calendar';

  @override
  String get attendanceDetailsTitle => 'Daily details';

  @override
  String get attendanceEmptyMonth => 'No attendance records for this month yet.';

  @override
  String get attendanceShortPresent => 'P';

  @override
  String get attendanceShortLate => 'L';

  @override
  String get attendanceShortAbsent => 'A';

  @override
  String get attendanceShortAbsentPermission => 'E';

  @override
  String get attendanceCheckIn => 'Check-in';

  @override
  String get attendanceCheckOut => 'Check-out';

  @override
  String get attendancePicker => 'Picked up by';

  @override
  String get attendanceRecordedBy => 'Recorded by';

  @override
  String get attendanceEmptyClass => 'No enrolled students in this class yet.';

  @override
  String get attendanceMarkAllPresent => 'Mark all present';

  @override
  String get attendanceUnsavedTag => 'Unsaved';

  @override
  String get attendanceAddNote => 'Add note';

  @override
  String get attendanceEditNote => 'Edit note';

  @override
  String attendanceNoteSheetTitle(String name) {
    return 'Note · $name';
  }

  @override
  String get attendanceNoteHint => 'Enter attendance note (up to 500 characters)';

  @override
  String get attendanceClearNote => 'Clear note';

  @override
  String attendanceSaveCount(int count) {
    return 'Save attendance ($count)';
  }

  @override
  String get attendanceNoChanges => 'No changes to save';

  @override
  String get attendanceDiscardMessage => 'Your unsaved attendance edits will be lost.';

  @override
  String attendanceSaveAllSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count students', one: '1 student');
    return 'Saved attendance for $_temp0.';
  }

  @override
  String attendanceSavePartial(int saved, int failed) {
    return 'Saved $saved, failed $failed. Please check highlighted rows.';
  }

  @override
  String get attendanceSaveUnknown => 'Some save results are unknown due to timeout. Reloaded from server to verify.';

  @override
  String get attendanceRowUnknown =>
      'Save result unknown due to timeout — reloaded latest status from server to verify.';

  @override
  String get attendanceRowAlreadyExists =>
      'Student already had a record on the server — updated to latest server data.';

  @override
  String get attendanceRowFailed => 'Could not save this student. Please review and try again.';

  @override
  String get chatNewMessage => 'New message';

  @override
  String get chatSearchHint => 'Search by contact, child, or class';

  @override
  String get chatEmptyTitle => 'No conversations yet';

  @override
  String get chatEmptyMessage => 'Start a direct conversation with a teacher or parent.';

  @override
  String get chatSearchEmptyTitle => 'No matching conversations';

  @override
  String get chatNoMessagesPreview => 'No messages yet';

  @override
  String chatUnreadSemantic(int count) {
    return '$count unread messages';
  }

  @override
  String get chatContactsTitle => 'New message';

  @override
  String get chatContactsSearchHint => 'Search by name, child, or class';

  @override
  String get chatContactsEmptyTitle => 'No available contacts';

  @override
  String get chatContactsEmptyMessage => 'Contacts only include homeroom teachers and linked parents.';

  @override
  String get chatThreadEmptyTitle => 'No messages yet';

  @override
  String get chatThreadEmptyMessage => 'Send the first message to start the conversation.';

  @override
  String get chatLoadOlder => 'Load older messages';

  @override
  String get chatInputHint => 'Type a message…';

  @override
  String get chatSending => 'Sending…';

  @override
  String get chatSendFailed => 'Failed to send';

  @override
  String get chatSendUnknown => 'Delivery outcome is unknown (timed out). Refresh to verify before resending.';

  @override
  String get chatCheckDelivery => 'Check again';

  @override
  String get chatRetrySend => 'Resend';

  @override
  String get chatDiscardFailed => 'Discard';

  @override
  String get chatEdited => 'Edited';

  @override
  String get chatDeleted => 'Message deleted';

  @override
  String get chatEditAction => 'Edit message';

  @override
  String get chatDeleteAction => 'Delete message';

  @override
  String get chatEditTitle => 'Edit message';

  @override
  String get chatEditLabel => 'Message text';

  @override
  String get chatDeleteConfirmTitle => 'Delete message?';

  @override
  String get chatDeleteConfirmMessage => 'This message content will be hidden for both participants.';

  @override
  String get chatRefreshTooltip => 'Refresh messages';

  @override
  String chatStudentClass(String student, String className) {
    return '$student · $className';
  }

  @override
  String get chatMoreOptions => 'Conversation options';

  @override
  String get chatArchiveAction => 'Archive conversation';

  @override
  String get chatArchiveConfirmTitle => 'Archive conversation?';

  @override
  String get chatArchiveConfirmMessage =>
      'This conversation will be hidden from your active inbox. New messages later may restore it according to school policy.';

  @override
  String get chatArchivedSuccess => 'Conversation archived.';

  @override
  String get chatSafetyAction => 'Safety & school escalation';

  @override
  String get chatSafetyTitle => 'School messaging safety';

  @override
  String get chatSafetyBody =>
      'Hoa Nang messaging only connects verified parents with their child\'s homeroom teachers.\n\n• To hide a thread from your inbox, choose \"Archive conversation\".\n• For inappropriate content or urgent concerns, take a screenshot and escalate directly to the school office or Principal for official review.';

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
  String get classroomsTitle => 'Class roster';

  @override
  String get classroomsSearchHint => 'Search by student name or code';

  @override
  String get classroomsFilterAll => 'All';

  @override
  String get classroomsEmptyStudents => 'No enrolled students in this class yet.';

  @override
  String get classroomsEmptySearch => 'No students match your search.';

  @override
  String get classroomsEmptyFilter => 'No students match the selected attendance filter.';

  @override
  String get classroomsClearFilter => 'Show all';

  @override
  String get classroomsLoadMore => 'Load more students';

  @override
  String get classroomsStudentDetailTitle => 'Student profile';

  @override
  String get classroomsHealthAlertTitle => 'Allergy & medical alerts';

  @override
  String get classroomsNoHealthAlert => 'No allergy or medical alerts recorded.';

  @override
  String get classroomsAllergiesLabel => 'Allergies';

  @override
  String get classroomsDiseaseLabel => 'Medical condition / notes';

  @override
  String get classroomsBasicInfoTitle => 'Basic information';

  @override
  String get classroomsStudentCode => 'Student code';

  @override
  String get classroomsClassName => 'Class';

  @override
  String get classroomsBirthDate => 'Date of birth';

  @override
  String get classroomsGender => 'Gender';

  @override
  String get classroomsGenderMale => 'Male';

  @override
  String get classroomsGenderFemale => 'Female';

  @override
  String get classroomsBloodType => 'Blood type';

  @override
  String get classroomsAddress => 'Address';

  @override
  String get classroomsEmergencyContact => 'Emergency contact';

  @override
  String get classroomsAuthorizedPickersTitle => 'Authorized pickers';

  @override
  String get classroomsNoPickers => 'No authorized pickers listed yet.';

  @override
  String get classroomsGrowthTitle => 'Recent growth';

  @override
  String get classroomsNoGrowth => 'No growth records yet.';

  @override
  String get classroomsVaccinationsTitle => 'Vaccinations';

  @override
  String get classroomsNoVaccinations => 'No vaccination records yet.';

  @override
  String get classroomsAttendance30dTitle => 'Attendance (last 30 days)';

  @override
  String get classroomsNoAttendance30d => 'No attendance records in the last 30 days.';

  @override
  String get classroomsMessageParent => 'Message parent';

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
  String get commonStaleShort => 'May be outdated';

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
  String get commonUnread => 'Unread';

  @override
  String get commonMessageOptions => 'Message options';

  @override
  String get commonSheetExpand => 'Expand sheet';

  @override
  String get commonSheetCollapse => 'Collapse sheet';

  @override
  String get commonDetails => 'Details';

  @override
  String get commonCollapse => 'Collapse';

  @override
  String get commonDismissAlert => 'Dismiss alert';

  @override
  String get commonNewTag => 'NEW';

  @override
  String get commonBannerResume => 'Resume ticker';

  @override
  String get commonBannerPause => 'Pause ticker';

  @override
  String get commonBannerNext => 'Next announcement';

  @override
  String get commonBannerClose => 'Close banner';

  @override
  String get commonApprove => 'Approve';

  @override
  String get commonReject => 'Reject';

  @override
  String get commonProcessing => 'Processing…';

  @override
  String get commonApproved => 'Approved';

  @override
  String get commonRejected => 'Rejected';

  @override
  String get commonChecklistAllDone => 'All tasks completed today';

  @override
  String commonChecklistProgressSemantic(int done, int total) {
    return 'Completed $done of $total items';
  }

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonOtpHint => 'Enter 6-digit OTP code';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonOther => 'Other';

  @override
  String get commonModuleDisabledSnack => 'This feature is not enabled for your school';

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
  String get errorStorage => 'Unable to access secure device storage. Please retry or sign in again.';

  @override
  String get errorUnknown => 'An unknown error occurred.';

  @override
  String get authLoginTitle => 'Sign in';

  @override
  String get authLoginSubtitle => 'Portal for Parents, Teachers, and School Staff';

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
  String get authLogoutAllConfirmed => 'Signed out and revoked sessions on all devices.';

  @override
  String get authLogoutAllUnconfirmed =>
      'Signed out on this device, but could not confirm remote revocation of other devices due to a network error. Please retry when back online.';

  @override
  String get authLogoutAllFailed =>
      'Signed out on this device, but revoking other devices failed. Sign in again and change your password if you suspect unauthorized access.';

  @override
  String get authLogoutLocalOnly => 'Signed out on this device. Could not notify the server due to a connection error.';

  @override
  String get authLogoutLocalClearFailed =>
      'Ended the active session, but failed to clear secure storage on this device. Verify the device before sharing it.';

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
    return 'The mobile app supports parents, principals, teachers, kitchen, accounting, HR, and guard roles. Admin role \"$role\" should use the school\'s web portal.';
  }

  @override
  String get authLogout => 'Sign out';

  @override
  String get authLogoutConfirm => 'Sign out from this device?';

  @override
  String get authLogoutAllDevices => 'Sign out all devices';

  @override
  String get authLogoutAllConfirm => 'All active sessions on other devices will be revoked immediately. Continue?';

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
  String get navMenu => 'Menu';

  @override
  String get navToday => 'Today';

  @override
  String get navClass => 'Class';

  @override
  String get navCare => 'Care';

  @override
  String get navPersonal => 'Me';

  @override
  String get navOverview => 'Overview';

  @override
  String get navApprovals => 'Approvals';

  @override
  String get navOperations => 'Operations';

  @override
  String get navReports => 'Reports';

  @override
  String get navTuition => 'Tuition';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navCashbook => 'Cashbook';

  @override
  String get navMenus => 'Menus';

  @override
  String get navKitchenInventory => 'Kitchen';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navHr => 'HR';

  @override
  String get navStaffing => 'Staffing';

  @override
  String get navTimekeeping => 'Attendance';

  @override
  String get navPayroll => 'Payroll';

  @override
  String get navGateDuty => 'Gate';

  @override
  String get navGatePickup => 'Pickup';

  @override
  String get navVisitors => 'Visitors';

  @override
  String get navSecurity => 'Safety';

  @override
  String get navWorkspace => 'Workspace';

  @override
  String navTabBadgeSemantic(String label, String count) {
    return '$label, $count unread';
  }

  @override
  String get authBrandShort => 'Hoa Nang';

  @override
  String get authBrandPillPreschool => 'Preschool';

  @override
  String get authSplashWelcomePrefix => 'Welcome to';

  @override
  String get authSplashTagline => 'Where little learners start\na joyful journey.';

  @override
  String get authOnboardingSlide1Line1 => 'Explore';

  @override
  String get authOnboardingSlide1Line2 => 'your school';

  @override
  String get authOnboardingSlide2Line1 => 'Learn';

  @override
  String get authOnboardingSlide2Line2 => '& play';

  @override
  String get authOnboardingSlide3Line1 => 'Stay';

  @override
  String get authOnboardingSlide3Line2 => 'connected';

  @override
  String get authOnboardingSkip => 'Skip';

  @override
  String get authOnboardingContinue => 'Continue';

  @override
  String get authOnboardingStart => 'Get started';

  @override
  String get authUsernameRequired => 'Please enter your username';

  @override
  String get authPasswordRequired => 'Please enter your password';

  @override
  String get authSupportShort => 'Support';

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
  String get authSwitchAccount => 'Sign in with another account';

  @override
  String get privacyShieldHint => 'Content hidden to protect student privacy';

  @override
  String get privacyShowSensitive => 'Show sensitive details';

  @override
  String get privacyHideSensitive => 'Hide sensitive details';

  @override
  String get commonNotFoundRoute => 'Requested screen not found';

  @override
  String get commonBackHome => 'Back to home';

  @override
  String get dailyCareParentTitle => 'Care book';

  @override
  String get dailyCareTeacherTitle => 'Class care report';

  @override
  String get dailyCareFilterAll => 'All';

  @override
  String get dailyCareActivities => 'Activities';

  @override
  String get dailyCareMeals => 'Meals';

  @override
  String get dailyCareSleep => 'Sleep';

  @override
  String get dailyCareHealth => 'Health';

  @override
  String get dailyCareClassReport => 'Class report';

  @override
  String get dailyCarePersonalReport => 'Personal daily log';

  @override
  String get dailyCarePrivateNote => 'Private note for your child';

  @override
  String dailyCareRecordedBy(String name) {
    return 'Recorded by: $name';
  }

  @override
  String dailyCareSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get dailyCareNotRecorded => 'Not recorded';

  @override
  String get dailyCareEmptyTitle => 'No care reports yet';

  @override
  String get dailyCareEmptyMessage => 'When the teacher sends the daily report, it will appear here.';

  @override
  String get dailyCareEmptyFiltered => 'No care report on the selected day.';

  @override
  String get dailyCareClassSourceError => 'Could not load the class report';

  @override
  String get dailyCarePersonalSourceError => 'Could not load your child\'s personal log';

  @override
  String get dailyCareNoClass => 'Your child is not assigned to a class yet, so there is no class report.';

  @override
  String get dailyCareMediaNotice => 'Activity photos are currently available on the school web portal only.';

  @override
  String get dailyCareFormDate => 'Report date';

  @override
  String get dailyCareFieldHint => 'Enter content (max 1000 characters)';

  @override
  String get dailyCareStudentNotesTitle => 'Private notes per child';

  @override
  String get dailyCareStudentNotesHelp => 'A private note is sent only to that child\'s parents.';

  @override
  String get dailyCareAddNote => 'Add note';

  @override
  String get dailyCareEditNote => 'Edit note';

  @override
  String dailyCareNoteFor(String name) {
    return 'Private note for $name';
  }

  @override
  String get dailyCareRemoveNote => 'Remove note';

  @override
  String get dailyCarePersonalLog => 'Personal log';

  @override
  String dailyCarePersonalTitle(String name) {
    return 'Personal log · $name';
  }

  @override
  String get dailyCarePersonalSaved => 'Personal log saved';

  @override
  String get dailyCarePreview => 'Review before sending';

  @override
  String get dailyCarePreviewTitle => 'Review care report';

  @override
  String get dailyCareSubmit => 'Send report';

  @override
  String get dailyCareConfirmTitle => 'Send care report?';

  @override
  String dailyCareConfirmMessage(String className) {
    return 'The class report will be sent to parents of $className. Private notes go only to that child\'s parents.';
  }

  @override
  String get dailyCareSubmitSuccess => 'Care report sent';

  @override
  String get dailyCareUnsaved => 'Unsent changes';

  @override
  String dailyCareSentInfo(String time, String name) {
    return 'Sent at $time · $name';
  }

  @override
  String get dailyCareNotSentYet => 'No report sent for this day';

  @override
  String get dailyCareDiscardChanges => 'Undo changes';

  @override
  String get dailyCareErrorEmpty => 'Enter a general comment or at least one private note.';

  @override
  String get dailyCareErrorTooLong => 'Each field allows up to 1000 characters.';

  @override
  String get dailyCareErrorFuture => 'Cannot write a report for a future date.';

  @override
  String get dailyCareHistoryTitle => 'Recently sent days';

  @override
  String get dailyCareStudentsError => 'Could not load the class student list';

  @override
  String get dailyCareNoStudents => 'This class has no students.';

  @override
  String dailyCareNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count private notes',
      one: '1 private note',
      zero: 'No private notes',
    );
    return '$_temp0';
  }

  @override
  String get dailyCareNoClassAssigned => 'You are not assigned to any class.';

  @override
  String get dailyCareChangeDateTitle => 'Change date before sending?';

  @override
  String get dailyCareChangeDateMessage =>
      'The current draft is kept for this session but has NOT been sent to parents.';

  @override
  String get dailyCareLeaveTitle => 'Leave without sending?';

  @override
  String get dailyCareLeaveMessage => 'What you entered has not been sent to parents.';

  @override
  String get dailyCareCommonSection => 'General class comments';

  @override
  String get dailyCareChangeClassTitle => 'Switch class before sending?';

  @override
  String get dailyCareChangeClassMessage =>
      'Your draft for the current class is kept for this session but has NOT been sent to parents.';

  @override
  String get dailyCarePickDate => 'Pick date';

  @override
  String get dailyCareYesterday => 'Yesterday';

  @override
  String get dailyCareClearFilter => 'Show all days';

  @override
  String get dailyCareOpenToEdit => 'Open this date to edit';

  @override
  String get dailyCareHistoryEmpty => 'No care reports have been sent for this class yet.';

  @override
  String get dailyCareNoChildSelected => 'No child selected to view the care book.';

  @override
  String get dailyCareDiscardTitle => 'Discard care report draft?';

  @override
  String get dailyCareDiscardBody => 'Your unsaved edits for this date will revert to the last sent version.';

  @override
  String get feedbackTitle => 'Feedback to school';

  @override
  String get feedbackNewTitle => 'Send feedback';

  @override
  String get feedbackNewAction => 'New feedback';

  @override
  String get feedbackEmptyTitle => 'No feedback yet';

  @override
  String get feedbackEmptyMessage => 'Your feedback is sent privately to the school management.';

  @override
  String get feedbackCategory => 'Category';

  @override
  String get feedbackCategoryGeneral => 'General';

  @override
  String get feedbackCategoryHealth => 'Health';

  @override
  String get feedbackCategoryTuition => 'Tuition';

  @override
  String get feedbackCategoryService => 'Service';

  @override
  String get feedbackCategoryComplaint => 'Complaint';

  @override
  String get feedbackSubject => 'Subject';

  @override
  String get feedbackSubjectError => 'Subject must be 3 to 160 characters';

  @override
  String get feedbackMessage => 'Message';

  @override
  String get feedbackMessageError => 'Message must be 10 to 3000 characters';

  @override
  String feedbackForChild(String name) {
    return 'Feedback about $name';
  }

  @override
  String get feedbackSubmit => 'Send feedback';

  @override
  String get feedbackSubmitted => 'Your feedback has been sent.';

  @override
  String get feedbackSchoolResponse => 'School response';

  @override
  String feedbackResponder(String name, String time) {
    return '$name · $time';
  }

  @override
  String feedbackSentAt(String time) {
    return 'Sent at $time';
  }

  @override
  String get feedbackStatusInProgress => 'In progress';

  @override
  String get feedbackStatusClosed => 'Closed';

  @override
  String get healthTitle => 'Child Health';

  @override
  String get healthProfileTitle => 'Student Profile';

  @override
  String get healthHeightLabel => 'Height';

  @override
  String get healthWeightLabel => 'Weight';

  @override
  String healthCmValue(String value) {
    return '$value cm';
  }

  @override
  String healthKgValue(String value) {
    return '$value kg';
  }

  @override
  String get healthGrowthSection => 'Growth chart';

  @override
  String get healthGrowthEmpty => 'No height or weight measurements yet.';

  @override
  String get healthGrowthSeriesHeight => 'Height (cm)';

  @override
  String get healthGrowthSeriesWeight => 'Weight (kg)';

  @override
  String healthGrowthChartSemantics(String metric, int count, String summary) {
    return 'Growth chart for $metric with $count records. $summary';
  }

  @override
  String get healthGrowthSinglePointNote => 'At least 2 measurements are needed to draw a trend line.';

  @override
  String get healthAllergiesSection => 'Allergies';

  @override
  String get healthAllergiesEmpty => 'No allergies recorded.';

  @override
  String get healthConditionsSection => 'Medical conditions & notes';

  @override
  String get healthConditionsEmpty => 'No medical conditions recorded.';

  @override
  String get healthBloodTypeLabel => 'Blood type';

  @override
  String get healthBloodTypeUnknown => 'Not updated';

  @override
  String get healthVaccinationsSection => 'Vaccination history';

  @override
  String get healthVaccinationsEmpty => 'No vaccination records yet.';

  @override
  String get healthEmergencySection => 'Emergency contact';

  @override
  String get healthEmergencyName => 'Contact name';

  @override
  String get healthEmergencyPhone => 'Phone number';

  @override
  String get healthEmergencyEmpty => 'No emergency contact on file.';

  @override
  String get healthRequestUpdateButton => 'Request profile update';

  @override
  String get healthProfileRequestUpdateButton => 'Request profile update';

  @override
  String get healthInfoSection => 'Basic information';

  @override
  String get healthStudentCode => 'Student code';

  @override
  String get healthFullName => 'Full name';

  @override
  String get healthBirthDate => 'Date of birth';

  @override
  String get healthGender => 'Gender';

  @override
  String get healthGenderMale => 'Male';

  @override
  String get healthGenderFemale => 'Female';

  @override
  String get healthClassName => 'Class';

  @override
  String get healthAddress => 'Address';

  @override
  String get healthPickersSection => 'Authorized pickers';

  @override
  String get healthPickersEmpty => 'No authorized pickers listed.';

  @override
  String get healthNoChildSelected => 'No child selected.';

  @override
  String get healthRecordDisclaimer =>
      'Measurements are shown as recorded by the school and do not constitute medical advice.';

  @override
  String healthVaccinationDose(int dose) {
    return 'Dose $dose';
  }

  @override
  String get healthGenderOther => 'Other';

  @override
  String get leaveRequestsTitle => 'Leave requests';

  @override
  String get leaveRequestsTeacherTitle => 'Class leave requests';

  @override
  String get leaveRequestsNewTitle => 'New leave request';

  @override
  String get leaveRequestsNewAction => 'New request';

  @override
  String get leaveRequestsEmptyTitle => 'No leave requests';

  @override
  String get leaveRequestsEmptyParentMessage => 'Submit a leave request whenever your child needs to be absent.';

  @override
  String get leaveRequestsEmptyTeacherMessage => 'No matching leave requests for this class.';

  @override
  String leaveRequestsForChild(String name) {
    return 'Leave request for $name';
  }

  @override
  String get leaveRequestsStartDate => 'Start date';

  @override
  String get leaveRequestsEndDate => 'End date';

  @override
  String leaveRequestsDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get leaveRequestsReason => 'Reason';

  @override
  String get leaveRequestsReasonHint => 'Example: Child has a mild fever and needs rest at home.';

  @override
  String get leaveRequestsReasonError => 'Reason must be 5 to 500 characters';

  @override
  String get leaveRequestsDateOrderError => 'End date must be on or after start date';

  @override
  String get leaveRequestsNoSchoolDayError => 'Selected range must include at least one school day (Mon–Fri)';

  @override
  String get leaveRequestsSubmit => 'Submit leave request';

  @override
  String get leaveRequestsSubmitted => 'Leave request has been submitted.';

  @override
  String leaveRequestsRequester(String name) {
    return 'Submitted by: $name';
  }

  @override
  String get leaveRequestsReviewSection => 'Review note';

  @override
  String leaveRequestsReviewer(String name) {
    return 'Reviewed by: $name';
  }

  @override
  String get leaveRequestsFilterAll => 'All';

  @override
  String get leaveRequestsTeacherReadOnlyHint =>
      'View-only for teachers; leave approvals are handled by school management.';

  @override
  String get leaveRequestsMaxDaysError => 'Leave request cannot exceed 60 school days.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsMarkAllRead => 'Read all';

  @override
  String get notificationsAllMarkedRead => 'All notifications marked as read.';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyUnreadTitle => 'No unread notifications';

  @override
  String get notificationsEmptyMessage => 'New updates from the school and classroom will appear here.';

  @override
  String get notificationsDetailTitle => 'Notification details';

  @override
  String get nutritionTitle => 'Weekly Menu';

  @override
  String nutritionWeekLabel(int week) {
    return 'Week $week';
  }

  @override
  String nutritionDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get nutritionEmptyTitle => 'No menu available';

  @override
  String get nutritionEmptyMessage => 'The school has not published a menu for this class yet.';

  @override
  String get nutritionEmptyDays => 'No daily dish details have been added for this week.';

  @override
  String nutritionCalories(int calories) {
    return '$calories kcal';
  }

  @override
  String get nutritionMealBreakfast => 'Breakfast';

  @override
  String get nutritionMealMorningSnack => 'Morning snack';

  @override
  String get nutritionMealLunch => 'Lunch';

  @override
  String get nutritionMealAfternoonSnack => 'Afternoon snack';

  @override
  String get nutritionLunchMain => 'Main dish';

  @override
  String get nutritionLunchStirFry => 'Side / stir-fry';

  @override
  String get nutritionLunchSoup => 'Soup';

  @override
  String get nutritionLunchDessert => 'Dessert';

  @override
  String get nutritionDayMonday => 'Monday';

  @override
  String get nutritionDayTuesday => 'Tuesday';

  @override
  String get nutritionDayWednesday => 'Wednesday';

  @override
  String get nutritionDayThursday => 'Thursday';

  @override
  String get nutritionDayFriday => 'Friday';

  @override
  String get nutritionDaySaturday => 'Saturday';

  @override
  String get nutritionDietStandard => 'Standard';

  @override
  String get nutritionDietAllergyAdjusted => 'Allergy adjusted';

  @override
  String get nutritionDietMedical => 'Medical diet';

  @override
  String get nutritionDietCustom => 'Custom';

  @override
  String get nutritionDietaryAlertsTitle => 'Classroom dietary alerts';

  @override
  String nutritionDietaryAlertsCount(int count) {
    return '$count students flagged';
  }

  @override
  String get nutritionDietaryAlertsNone => 'No students with declared allergies or special medical diets.';

  @override
  String get nutritionBlockedAllergens => 'Blocked allergens';

  @override
  String get nutritionMedicalReviewBadge => 'Medical note';

  @override
  String get nutritionSeverityMild => 'Mild';

  @override
  String get nutritionSeverityModerate => 'Moderate';

  @override
  String get nutritionSeveritySevere => 'Severe';

  @override
  String get nutritionStatusPublished => 'Published';

  @override
  String get nutritionStatusDraft => 'Draft';

  @override
  String get nutritionStatusPendingApproval => 'Pending approval';

  @override
  String get nutritionStatusArchived => 'Archived';

  @override
  String get nutritionServingTitle => 'Class meal delivery';

  @override
  String nutritionServingPlanned(int count) {
    return 'Planned: $count servings';
  }

  @override
  String nutritionServingCooked(int count) {
    return 'Cooked: $count servings';
  }

  @override
  String nutritionServingDelivered(int count) {
    return 'Delivered: $count servings';
  }

  @override
  String nutritionServingReceived(int count) {
    return 'Received: $count servings';
  }

  @override
  String get nutritionServingWaitingKitchen => 'Kitchen has not delivered meals to this class today.';

  @override
  String get nutritionServingReadyConfirm => 'Meals delivered — waiting for teacher confirmation.';

  @override
  String get nutritionServingConfirmedBadge => 'Meals confirmed';

  @override
  String get nutritionServingConfirmAction => 'Confirm meal receipt';

  @override
  String get nutritionServingCountLabel => 'Actual servings received';

  @override
  String nutritionServingCountInvalid(int max) {
    return 'Enter an integer from 0 to $max delivered servings';
  }

  @override
  String get nutritionServingNoteLabel => 'Note (required if count differs)';

  @override
  String get nutritionServingNoteRequired => 'Please enter a reason when received count differs from delivered count';

  @override
  String get nutritionServingConfirmSuccess => 'Class meal receipt confirmed.';

  @override
  String get nutritionServingTodayOnly => 'Meal receipt confirmation is only available for today.';

  @override
  String get parentHomeNotificationsTooltip => 'Notifications';

  @override
  String parentHomeUnreadCount(int count) {
    return '$count unread notifications';
  }

  @override
  String get parentHomeAttendanceTitle => 'Today\'s attendance';

  @override
  String parentHomeCheckIn(String time) {
    return 'Check-in: $time';
  }

  @override
  String parentHomeCheckOut(String time) {
    return 'Check-out: $time';
  }

  @override
  String get parentHomeAttendanceEmpty => 'No attendance recorded for today.';

  @override
  String get parentHomeCareTitle => 'Today\'s care report';

  @override
  String get parentHomeCareEmpty => 'No care report published for today yet.';

  @override
  String get parentHomeCareActivities => 'Activities';

  @override
  String get parentHomeCareMeals => 'Meals';

  @override
  String get parentHomeCareSleep => 'Sleep';

  @override
  String get parentHomeCareHealth => 'Health';

  @override
  String get parentHomeCarePrivateNote => 'Private note';

  @override
  String get parentHomeMenuTitle => 'Today\'s menu';

  @override
  String get parentHomeMenuEmpty => 'No menu available for today.';

  @override
  String get parentHomeMenuBreakfast => 'Breakfast';

  @override
  String get parentHomeMenuLunch => 'Lunch';

  @override
  String get parentHomeMenuSnack => 'Snack';

  @override
  String parentHomeMenuCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get parentHomeTuitionTitle => 'Tuition due';

  @override
  String get parentHomeTuitionAllPaid => 'All tuition paid';

  @override
  String get parentHomeTuitionEmpty => 'No tuition invoices yet.';

  @override
  String parentHomeTuitionUnpaidCount(int count) {
    return '$count unpaid invoices';
  }

  @override
  String parentHomeTuitionNearestDue(String date) {
    return 'Nearest due: $date';
  }

  @override
  String get parentHomeAnnouncementsTitle => 'Class announcements';

  @override
  String get parentHomeAnnouncementsEmpty => 'No recent class announcements.';

  @override
  String get parentHomeQuickAccessTitle => 'Quick access';

  @override
  String get parentHomeQuickLeave => 'Leave request';

  @override
  String get parentHomeQuickAttendance => 'Attendance';

  @override
  String get parentHomeQuickCare => 'Care book';

  @override
  String get parentHomeQuickPickups => 'Pickups';

  @override
  String get parentHomeQuickMenu => 'Menu';

  @override
  String get parentHomeQuickTuition => 'Tuition';

  @override
  String get parentHomeQuickHealth => 'Health';

  @override
  String get parentHomeQuickFeedback => 'Feedback';

  @override
  String get parentHomeChatTooltip => 'Messages';

  @override
  String get parentHomeTodayTitle => 'Child\'s day today';

  @override
  String get parentHomeSeeDetail => 'See details';

  @override
  String get parentHomeArrivedLabel => 'Check-in';

  @override
  String get parentHomeMealsShort => 'Meals';

  @override
  String get parentHomeSleepShort => 'Sleep';

  @override
  String get parentHomeActivityShort => 'Activities';

  @override
  String get parentHomeNotYetShort => 'Pending';

  @override
  String get parentHomeExploreBannerLine1 => 'Explore every day';

  @override
  String get parentHomeExploreBannerLine2 => 'together at Hoa Nắng';

  @override
  String get parentHomeUnverifiedBadge => 'Unverified';

  @override
  String get parentHomeUnverifiedAttendanceTitle => 'Attendance status unverified';

  @override
  String get parentHomeUnverifiedAttendanceBody => 'Could not load today\'s attendance — please retry';

  @override
  String get parentHomeUnverifiedCareBody => 'Could not load today\'s care log — please retry';

  @override
  String get parentHomeLoadErrorBadge => 'Load error';

  @override
  String get parentHomeQuickProfile => 'Child profile';

  @override
  String get parentHomeQuickHealthGrowth => 'Health & Growth';

  @override
  String get parentHomeQuickSchoolFeedback => 'School feedback';

  @override
  String get personalProfileTitle => 'Personal profile';

  @override
  String get personalProfileEditAction => 'Edit profile';

  @override
  String get personalProfileEditTitle => 'Update personal profile';

  @override
  String get personalProfileSaveSuccess => 'Personal profile updated.';

  @override
  String get personalProfileSectionBasic => 'Personal information';

  @override
  String get personalProfileSectionFamily => 'Family & emergency contact';

  @override
  String get personalProfileSectionWork => 'Employment & contract';

  @override
  String get personalProfileSectionLegal => 'Legal ID & insurance';

  @override
  String get personalProfileSectionBank => 'Bank account & salary';

  @override
  String get personalProfileSectionClasses => 'Assigned classrooms';

  @override
  String get personalProfileSectionChildren => 'Linked children';

  @override
  String get personalProfileFullName => 'Full name';

  @override
  String get personalProfileGender => 'Gender';

  @override
  String get personalProfileGenderMale => 'Male';

  @override
  String get personalProfileGenderFemale => 'Female';

  @override
  String get personalProfileGenderOther => 'Other';

  @override
  String get personalProfileBirthDate => 'Date of birth';

  @override
  String get personalProfileAddress => 'Address';

  @override
  String get personalProfileHometown => 'Hometown';

  @override
  String get personalProfileEthnicity => 'Ethnicity';

  @override
  String get personalProfileIdCard => 'ID card number';

  @override
  String get personalProfileIdCardDate => 'Issue date';

  @override
  String get personalProfileIdCardPlace => 'Issue place';

  @override
  String get personalProfileTaxCode => 'Tax code';

  @override
  String get personalProfileSocialInsurance => 'Social insurance number';

  @override
  String get personalProfileLegalReadOnlyNote =>
      'Legal IDs and qualifications are managed by HR and cannot be edited here.';

  @override
  String get personalProfileMaritalStatus => 'Marital status';

  @override
  String get personalProfileSpouseName => 'Spouse name';

  @override
  String get personalProfileSpousePhone => 'Spouse phone';

  @override
  String get personalProfileChildrenCount => 'Number of children';

  @override
  String get personalProfileEmergencyName => 'Emergency contact';

  @override
  String get personalProfileEmergencyRelation => 'Relationship';

  @override
  String get personalProfileEmergencyPhone => 'Emergency phone';

  @override
  String get personalProfileFamilyNote => 'Family note';

  @override
  String get personalProfileEmployeeCode => 'Employee code';

  @override
  String get personalProfilePosition => 'Position';

  @override
  String get personalProfileDepartment => 'Department';

  @override
  String get personalProfileCampus => 'Campus';

  @override
  String get personalProfileContract => 'Contract';

  @override
  String get personalProfileQualification => 'Qualification';

  @override
  String get personalProfileBankName => 'Bank';

  @override
  String get personalProfileBankAccount => 'Account number';

  @override
  String get personalProfileBankHolder => 'Account holder';

  @override
  String get personalProfileBaseSalary => 'Base salary';

  @override
  String get personalProfileErrorFullName => 'Full name must be between 2 and 120 characters.';

  @override
  String get personalProfileErrorPhone => 'Phone number format is invalid (8–20 characters).';

  @override
  String get personalProfileErrorEmail => 'Email address format is invalid.';

  @override
  String get personalProfileErrorBirthDate => 'Date of birth is invalid or in the future.';

  @override
  String get pickupsParentTitle => 'Pickup';

  @override
  String get pickupsTeacherTitle => 'Child handover';

  @override
  String get pickupsCreateTitle => 'Register pickup';

  @override
  String get pickupsAuthorizedTitle => 'Authorized pickers';

  @override
  String get pickupsAuthorizedEmpty => 'No authorized pickers are listed in your child\'s profile yet.';

  @override
  String get pickupsAuthorizedGuide =>
      'To add or update authorized pickers, submit a profile change request to the school.';

  @override
  String get pickupsRequestChangePickers => 'Request picker list change';

  @override
  String get pickupsPickersLoadError => 'Could not load authorized pickers';

  @override
  String get pickupsRecordsLoadError => 'Could not load pickup schedules';

  @override
  String get pickupsSectionUpcoming => 'Today / Upcoming';

  @override
  String get pickupsSectionHistory => 'History';

  @override
  String get pickupsUpcomingEmpty => 'No active pickup schedule on the selected date.';

  @override
  String get pickupsHistoryEmpty => 'No handover history or cancelled schedules on the selected date.';

  @override
  String get pickupsRegisterAction => 'Register picker';

  @override
  String get pickupsTomorrow => 'Tomorrow';

  @override
  String get pickupsPickDate => 'Pick date';

  @override
  String get pickupsDateLabel => 'Pickup date';

  @override
  String get pickupsExpectedTimeLabel => 'Expected time (optional)';

  @override
  String get pickupsExpectedTimeHint => 'Select expected time';

  @override
  String get pickupsClearTime => 'Clear time';

  @override
  String get pickupsPickerLabel => 'Picker';

  @override
  String get pickupsSelectPickerPrompt => 'Choose an authorized picker';

  @override
  String get pickupsNoteLabel => 'Note for teacher';

  @override
  String get pickupsNoteHint => 'E.g. Pick up at main gate (max 500 characters)';

  @override
  String get pickupsSubmitCreate => 'Submit pickup registration';

  @override
  String get pickupsCreateSuccess => 'Pickup registration submitted.';

  @override
  String get pickupsCancelAction => 'Cancel schedule';

  @override
  String get pickupsCancelTitle => 'Cancel pickup schedule?';

  @override
  String get pickupsCancelMessage => 'The school will be notified about this cancellation.';

  @override
  String get pickupsCancelReasonLabel => 'Cancellation reason';

  @override
  String get pickupsCancelSuccess => 'Pickup schedule cancelled.';

  @override
  String get pickupsConfirmedBy => 'Confirmed by';

  @override
  String get pickupsConfirmedAt => 'Handover time';

  @override
  String get pickupsCancellationReason => 'Cancellation reason';

  @override
  String get pickupsSummaryTotal => 'Total';

  @override
  String get pickupsSummaryPresent => 'Present';

  @override
  String get pickupsSummaryDeparted => 'Departed';

  @override
  String get pickupsSummaryWaiting => 'Waiting';

  @override
  String get pickupsFilterWaiting => 'Waiting';

  @override
  String get pickupsFilterUnmarked => 'Unmarked';

  @override
  String get pickupsFilterDeparted => 'Departed';

  @override
  String get pickupsFilterAbsent => 'Absent';

  @override
  String pickupsUnmarkedNotice(int count) {
    return '$count students have not been marked present or absent today — check the \"Unmarked\" tab before handover.';
  }

  @override
  String get pickupsSearchHint => 'Search student name or code';

  @override
  String pickupsScheduledBadge(String name) {
    return 'Scheduled: $name';
  }

  @override
  String pickupsDepartedBy(String name) {
    return 'Picked up by: $name';
  }

  @override
  String get pickupsHandoverAction => 'Handover';

  @override
  String get pickupsHandoverSheetTitle => 'Verify child handover';

  @override
  String get pickupsScheduledOptionLabel => 'Parent-scheduled pickup';

  @override
  String get pickupsOtherPickersLabel => 'Pickers on student profile';

  @override
  String get pickupsNoPickerOptions => 'No picker options available on this student\'s profile.';

  @override
  String get pickupsVerifyIdentityLabel => 'I have verified the picker\'s identity';

  @override
  String get pickupsVerifyIdentityHelp => 'Required before confirming child handover.';

  @override
  String get pickupsPhotoComparedLabel => 'Compared picker photo';

  @override
  String get pickupsVehicleComparedLabel => 'Compared vehicle / plate';

  @override
  String pickupsVehicleInfo(String info) {
    return 'Vehicle: $info';
  }

  @override
  String get pickupsRequiredByProfile => 'Required by picker profile';

  @override
  String get pickupsConfirmHandoverButton => 'Confirm handover';

  @override
  String get pickupsHandoverSuccess => 'Child handover confirmed.';

  @override
  String get pickupsAbsentWarningBanner =>
      'This student is marked absent today. Please verify carefully before handing over.';

  @override
  String get pickupsAbsentConfirmTitle => 'Student marked absent today';

  @override
  String pickupsAbsentConfirmMessage(String name) {
    return '$name is marked absent today. Are you sure the child attended class and you want to force handover?';
  }

  @override
  String get pickupsAbsentConfirmAction => 'Confirm exception handover';

  @override
  String get pickupsUndoAction => 'Undo';

  @override
  String get pickupsUndoTitle => 'Undo child handover?';

  @override
  String get pickupsUndoMessage =>
      'A reason is required (e.g. wrong student or wrong picker). Parents will receive a correction notice.';

  @override
  String get pickupsUndoReasonLabel => 'Reason for undo (required)';

  @override
  String get pickupsUndoSuccess => 'Child handover undone.';

  @override
  String get pickupsUnknownOutcomeMessage =>
      'Handover result is unknown due to a connection error. Please reload to verify before trying again.';

  @override
  String get pickupsReloadCheck => 'Reload to check';

  @override
  String get pickupsRosterEmpty => 'No students in this category.';

  @override
  String get pickupsNoChildSelected => 'No child selected to view pickup schedules.';

  @override
  String get pickupsNoClassAssigned => 'You are not assigned to any class.';

  @override
  String get pickupsErrorPickerRequired => 'Please select an authorized picker.';

  @override
  String get pickupsErrorPastDate => 'Pickup date must be today or later.';

  @override
  String get pickupsErrorInvalidTime => 'Expected time must be in HH:mm format.';

  @override
  String get pickupsErrorNoteTooLong => 'Note allows up to 500 characters.';

  @override
  String get pickupsErrorIdentityRequired => 'Please confirm you have verified the picker\'s identity.';

  @override
  String get pickupsErrorUndoReasonRequired => 'Please enter a reason to undo handover.';

  @override
  String get pickupsPickerPhotoLabel => 'Registered picker photo';

  @override
  String get pickupsPickerNoPhoto => 'No registered photo — verify ID card.';

  @override
  String get pickupsPickerPhotoFailed => 'Could not load photo — please verify ID card.';

  @override
  String get pickupsConflictReloaded => 'Handover status changed on another device. Roster refreshed.';

  @override
  String get pickupsUpcomingSection => 'Upcoming pickups (today & tomorrow)';

  @override
  String get pickupsOtpTitle => 'Substitute pickup OTP';

  @override
  String get pickupsOtpSubtitle => 'Send a 6-digit OTP to parents to authorize a substitute picker.';

  @override
  String get pickupsOtpPickerName => 'Substitute picker name';

  @override
  String get pickupsOtpPickerPhone => 'Substitute picker phone';

  @override
  String get pickupsOtpRelationship => 'Relationship to child';

  @override
  String get pickupsOtpIdLast4 => 'Last 4 ID digits (optional)';

  @override
  String get pickupsOtpSendAction => 'Send OTP to parent';

  @override
  String pickupsOtpSentHint(String last4, String expiry) {
    return 'OTP sent to parent (phone ending $last4, expires at $expiry). Enter the 6-digit code.';
  }

  @override
  String get pickupsOtpCodeLabel => '6-digit OTP code';

  @override
  String get pickupsOtpVerifyAction => 'Verify OTP';

  @override
  String get pickupsOtpVerifiedSuccess => 'Pickup OTP verified. Select the student to complete handover.';

  @override
  String get pickupsOtpErrorName => 'Please enter a valid substitute picker name.';

  @override
  String get pickupsOtpErrorPhone => 'Substitute picker phone format is invalid (8–20 characters).';

  @override
  String get pickupsOtpErrorIdLast4 => 'Last 4 ID digits must be exactly 4 digits.';

  @override
  String get pickupsOtpErrorCode => 'OTP code must be exactly 6 digits.';

  @override
  String get pickupsOtpChangeStudent => 'Change student';

  @override
  String get pickupsOtpSearchEmpty => 'No matching students found.';

  @override
  String get pickupsOtpLoadMore => 'Load more students';

  @override
  String pickupsOtpCountdown(String remaining) {
    return 'Expires in: $remaining';
  }

  @override
  String get pickupsOtpExpired => 'OTP code has expired. Please go back and request a new code.';

  @override
  String get pickupsOtpHandoverSeparationNotice =>
      'Note: Verifying OTP only creates a scheduled pickup. You must still confirm physical child handover on the class roster.';

  @override
  String get pickupsOtpUnknownOutcome =>
      'OTP request or verification result is unknown due to a connection error. Confirm with the parent or reload the roster before retrying.';

  @override
  String get profileReqTitle => 'Profile Update Requests';

  @override
  String get profileReqCreateTitle => 'New Update Request';

  @override
  String get profileReqNewButton => 'New request';

  @override
  String get profileReqEmptyTitle => 'No update requests yet';

  @override
  String get profileReqEmptyMessage =>
      'Submit a request whenever you need to update address, allergies, emergency contact, or authorized pickers.';

  @override
  String get profileReqChangesHeader => 'Requested changes';

  @override
  String get profileReqReviewNote => 'School review note';

  @override
  String get profileReqPrefillWarning =>
      'Could not load current profile. You can still enter the fields you want to update.';

  @override
  String get profileReqFormIntro => 'Only fields you modify will be submitted for school approval.';

  @override
  String get profileReqAddress => 'Address';

  @override
  String get profileReqBloodType => 'Blood type';

  @override
  String get profileReqBloodTypeUnset => 'Not specified';

  @override
  String get profileReqAllergies => 'Allergies';

  @override
  String get profileReqAllergiesHint => 'Separate items with commas (e.g. Shrimp, Cow milk)';

  @override
  String get profileReqDisease => 'Medical condition / note';

  @override
  String get profileReqDiseaseHint => 'Brief note if there is a condition the school should know';

  @override
  String get profileReqEmergencySection => 'Emergency contact';

  @override
  String get profileReqEmergencyName => 'Contact name';

  @override
  String get profileReqEmergencyPhone => 'Emergency phone';

  @override
  String get profileReqPickersSection => 'Authorized pickers';

  @override
  String get profileReqAddPicker => 'Add picker';

  @override
  String get profileReqRemovePicker => 'Remove picker';

  @override
  String get profileReqPickerName => 'Picker full name';

  @override
  String get profileReqPickerPhone => 'Phone number';

  @override
  String get profileReqPickerRelation => 'Relationship (Mother, Father…)';

  @override
  String get profileReqSubmit => 'Submit for approval';

  @override
  String get profileReqSubmitSuccess => 'Profile update request submitted. The school will review before applying.';

  @override
  String get profileReqNoChangesError => 'No changes detected compared to the current profile.';

  @override
  String get profileReqInvalidPickerError => 'Each authorized picker requires a full name (maximum 10 pickers).';

  @override
  String get profileReqFieldFullName => 'Full name';

  @override
  String get profileReqFieldBirthDate => 'Date of birth';

  @override
  String get profileReqFieldGender => 'Gender';

  @override
  String get profileReqFieldAddress => 'Address';

  @override
  String get profileReqFieldNationality => 'Nationality';

  @override
  String get profileReqFieldEthnicity => 'Ethnicity';

  @override
  String get profileReqFieldBirthPlace => 'Place of birth';

  @override
  String get profileReqFieldHealthInsuranceCode => 'Health insurance code';

  @override
  String get profileReqFieldBloodType => 'Blood type';

  @override
  String get profileReqFieldAllergies => 'Allergies';

  @override
  String get profileReqFieldDisease => 'Medical condition';

  @override
  String get profileReqFieldEmergencyContact => 'Emergency contact';

  @override
  String get profileReqFieldAuthorizedPickers => 'Authorized pickers';

  @override
  String get profileReqPickerVehicleType => 'Vehicle type';

  @override
  String get profileReqPickerVehiclePlate => 'License plate';

  @override
  String get settingsRoleParent => 'Parent';

  @override
  String get settingsRoleTeacher => 'Teacher';

  @override
  String get settingsUsernameLabel => 'Username';

  @override
  String get settingsPhoneLabel => 'Phone';

  @override
  String get settingsEmailLabel => 'Email';

  @override
  String get settingsSchoolLabel => 'School';

  @override
  String get settingsSectionParent => 'Parent services';

  @override
  String get settingsSectionTeacher => 'Teacher workspace';

  @override
  String get settingsSectionPreferences => 'App preferences';

  @override
  String get settingsSectionSecuritySupport => 'Security & support';

  @override
  String get settingsPersonalProfile => 'Personal profile';

  @override
  String get settingsChildProfile => 'Child profile';

  @override
  String get settingsChildHealth => 'Health records';

  @override
  String get settingsProfileRequests => 'Profile update requests';

  @override
  String get settingsFeedback => 'School feedback';

  @override
  String get settingsTuition => 'Tuition';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsClassAnnouncements => 'Class announcements';

  @override
  String get settingsTimekeeping => 'Timekeeping';

  @override
  String get settingsSchedule => 'Work schedule';

  @override
  String get settingsTimesheets => 'Timesheets to confirm';

  @override
  String get settingsPayroll => 'Payroll';

  @override
  String get settingsStaffLeave => 'Personal leave requests';

  @override
  String get settingsInternalNotices => 'Internal notices';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'System default';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsHapticsSubtitle => 'Subtle vibration on key actions';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsSupport => 'Help & school contact';

  @override
  String get settingsSupportMessage =>
      'Please contact the school office directly for help with your account, student records, or tuition inquiries.';

  @override
  String settingsSupportSchool(String name, String code) {
    return 'School: $name ($code)';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsPrivacyIntro =>
      'This app only displays information within your assigned account and school scope managed by the school system.';

  @override
  String get settingsPrivacyStorageTitle => 'What is stored on this device';

  @override
  String get settingsPrivacyStorageBody =>
      'Only your sign-in token (in OS secure storage) and non-sensitive display settings (theme, language, haptics) are saved locally.';

  @override
  String get settingsPrivacyNoCacheTitle => 'Sensitive records are not cached to disk';

  @override
  String get settingsPrivacyNoCacheBody =>
      'Student profiles, health records, messages, and tuition information are not stored persistently on your device and are cleared from memory when you sign out.';

  @override
  String get settingsPrivacyAccessTitle => 'Server-enforced access control';

  @override
  String get settingsPrivacyAccessBody =>
      'Every request is verified by the school server against your role and assigned students or classrooms. The app does not include ad tracking or online payment processing.';

  @override
  String get settingsPrivacyContactTitle => 'Account and data requests';

  @override
  String get settingsPrivacyContactBody =>
      'To update access permissions, reset your password, or request account deletion, please contact the school office directly.';

  @override
  String get settingsPrivacyDeletionTitle => 'Data rights & account deletion';

  @override
  String get settingsPrivacyDeletionBody =>
      'Adult accounts (parents, teachers, staff) are provisioned by the school and may be deactivated or deleted by contacting the school office or using the official deletion link. School-managed student, attendance, and health records are retained per educational and legal obligations and are not automatically erased when a parent account is removed.';

  @override
  String get settingsOfficialLinksTitle => 'Official school links';

  @override
  String get settingsOfficialLinksNotConfigured =>
      'Official public web links (Privacy Policy, Terms, Support, Account Deletion) are not yet configured in this build. Please contact the school office for full documents.';

  @override
  String get settingsLinkPrivacyPolicy => 'Privacy Policy (Web)';

  @override
  String get settingsLinkTerms => 'Terms of Use (Web)';

  @override
  String get settingsLinkSupport => 'Support Center (Web)';

  @override
  String get settingsLinkAccountDeletion => 'Account deletion request (Web)';

  @override
  String get settingsTerms => 'Terms of use';

  @override
  String get settingsTermsIntro => 'Guidelines for using the Hoa Nang School portal for parents and school staff.';

  @override
  String get settingsTermsAccountsTitle => 'School-provisioned accounts';

  @override
  String get settingsTermsAccountsBody =>
      'Each account is issued by the school with a specific role and assigned student or classroom scope. Keep your password confidential and do not share account access.';

  @override
  String get settingsTermsMessagingTitle => 'Closed-ecosystem messaging conduct';

  @override
  String get settingsTermsMessagingBody =>
      'Messaging connects verified parents and homeroom teachers for assigned students only. Keep conversations respectful; if inappropriate content occurs, you can archive the thread and escalate directly to the school office or Principal.';

  @override
  String get settingsTermsHealthDisclaimerTitle => 'Non-medical disclaimer for health records';

  @override
  String get settingsTermsHealthDisclaimerBody =>
      'Health notes, allergy flags, growth logs, and daily care records are informational school records only and do NOT constitute medical diagnosis or clinical advice. Consult a qualified healthcare professional for medical decisions.';

  @override
  String get settingsTermsSupportTitle => 'Support & school contact';

  @override
  String get settingsTermsSupportBody =>
      'All technical support, record corrections, content escalations, and data requests are handled directly by the school administration office.';

  @override
  String get settingsMenuYourShortcuts => 'Your shortcuts';

  @override
  String get settingsMenuAllShortcuts => 'All shortcuts';

  @override
  String settingsMenuSearchResults(int count) {
    return 'Search results ($count)';
  }

  @override
  String settingsMenuSearchEmpty(String query) {
    return 'No items found for \"$query\".';
  }

  @override
  String settingsMenuSeeMore(int count) {
    return 'See more ($count)';
  }

  @override
  String get settingsMenuQuickSettings => 'Quick settings';

  @override
  String get settingsMenuSearchOpen => 'Search Menu';

  @override
  String get settingsMenuSearchClose => 'Close search';

  @override
  String get settingsMenuSearchHint => 'Search features, tools...';

  @override
  String get settingsMenuClearQuery => 'Clear search';

  @override
  String get settingsViewPersonalProfile => 'View personal profile';

  @override
  String get menuGroupDaily => 'Daily';

  @override
  String get menuGroupAttendance => 'Attendance';

  @override
  String get menuGroupNutrition => 'Nutrition';

  @override
  String get menuGroupMyClass => 'My class';

  @override
  String get menuGroupClassroom => 'Classroom';

  @override
  String get menuGroupClassAllergies => 'Class allergies';

  @override
  String get menuGroupOperations => 'Operations';

  @override
  String get menuGroupQuickAction => 'Quick review';

  @override
  String get menuGroupSchool => 'School';

  @override
  String get menuGroupAnalytics => 'Analytics';

  @override
  String get menuGroupAccounting => 'Accounting';

  @override
  String get menuGroupTuition => 'Tuition';

  @override
  String get menuGroupExpenses => 'Expenses';

  @override
  String get menuGroupReconciliation => 'Reconciliation';

  @override
  String get menuGroupServings => 'Servings';

  @override
  String get menuGroupFoodSamples => 'Food safety';

  @override
  String get menuGroupTasks => 'Tasks';

  @override
  String get menuGroupRecords => 'Records';

  @override
  String get menuGroupClassShifts => 'Classes & Shifts';

  @override
  String get menuGroupSchoolWide => 'School-wide';

  @override
  String get menuGroupInternal => 'Internal';

  @override
  String get menuGroupOverview => 'Overview';

  @override
  String get menuGroupVerification => 'Verification';

  @override
  String get menuGroupGateLog => 'Gate log';

  @override
  String get menuGroupSecurity => 'Security';

  @override
  String get menuGroupChildRecord => 'Child records';

  @override
  String get menuGroupHealthTracking => 'Health tracking';

  @override
  String get menuGroupAdmin => 'Administration';

  @override
  String get menuGroupSchoolContact => 'School contact';

  @override
  String get menuGroupFinance => 'Finance';

  @override
  String get menuGroupUpdates => 'New updates';

  @override
  String get menuGroupClassNews => 'Class news';

  @override
  String get menuGroupBoarding => 'Boarding';

  @override
  String get menuGroupTimekeeping => 'Timekeeping';

  @override
  String get menuGroupSchedule => 'Schedule';

  @override
  String get menuGroupTimesheets => 'Timesheets';

  @override
  String get menuGroupMyPayroll => 'My payroll';

  @override
  String get menuGroupPersonalLeave => 'Personal leave';

  @override
  String get menuGroupSchoolNews => 'School news';

  @override
  String get menuGroupInternalWork => 'Internal tasks';

  @override
  String get menuGroupClassComms => 'Class comms';

  @override
  String get menuGroupInbox => 'Inbox';

  @override
  String get menuGroupStudentsClass => 'Students & Class';

  @override
  String get menuShortcutStudents => 'Students';

  @override
  String get menuShortcutExpensesPayroll => 'Expenses & Payroll';

  @override
  String get menuShortcutKitchenToday => 'Kitchen today';

  @override
  String get menuShortcutKitchenSafety => 'Stock & Safety';

  @override
  String get menuShortcutPayrollNotices => 'Payroll & News';

  @override
  String get menuShortcutVisitorsGoods => 'Visitors & Goods';

  @override
  String get menuShortcutIncidentsShifts => 'Incidents & Shifts';

  @override
  String get menuShortcutMonthlyAttendance => 'Monthly attendance';

  @override
  String get menuShortcutMenuNutrition => 'Menu & Nutrition';

  @override
  String get menuShortcutAssignDeptTasks => 'Assign department tasks';

  @override
  String get menuShortcutPrincipalTasks => 'Principal tasks';

  @override
  String get menuShortcutClassAttendance => 'Class attendance';

  @override
  String get menuShortcutStudentPickups => 'Child pickups';

  @override
  String get menuShortcutClassMenuAllergies => 'Class menu & allergies';

  @override
  String get menuShortcutStudentLeaves => 'Student leave requests';

  @override
  String get payrollTitle => 'My Payslip';

  @override
  String payrollPeriodLabel(int month, int year) {
    return '$month/$year';
  }

  @override
  String get payrollEmptyTitle => 'No payslip available';

  @override
  String get payrollEmptyMessage => 'No confirmed payslip found for this period.';

  @override
  String get payrollNetSalary => 'Net salary';

  @override
  String get payrollBaseSalary => 'Base salary';

  @override
  String get payrollWorkDays => 'Workdays';

  @override
  String payrollWorkDaysValue(String actual, String standard) {
    return '$actual / $standard days';
  }

  @override
  String get payrollOvertimePay => 'Overtime pay';

  @override
  String get payrollAllowancesSection => 'Allowances';

  @override
  String get payrollAllowancePosition => 'Position allowance';

  @override
  String get payrollAllowanceLunch => 'Lunch allowance';

  @override
  String get payrollAllowanceOther => 'Other allowances';

  @override
  String get payrollAllowanceTotal => 'Total allowances';

  @override
  String get payrollDeductionsSection => 'Deductions';

  @override
  String get payrollDeductionInsurance => 'Insurance';

  @override
  String get payrollDeductionAdvance => 'Salary advance';

  @override
  String get payrollDeductionOther => 'Other deductions';

  @override
  String get payrollDeductionTotal => 'Total deductions';

  @override
  String get payrollDetailsSection => 'Payment details';

  @override
  String get payrollPaymentMethod => 'Payment method';

  @override
  String get payrollMethodCash => 'Cash';

  @override
  String get payrollMethodBank => 'Bank transfer';

  @override
  String get payrollPaymentRef => 'Reference';

  @override
  String get payrollPaidAt => 'Paid on';

  @override
  String get payrollStatusPaid => 'Paid';

  @override
  String get payrollStatusConfirmed => 'Confirmed';

  @override
  String get payrollStatusReviewed => 'Reviewed';

  @override
  String get payrollStatusDraft => 'Draft';

  @override
  String get payrollPrivacyNote => 'Payslip details stay in memory only and are never cached to disk.';

  @override
  String get staffLeaveTitle => 'My Leave Requests';

  @override
  String get staffLeaveCreateTitle => 'New Leave Request';

  @override
  String get staffLeaveNewButton => 'Request leave';

  @override
  String get staffLeaveEmptyTitle => 'No leave requests';

  @override
  String get staffLeaveEmptyMessage => 'You have not submitted any leave requests yet.';

  @override
  String get staffLeaveTypeLabel => 'Leave type';

  @override
  String get staffLeaveTypeAnnual => 'Annual leave';

  @override
  String get staffLeaveTypeSick => 'Sick leave';

  @override
  String get staffLeaveTypeMaternity => 'Maternity leave';

  @override
  String get staffLeaveTypePersonal => 'Personal leave';

  @override
  String get staffLeaveTypeUnpaid => 'Unpaid leave';

  @override
  String get staffLeaveTypeCompensatory => 'Compensatory leave';

  @override
  String get staffLeaveStartDate => 'Start date';

  @override
  String get staffLeaveEndDate => 'End date';

  @override
  String staffLeaveDaysCount(String days) {
    return '$days workdays';
  }

  @override
  String get staffLeaveReason => 'Reason';

  @override
  String get staffLeaveReasonHint => 'Enter reason (5–500 characters)';

  @override
  String get staffLeaveReasonLengthError => 'Reason must be between 5 and 500 characters.';

  @override
  String get staffLeaveDateOrderError => 'End date must be on or after start date.';

  @override
  String get staffLeaveNoEmployeeError => 'Linked employee record not found. Please retry or contact HR.';

  @override
  String get staffLeaveSubmit => 'Submit leave request';

  @override
  String get staffLeaveSubmitSuccess => 'Leave request submitted for approval.';

  @override
  String get staffLeaveRejectionReason => 'Rejection reason';

  @override
  String get staffLeaveApprovedBy => 'Reviewed by';

  @override
  String get timekeepingTitle => 'My Timekeeping';

  @override
  String get timekeepingRecordsTab => 'Attendance';

  @override
  String get timekeepingCorrectionsTab => 'Adjustments';

  @override
  String get timekeepingEmptyRecords => 'No recent timekeeping records.';

  @override
  String get timekeepingEmptyCorrections => 'No timekeeping adjustment requests yet.';

  @override
  String get timekeepingCheckIn => 'Check-in';

  @override
  String get timekeepingCheckOut => 'Check-out';

  @override
  String timekeepingWorkdayValue(String days) {
    return '$days day(s)';
  }

  @override
  String get timekeepingFinalized => 'Finalized';

  @override
  String get timekeepingIncomplete => 'Incomplete';

  @override
  String timekeepingLateMinutes(int minutes) {
    return 'Late ${minutes}m';
  }

  @override
  String timekeepingEarlyMinutes(int minutes) {
    return 'Left early ${minutes}m';
  }

  @override
  String timekeepingOvertimeMinutes(int minutes) {
    return 'OT ${minutes}m';
  }

  @override
  String get timekeepingAddCorrection => 'Request adjustment';

  @override
  String get timekeepingCorrectionTitle => 'Timekeeping Adjustment';

  @override
  String get timekeepingCorrectionDate => 'Work date';

  @override
  String get timekeepingCorrectionType => 'Adjustment type';

  @override
  String get timekeepingMissingCheckIn => 'Missing check-in';

  @override
  String get timekeepingMissingCheckOut => 'Missing check-out';

  @override
  String get timekeepingRequestedTime => 'Requested time';

  @override
  String get timekeepingCorrectionReason => 'Reason';

  @override
  String get timekeepingCorrectionReasonHint => 'Explain why check-in/out was missed';

  @override
  String get timekeepingCorrectionSubmitted => 'Adjustment request submitted for approval.';

  @override
  String get timekeepingStatusDraft => 'Draft';

  @override
  String get timekeepingStatusExpired => 'Expired';

  @override
  String get timekeepingStatusRevoked => 'Revoked';

  @override
  String get timekeepingScheduleTitle => 'My Schedule';

  @override
  String get timekeepingScheduleEmpty => 'No assignments scheduled for this date.';

  @override
  String get timekeepingClassroomsSection => 'Assigned classes';

  @override
  String get timekeepingShiftsSection => 'Work shifts';

  @override
  String get timekeepingReplacementsSection => 'Cover / replacements';

  @override
  String get timekeepingDutiesSection => 'Duties';

  @override
  String get timekeepingCoveringBadge => 'Covering';

  @override
  String get timekeepingDayOffBadge => 'Off day';

  @override
  String get timekeepingQuotaSufficient => 'Staffed';

  @override
  String get timekeepingQuotaShortage => 'Shortage';

  @override
  String get timekeepingQuotaSurplus => 'Surplus';

  @override
  String timekeepingReplacingLabel(String name) {
    return 'Covering for $name';
  }

  @override
  String get timekeepingTimesheetsTitle => 'Monthly Timesheets';

  @override
  String get timekeepingTimesheetsEmpty => 'No timesheets published yet.';

  @override
  String timekeepingTimesheetPeriod(String period) {
    return 'Period $period';
  }

  @override
  String timekeepingTimesheetTotalDays(String days) {
    return 'Total: $days workdays';
  }

  @override
  String timekeepingTimesheetRevision(int revision) {
    return 'Revision #$revision';
  }

  @override
  String get timekeepingTimesheetDisputed => 'Disputed';

  @override
  String get timekeepingTimesheetConfirmed => 'Confirmed';

  @override
  String get timekeepingTimesheetConfirmAction => 'Confirm';

  @override
  String get timekeepingTimesheetDisputeAction => 'Report issue';

  @override
  String get timekeepingTimesheetConfirmTitle => 'Confirm timesheet?';

  @override
  String timekeepingTimesheetConfirmMessage(String period) {
    return 'Confirm that your recorded workdays for $period are accurate?';
  }

  @override
  String get timekeepingTimesheetDisputeTitle => 'Report timesheet issue';

  @override
  String get timekeepingTimesheetDisputeLabel => 'Details for HR to review';

  @override
  String get timekeepingTimesheetDisputeConfirmTitle => 'Send feedback to HR?';

  @override
  String timekeepingTimesheetDisputeConfirmMessage(String period) {
    return 'Your feedback for period $period will be sent to HR for review.';
  }

  @override
  String get timekeepingTimesheetResponded => 'Timesheet response submitted.';

  @override
  String timekeepingTimesheetShowDays(int count) {
    return 'View $count days';
  }

  @override
  String get timekeepingTimesheetYourNote => 'Your feedback';

  @override
  String get timekeepingNoticesTitle => 'Internal Notices';

  @override
  String get timekeepingNoticesEmpty => 'No internal notices yet.';

  @override
  String get timekeepingNoticeCategoryShift => 'Shift';

  @override
  String get timekeepingNoticeCategoryMeeting => 'Meeting';

  @override
  String get timekeepingNoticeCategoryGeneral => 'General';

  @override
  String get timekeepingNoticeCategoryDirective => 'Directive';

  @override
  String get timekeepingNoticePriorityUrgent => 'Urgent';

  @override
  String get timekeepingNoticePriorityHigh => 'Important';

  @override
  String get timekeepingNoticeLocation => 'Location';

  @override
  String get timekeepingNoticeEventTime => 'Event time';

  @override
  String get timekeepingLoadMore => 'Load more';

  @override
  String get studentsSwitchChild => 'Choose child';

  @override
  String get studentsNoChildren => 'This account is not linked to any student. Please contact the school.';

  @override
  String get studentsLoadChildrenError => 'Could not load your children';

  @override
  String get teacherHomeTitle => 'Today';

  @override
  String get teacherHomeNotificationsTooltip => 'Notifications';

  @override
  String teacherHomeNotificationsUnread(int count) {
    return 'Notifications ($count unread)';
  }

  @override
  String get teacherHomeQuickActionsTitle => 'Quick actions';

  @override
  String get teacherHomeQuickAttendance => 'Attendance';

  @override
  String get teacherHomeQuickCare => 'Care book';

  @override
  String get teacherHomeQuickPickups => 'Pickups';

  @override
  String get teacherHomeQuickAnnouncement => 'Class notice';

  @override
  String get teacherHomeQuickMenu => 'Menu';

  @override
  String get teacherHomeQuickTimekeeping => 'Timekeeping';

  @override
  String get teacherHomeClassOverviewTitle => 'Class overview';

  @override
  String get teacherHomeOpenAttendance => 'Attendance';

  @override
  String teacherHomeTotalStudents(int count) {
    return 'Total: $count';
  }

  @override
  String teacherHomeNotRecordedCount(int count) {
    return 'Not recorded: $count';
  }

  @override
  String get teacherHomePickupTitle => 'Pickups today';

  @override
  String get teacherHomePickupDeparted => 'Picked up';

  @override
  String get teacherHomePickupWaiting => 'Waiting';

  @override
  String teacherHomePickupPresentSummary(int present, int total) {
    return 'Present today: $present/$total students';
  }

  @override
  String get teacherHomePendingLeavesTitle => 'Pending leave requests';

  @override
  String teacherHomePendingLeavesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending requests (view only)',
      one: '1 pending request (view only)',
    );
    return '$_temp0';
  }

  @override
  String get teacherHomeNoPendingLeaves => 'No pending leave requests for this class.';

  @override
  String get teacherHomeDietaryAlertsTitle => 'Class dietary alerts';

  @override
  String get teacherHomeOpenMenu => 'View menu';

  @override
  String teacherHomeDietaryAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count students with allergy / medical alerts',
      one: '1 student with allergy / medical alert',
    );
    return '$_temp0';
  }

  @override
  String get teacherHomeNoDietaryAlerts => 'No dietary alerts in this class.';

  @override
  String get teacherHomeTasksTitle => 'Action items';

  @override
  String get teacherHomeNoTasks => 'No operational action items right now.';

  @override
  String get teacherHomeRoleLabel => 'Teacher';

  @override
  String teacherHomeEyebrow(String date) {
    return '$date · Teacher';
  }

  @override
  String get teacherHomeSubtitle => 'Track attendance, daily care, and pickups today';

  @override
  String get teacherHomeTodayAttendanceEyebrow => 'TODAY\'S ATTENDANCE';

  @override
  String teacherHomePresentCountLabel(int present, int total) {
    return '$present/$total present';
  }

  @override
  String get teacherHomePresentSuffix => 'present';

  @override
  String teacherHomeStudentsFraction(int recorded, int total) {
    return '$recorded/$total students';
  }

  @override
  String teacherHomeStudentsCountChip(int count) {
    return '$count kids';
  }

  @override
  String get teacherHomeCompleteBadge => 'Full';

  @override
  String get teacherHomeAttendanceCompleted => 'Attendance completed for today';

  @override
  String get teacherHomeNoStudentsYet => 'No students assigned to this class yet';

  @override
  String get teacherHomeChecklistTitle => 'Today\'s checklist';

  @override
  String teacherHomeChecklistRemaining(int count) {
    return '$count tasks remaining';
  }

  @override
  String get teacherHomeChecklistAttendanceTitle => 'Morning attendance';

  @override
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total) {
    return '$recorded/$total recorded';
  }

  @override
  String get teacherHomeChecklistAttendanceFallback => 'Open class attendance sheet';

  @override
  String get teacherHomeChecklistCareTitle => 'Log daily care';

  @override
  String get teacherHomeChecklistCareSubtitle => 'Update meals, naps, and activities for parents';

  @override
  String get teacherHomeChecklistPickupTitle => 'Confirm pickups';

  @override
  String get teacherHomeChecklistPickupFallback => 'Verify authorized pickers and hand over safely';

  @override
  String get teacherHomeTagDone => 'Done';

  @override
  String teacherHomeTagRemaining(int count) {
    return '$count left';
  }

  @override
  String get teacherHomeTagTodo => 'To do';

  @override
  String get teacherHomeTagOpen => 'Open';

  @override
  String teacherHomeTagWaiting(int count) {
    return '$count waiting';
  }

  @override
  String get teacherHomeQuickSectionTitle => 'Quick actions';

  @override
  String get teacherHomeQuickClassMenu => 'Class menu';

  @override
  String get teacherHomeQuickLeaveRequests => 'Leave requests';

  @override
  String get teacherHomeQuickStudentList => 'Students';

  @override
  String get teacherHomeQuickWorkSchedule => 'Schedule';

  @override
  String get teacherHomePickupVerifyHint => 'Verify the picker\'s identity before handover';

  @override
  String get teacherHomePendingLeavesNotice =>
      'The Principal approves leave requests; view here to plan class attendance.';

  @override
  String get teacherHomeDietaryLoadFailed => 'Could not load class allergy alerts. Please reload before mealtime.';

  @override
  String teacherHomeDietaryLoadFailedWithError(String error) {
    return '$error Please reload before mealtime.';
  }

  @override
  String get teacherHomeNoDietaryAlertsSubtitle => 'No active allergy alerts recorded';

  @override
  String get teacherHomeDietaryCheckPortions => 'Double-check meal portions today.';

  @override
  String teacherHomeDietaryAvoid(String allergens) {
    return 'Avoid: $allergens';
  }

  @override
  String get teacherHomeDietaryDetailsLabel => 'Affected students';

  @override
  String get teacherHomeOperationalFallbackTitle => 'Operational reminder';

  @override
  String get teacherHomeOperationalFallbackBody => 'Review today\'s classroom tasks.';

  @override
  String get teacherHomeOperationalOpenAction => 'Open';

  @override
  String get tuitionTitle => 'Tuition';

  @override
  String get tuitionDetailTitle => 'Invoice details';

  @override
  String get tuitionSummaryDueLabel => 'Total remaining balance';

  @override
  String get tuitionSummaryAllPaid => 'All tuition invoices are paid';

  @override
  String tuitionSummaryUnpaidCount(int count) {
    return '$count unpaid invoices';
  }

  @override
  String get tuitionReadOnlyNotice =>
      'Tuition details are read-only. Please contact the school office for payment instructions.';

  @override
  String get tuitionEmptyTitle => 'No tuition invoices';

  @override
  String get tuitionEmptyMessage => 'Your child\'s tuition invoices will appear here once issued by the school.';

  @override
  String tuitionPeriod(String period) {
    return 'Period $period';
  }

  @override
  String get tuitionPeriodLabel => 'Billing period';

  @override
  String get tuitionTotalAmount => 'Total';

  @override
  String get tuitionPaidAmount => 'Paid';

  @override
  String get tuitionRemainingAmount => 'Remaining';

  @override
  String get tuitionDueDate => 'Due date';

  @override
  String get tuitionBreakdownTitle => 'Fee breakdown';

  @override
  String get tuitionBaseFee => 'Base tuition';

  @override
  String get tuitionMealFee => 'Meal fee';

  @override
  String get tuitionBusFee => 'Bus fee';

  @override
  String get tuitionExtraFee => 'Extra fee';

  @override
  String get tuitionDiscount => 'Discount';

  @override
  String get tuitionPaymentsTitle => 'Payment history';

  @override
  String get tuitionPaymentsEmpty => 'No payments recorded yet.';

  @override
  String get tuitionTapToViewReceipt => 'Tap to view receipt';

  @override
  String get tuitionAdjustmentsTitle => 'Invoice adjustments';

  @override
  String get tuitionAdjustmentsEmpty => 'No adjustments for this invoice.';

  @override
  String get tuitionAdjustmentDiscount => 'Discount';

  @override
  String get tuitionAdjustmentSurcharge => 'Surcharge';

  @override
  String get tuitionAdjustmentRefund => 'Refund';

  @override
  String get tuitionReceiptTitle => 'Payment receipt';

  @override
  String get tuitionReceiptNumber => 'Receipt number';

  @override
  String get tuitionReceiptPaidAt => 'Paid at';

  @override
  String get tuitionReceiptMethod => 'Method';

  @override
  String get tuitionReceiptTxnRef => 'Transaction ref';

  @override
  String get tuitionReceiptAmount => 'Amount paid';

  @override
  String get tuitionReceiptStudent => 'Student';

  @override
  String get tuitionReceiptClass => 'Class';

  @override
  String get tuitionMethodCash => 'Cash';

  @override
  String get tuitionMethodBankTransfer => 'Bank transfer';

  @override
  String get tuitionMethodEwallet => 'E-wallet';

  @override
  String get tuitionMethodOther => 'Other';

  @override
  String get tuitionStatusOverdue => 'Overdue';
}
