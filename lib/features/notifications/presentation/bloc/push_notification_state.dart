part of 'push_notification_bloc.dart';

final class PushNotificationState extends Equatable {
  const PushNotificationState({
    this.configStatus = PushConfigStatus.disabled,
    this.permission = SystemNotificationPermission.notDetermined,
    this.sdkRegistrationStatus = PushSdkRegistrationStatus.idle,
    this.backendBindingStatus = PushBackendBindingStatus.unavailable,
    this.hasActiveRegistration = false,
    this.sessionGeneration = 0,
    this.requesting = false,
    this.pushEnabled = true,
    this.chatPushEnabled = true,
    this.schoolPushEnabled = true,
    this.promptDismissed = false,
    this.pendingRoute,
    this.grantedTick = 0,
    this.badgeRefreshTick = 0,
    this.chatInvalidationTick = 0,
    this.lastInvalidatedConversationId,
    this.maskedRegistrationTail,
    this.devFidCopiedTick = 0,
  });

  factory PushNotificationState.fromPrefs(
    PreferencesStorage prefs, {
    PushConfigStatus configStatus = PushConfigStatus.disabled,
    PushBackendBindingStatus backendBindingStatus = PushBackendBindingStatus.unavailable,
  }) => PushNotificationState(
    configStatus: configStatus,
    backendBindingStatus: backendBindingStatus,
    pushEnabled: prefs.pushNotificationsEnabled,
    chatPushEnabled: prefs.chatPushEnabled,
    schoolPushEnabled: prefs.schoolPushEnabled,
    promptDismissed: prefs.pushPromptDismissed,
  );

  /// Trục 1 (§7.1): trạng thái cấu hình tích hợp FCM (`disabled` / `devReady` / `productionApproved` / `unavailable`).
  final PushConfigStatus configStatus;

  /// Trục 2 (§7.1): quyền thông báo của hệ điều hành.
  final SystemNotificationPermission permission;

  /// Trục 3 (§7.1): trạng thái đăng ký FID với SDK FCM (chỉ lưu cờ, KHÔNG lưu chuỗi FID thô trong state).
  final PushSdkRegistrationStatus sdkRegistrationStatus;

  /// Trục 4 (§7.1): trạng thái liên kết thiết bị với Backend (`unavailable` cho tới khi Backend bàn giao M3).
  final PushBackendBindingStatus backendBindingStatus;

  /// Đã nhận FID hợp lệ trong RAM của phiên hiện tại hay chưa (không phơi bày raw FID).
  final bool hasActiveRegistration;

  /// Thế hệ phiên hiện tại — tăng mỗi lần đăng xuất, hết phiên, đổi tài khoản/vai trò hoặc đăng nhập lại.
  final int sessionGeneration;

  final bool requesting;
  final bool pushEnabled;
  final bool chatPushEnabled;
  final bool schoolPushEnabled;
  final bool promptDismissed;
  final String? pendingRoute;
  final int grantedTick;

  /// Tăng khi nhận tín hiệu push hợp lệ yêu cầu đồng bộ lại badge/inbox từ REST (không bao giờ tự cộng `+1`).
  final int badgeRefreshTick;

  /// Tăng khi có tín hiệu cập nhật tin nhắn từ push/realtime để màn Chat đang mở đồng bộ REST đã gộp (MF-19/MF-25).
  final int chatInvalidationTick;

  /// ID cuộc trò chuyện gắn với `chatInvalidationTick` gần nhất (`null` = làm mới toàn bộ hội thoại đang hiển thị).
  final String? lastInvalidatedConversationId;

  /// Đuôi 4 ký tự đã che của FID (`••••abcd`) chỉ dùng để nhận biết trên màn kiểm thử Dev, KHÔNG BAO GIỜ chứa FID thô.
  final String? maskedRegistrationTail;

  /// Tăng khi sao chép FID thử nghiệm vào clipboard thành công trong chế độ `FCM_DEV_TEST=true`.
  final int devFidCopiedTick;

  /// Thông báo hệ thống trên thiết bị sẵn sàng hiển thị khi phát hiện cập nhật mới.
  bool get isEffectivelyActive => permission.isGranted && pushEnabled;

  /// Chỉ `true` khi CẢ 4 điều kiện đạt: quyền OS + bật trong app + SDK đã đăng ký FID + Backend xác nhận `linked`.
  bool get isServerPushConnected =>
      isEffectivelyActive &&
      sdkRegistrationStatus == PushSdkRegistrationStatus.registered &&
      backendBindingStatus == PushBackendBindingStatus.linked;

  /// Có nên hiển thị thẻ nhắc cấp quyền nhẹ nhàng trong màn Tin nhắn / Thông báo hay không.
  bool get shouldShowPrePermissionBanner =>
      !promptDismissed && permission != SystemNotificationPermission.unsupported && !permission.isGranted;

  PushNotificationState copyWith({
    PushConfigStatus? configStatus,
    SystemNotificationPermission? permission,
    PushSdkRegistrationStatus? sdkRegistrationStatus,
    PushBackendBindingStatus? backendBindingStatus,
    bool? hasActiveRegistration,
    int? sessionGeneration,
    bool? requesting,
    bool? pushEnabled,
    bool? chatPushEnabled,
    bool? schoolPushEnabled,
    bool? promptDismissed,
    String? pendingRoute,
    bool clearPendingRoute = false,
    int? grantedTick,
    int? badgeRefreshTick,
    int? chatInvalidationTick,
    String? lastInvalidatedConversationId,
    bool clearLastInvalidatedConversationId = false,
    String? maskedRegistrationTail,
    bool clearMaskedRegistrationTail = false,
    int? devFidCopiedTick,
  }) {
    return PushNotificationState(
      configStatus: configStatus ?? this.configStatus,
      permission: permission ?? this.permission,
      sdkRegistrationStatus: sdkRegistrationStatus ?? this.sdkRegistrationStatus,
      backendBindingStatus: backendBindingStatus ?? this.backendBindingStatus,
      hasActiveRegistration: hasActiveRegistration ?? this.hasActiveRegistration,
      sessionGeneration: sessionGeneration ?? this.sessionGeneration,
      requesting: requesting ?? this.requesting,
      pushEnabled: pushEnabled ?? this.pushEnabled,
      chatPushEnabled: chatPushEnabled ?? this.chatPushEnabled,
      schoolPushEnabled: schoolPushEnabled ?? this.schoolPushEnabled,
      promptDismissed: promptDismissed ?? this.promptDismissed,
      pendingRoute: clearPendingRoute ? null : (pendingRoute ?? this.pendingRoute),
      grantedTick: grantedTick ?? this.grantedTick,
      badgeRefreshTick: badgeRefreshTick ?? this.badgeRefreshTick,
      chatInvalidationTick: chatInvalidationTick ?? this.chatInvalidationTick,
      lastInvalidatedConversationId: clearLastInvalidatedConversationId
          ? null
          : (lastInvalidatedConversationId ?? this.lastInvalidatedConversationId),
      maskedRegistrationTail: clearMaskedRegistrationTail
          ? null
          : (maskedRegistrationTail ?? this.maskedRegistrationTail),
      devFidCopiedTick: devFidCopiedTick ?? this.devFidCopiedTick,
    );
  }

  @override
  List<Object?> get props => [
    configStatus,
    permission,
    sdkRegistrationStatus,
    backendBindingStatus,
    hasActiveRegistration,
    sessionGeneration,
    requesting,
    pushEnabled,
    chatPushEnabled,
    schoolPushEnabled,
    promptDismissed,
    pendingRoute,
    grantedTick,
    badgeRefreshTick,
    chatInvalidationTick,
    lastInvalidatedConversationId,
    maskedRegistrationTail,
    devFidCopiedTick,
  ];
}
