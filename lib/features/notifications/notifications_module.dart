import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';

import '../../app/config/app_config.dart';
import '../../core/network/api_client.dart';
import '../../core/platform/fcm_push_messaging_adapter.dart';
import '../../core/platform/system_notification_service.dart';
import '../../core/session/session_events.dart';
import '../../core/storage/preferences_storage.dart';
import 'data/datasources/http_push_device_binding_gateway.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/usecases/notifications_usecases.dart';
import 'presentation/bloc/notifications_bloc.dart';
import 'presentation/bloc/push_notification_bloc.dart';

/// Đăng ký phụ thuộc của feature `notifications` và điều phối quyền thông báo hệ thống + FCM có điều kiện.
void registerNotificationsModule(GetIt sl) {
  var pushBlocInstantiated = false;
  if (!sl.isRegistered<SystemNotificationService>()) {
    sl.registerLazySingleton<SystemNotificationService>(
      MethodChannelSystemNotificationService.new,
      dispose: (s) => s.dispose(),
    );
  }
  if (!sl.isRegistered<PushMessagingAdapter>()) {
    sl.registerLazySingleton<PushMessagingAdapter>(() {
      final config = sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
      if (config != null && config.fcmEnabled) {
        return FcmPushMessagingAdapter(fcmEnabled: true, productionApproved: config.fcmProdApproved);
      }
      return const NoopPushMessagingAdapter();
    }, dispose: (a) => a.dispose());
  }
  if (!sl.isRegistered<PushDeviceBindingGateway>()) {
    sl.registerLazySingleton<PushDeviceBindingGateway>(() {
      final config = sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
      if (config != null && config.fcmEnabled && config.fcmProdApproved) {
        return HttpPushDeviceBindingGateway(sl<ApiClient>());
      }
      return const UnavailablePushDeviceBindingGateway();
    });
  }
  sl
    ..registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetNotifications(sl()))
    ..registerLazySingleton(() => MarkNotificationRead(sl()))
    ..registerLazySingleton(() => MarkAllNotificationsRead(sl()))
    ..registerFactory(() => NotificationsBloc(getNotifications: sl(), markRead: sl(), markAllRead: sl()))
    ..registerLazySingleton<PushNotificationBloc>(() {
      pushBlocInstantiated = true;
      final config = sl.isRegistered<AppConfig>() ? sl<AppConfig>() : null;
      return PushNotificationBloc(
        notificationService: sl<SystemNotificationService>(),
        preferences: sl<PreferencesStorage>(),
        messagingAdapter: sl<PushMessagingAdapter>(),
        bindingGateway: sl<PushDeviceBindingGateway>(),
        verifyConversationAccess: sl.isRegistered<PushConversationAccessVerifier>()
            ? sl<PushConversationAccessVerifier>()
            : null,
        copyDevFidToClipboard: (config != null && config.fcmDevTest)
            ? (fid) => Clipboard.setData(ClipboardData(text: fid))
            : null,
      );
    }, dispose: (b) => b.close());

  // SECURITY (`KX-05`): Thu hồi liên kết push (`DELETE /push/devices/:id`) + hủy đăng ký FID có timeout giới hạn
  // TRƯỚC KHI `AuthRepositoryImpl.logout()` hủy `sessionGeneration` và xóa JWT.
  if (sl.isRegistered<SessionEvents>()) {
    sl<SessionEvents>().registerPreLogoutTeardown(({required timeout}) async {
      if (pushBlocInstantiated && sl.isRegistered<PushNotificationBloc>()) {
        final pushBloc = sl<PushNotificationBloc>();
        if (!pushBloc.isClosed) {
          final done = Completer<PushBackendRevocationStatus>();
          pushBloc.add(PushNotificationSessionCleared(onTeardownCompleted: done, teardownTimeout: timeout));
          await done.future.timeout(timeout);
          return;
        }
      }
      if (sl.isRegistered<PushDeviceBindingGateway>()) {
        final gateway = sl<PushDeviceBindingGateway>();
        if (gateway.isBackendSupported) {
          await gateway.revokeCurrentDevice().timeout(timeout);
        }
      }
    });
  }
}
