import 'package:dio/dio.dart';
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
import '../config/app_config.dart';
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
    ..registerSingleton<SessionEvents>(SessionEvents())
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
    if (!config.isProduction) RedactedLogInterceptor(),
  ]);
  final client = ApiClient(dio)..onUnauthorized = sl<SessionEvents>().notifyExpired;
  sl
    ..registerSingleton<Dio>(dio)
    ..registerSingleton<ApiClient>(client);

  registerFeatureModules(sl);
}
