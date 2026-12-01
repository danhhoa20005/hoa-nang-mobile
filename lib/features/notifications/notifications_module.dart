import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/notifications_repository_impl.dart';
import 'domain/repositories/notifications_repository.dart';
import 'domain/usecases/notifications_usecases.dart';
import 'presentation/bloc/notifications_bloc.dart';

/// Đăng ký phụ thuộc của feature `notifications`.
void registerNotificationsModule(GetIt sl) {
  sl
    ..registerLazySingleton<NotificationsRepository>(() => NotificationsRepositoryImpl(sl<ApiClient>()))
    ..registerLazySingleton(() => GetNotifications(sl()))
    ..registerLazySingleton(() => MarkNotificationRead(sl()))
    ..registerLazySingleton(() => MarkAllNotificationsRead(sl()))
    ..registerFactory(() => NotificationsBloc(getNotifications: sl(), markRead: sl(), markAllRead: sl()));
}
