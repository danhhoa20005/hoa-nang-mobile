part of 'push_notification_bloc.dart';

/// Kết quả kiểm tra quyền truy cập cuộc trò chuyện trước khi điều hướng từ thông báo đẩy (`MTEST-18`).
enum PushTargetAccessResult { allowed, forbiddenOrMissing, sessionInvalidated }

/// Hàm xác minh quyền đọc cuộc trò chuyện qua REST API thật trước khi mở màn hình hội thoại từ push.
typedef PushConversationAccessVerifier = Future<PushTargetAccessResult> Function(String conversationId);

/// Kênh sao chép FID vào bộ nhớ tạm chỉ được cấp khi chạy bản kiểm thử cô lập `FCM_DEV_TEST=true` (§6.1 / §11).
typedef PushDevFidClipboardWriter = Future<void> Function(String fid);

sealed class PushNotificationEvent extends Equatable {
  const PushNotificationEvent();

  @override
  List<Object?> get props => [];
}

/// Khởi động kiểm tra trạng thái quyền hệ thống, cấu hình FCM và thông báo mở lạnh (`cold start`).
final class PushNotificationStarted extends PushNotificationEvent {
  const PushNotificationStarted();
}

/// Đồng bộ lại trạng thái quyền từ hệ điều hành (ví dụ ngay sau khi người dùng quay lại từ Cài đặt máy).
final class PushNotificationStatusRefreshed extends PushNotificationEvent {
  const PushNotificationStatusRefreshed();
}

/// Người dùng bấm nút xin cấp quyền thông báo hệ thống (`POST_NOTIFICATIONS` / `UNUserNotificationCenter`).
final class PushNotificationPermissionRequested extends PushNotificationEvent {
  const PushNotificationPermissionRequested();
}

/// Người dùng yêu cầu mở màn hình Cài đặt thông báo của hệ điều hành.
final class PushNotificationOpenSettingsRequested extends PushNotificationEvent {
  const PushNotificationOpenSettingsRequested();
}

/// Người dùng bấm "Để sau" trên thẻ gợi ý bật thông báo đẩy.
final class PushNotificationPromptDismissed extends PushNotificationEvent {
  const PushNotificationPromptDismissed();
}

/// Bật/tắt công tắc tổng thông báo đẩy ngoài màn hình trong Cài đặt tài khoản.
final class PushNotificationMasterToggled extends PushNotificationEvent {
  const PushNotificationMasterToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Bật/tắt từng nhóm kênh thông báo cục bộ trên thiết bị (tin nhắn PH-GV hoặc thông báo trường học & đón trả).
final class PushNotificationChannelToggled extends PushNotificationEvent {
  const PushNotificationChannelToggled({this.chatEnabled, this.schoolEnabled});

  final bool? chatEnabled;
  final bool? schoolEnabled;

  @override
  List<Object?> get props => [chatEnabled, schoolEnabled];
}

/// Đánh dấu đã điều hướng xong `pendingRoute` để không điều hướng lặp lại.
final class PushNotificationPendingRouteConsumed extends PushNotificationEvent {
  const PushNotificationPendingRouteConsumed();
}

/// Đồng bộ ngữ cảnh phiên xác thực hiện hành (tài khoản, trường, vai trò, module bật, danh sách bé được phép).
final class PushNotificationSessionUpdated extends PushNotificationEvent {
  const PushNotificationSessionUpdated(this.session);

  /// `null` khi xác nhận người dùng đang ở trạng thái chưa đăng nhập sau Splash.
  final PushSessionContext? session;

  @override
  List<Object?> get props => [session];
}

/// Xóa sạch thông báo ngoài màn hình, hủy đăng ký FID, thu hồi liên kết thiết bị và tăng `sessionGeneration`
/// khi đăng xuất/đổi phiên (`KX-05`).
final class PushNotificationSessionCleared extends PushNotificationEvent {
  const PushNotificationSessionCleared({this.onTeardownCompleted, this.teardownTimeout});

  final Completer<PushBackendRevocationStatus>? onTeardownCompleted;
  final Duration? teardownTimeout;

  @override
  List<Object?> get props => [teardownTimeout];
}

/// Nhóm sự kiện đến từ tầng vận chuyển (FCM FID / `onMessage` / `onMessageOpenedApp` / local tap).
sealed class PushTransportEvent extends PushNotificationEvent {
  const PushTransportEvent();
}

/// Callback khi SDK FCM cấp mới/xoay vòng FID (`fid != null`) hoặc xác nhận đã hủy đăng ký (`fid == null`).
final class PushRegistrationChanged extends PushTransportEvent {
  const PushRegistrationChanged({required this.fid, required this.observedGeneration, this.observedSdkEpoch});

  final String? fid;
  final int observedGeneration;
  final int? observedSdkEpoch;

  @override
  List<Object?> get props => [fid, observedGeneration, observedSdkEpoch];
}

/// Nhận thông báo đẩy FCM khi ứng dụng đang mở ở foreground (`onMessage` — MF-19).
final class PushForegroundMessageReceived extends PushTransportEvent {
  const PushForegroundMessageReceived(this.message);

  final RawPushMessage message;

  @override
  List<Object?> get props => [message];
}

/// Người dùng chạm vào thông báo FCM từ nền (`onMessageOpenedApp`) để mở ứng dụng (`MF-21`).
final class PushRemoteTapReceived extends PushTransportEvent {
  const PushRemoteTapReceived(this.message);

  final RawPushMessage message;

  @override
  List<Object?> get props => [message];
}

/// Người dùng chạm vào thông báo cục bộ do `SystemNotificationService` hiển thị.
final class PushLocalRouteTapReceived extends PushTransportEvent {
  const PushLocalRouteTapReceived(this.route);

  final String route;

  @override
  List<Object?> get props => [route];
}

/// Yêu cầu sao chép FID đã đăng ký sang bộ nhớ tạm phục vụ gửi thử nghiệm `FTEST-01..12` (không ghi log, không lộ UI).
final class PushDevFidCopyRequested extends PushTransportEvent {
  const PushDevFidCopyRequested();
}

/// Kết quả cleanup nội bộ; chỉ backend xác nhận mới gỡ cờ thu hồi đang chờ.
final class _PushBackendRevocationCompleted extends PushTransportEvent {
  const _PushBackendRevocationCompleted({required this.operation, required this.status});

  final int operation;
  final PushBackendRevocationStatus status;

  @override
  List<Object?> get props => [operation, status];
}
