import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_config.dart';
import '../../core/network/auth_interceptor.dart';
import '../../core/network/network_info.dart';
import '../../core/network/redacted_log_interceptor.dart';
import '../../core/network/retry_policy.dart';
import '../../core/session/session_events.dart';
import '../../core/storage/preferences_storage.dart';
import '../../core/storage/token_storage.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/domain/usecases/chat_usecases.dart';
import '../../features/chat/presentation/bloc/chat_thread_bloc.dart';
import '../../features/chat/presentation/bloc/conversations_bloc.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../config/app_config.dart';
import '../shell/unread_badges_bloc.dart';
import 'feature_modules.dart';

/// Composition root: nơi DUY NHẤT nối các lớp triển khai với interface.
///
/// NOTE: Domain/presentation không truy cập GetIt trực tiếp ngoài lớp
/// `*_module.dart` và các widget cung cấp BLoC (BlocProvider create).
final GetIt sl = GetIt.instance;

Future<void> configureDependencies(AppConfig config, {TokenStorage? tokenStorage, NetworkInfo? networkInfo}) async {
  final prefs = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<AppConfig>(config)
    ..registerSingleton<PreferencesStorage>(SharedPreferencesStorage(prefs))
    ..registerSingleton<TokenStorage>(tokenStorage ?? SecureTokenStorage())
    ..registerSingleton<SessionEvents>(SessionEvents(), dispose: (e) => e.dispose())
    ..registerSingleton<NetworkInfo>(networkInfo ?? ConnectivityNetworkInfo());

  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      // SECURITY: không theo redirect tự động để token không đi tới host khác.
      followRedirects: false,
    ),
  );
  dio.interceptors.addAll([
    AuthInterceptor(tokenStorage: sl<TokenStorage>(), apiUri: config.apiUri),
    RetryPolicyInterceptor(dio: dio),
    // SECURITY: tắt hoàn toàn HTTP logger trong release build và production.
    if (!kReleaseMode && !config.isProduction) RedactedLogInterceptor(),
  ]);
  final sessionEvents = sl<SessionEvents>();
  final client = ApiClient(dio)
    ..onUnauthorized = sessionEvents.notifyExpired
    ..onModuleGateDesync = sessionEvents.notifyModuleGateDesync
    ..onMaintenance = sessionEvents.notifyMaintenance;
  sl
    ..registerSingleton<Dio>(dio, dispose: (d) => d.close(force: true))
    ..registerSingleton<ApiClient>(client, dispose: (c) => c.cancelAll());

  registerFeatureModules(sl);

  // HN-021: BLoC đếm chưa đọc cấp phiên (thông báo + tin nhắn) cho tất cả shell và thanh chuông.
  if (sl.isRegistered<UnreadBadgesBloc>()) sl.unregister<UnreadBadgesBloc>();
  sl.registerFactory<UnreadBadgesBloc>(
    () =>
        UnreadBadgesBloc(notificationsRepository: sl<NotificationsRepository>(), chatRepository: sl<ChatRepository>()),
  );

  // HN-009: Cấp ChatRepository cho ConversationsBloc & ChatThreadBloc để lưu trữ hội thoại thật.
  if (sl.isRegistered<ConversationsBloc>()) sl.unregister<ConversationsBloc>();
  sl.registerFactory<ConversationsBloc>(
    () => ConversationsBloc(sl<GetConversations>(), chatRepository: sl<ChatRepository>()),
  );
  if (sl.isRegistered<ChatThreadBloc>()) sl.unregister<ChatThreadBloc>();
  sl.registerFactory<ChatThreadBloc>(
    () => ChatThreadBloc(
      getConversation: sl<GetConversation>(),
      getMessages: sl<GetMessages>(),
      sendMessage: sl<SendMessage>(),
      editMessage: sl<EditMessage>(),
      deleteMessage: sl<DeleteMessage>(),
      markRead: sl<MarkConversationRead>(),
      chatRepository: sl<ChatRepository>(),
    ),
  );
}
