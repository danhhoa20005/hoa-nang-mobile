import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import 'data/repositories/kitchen_ops_repository_impl.dart';
import 'domain/repositories/kitchen_ops_repository.dart';
import 'presentation/bloc/chef_daily_bloc.dart';
import 'presentation/bloc/chef_kitchen_history_bloc.dart';
import 'presentation/bloc/chef_menus_bloc.dart';
import 'presentation/bloc/chef_safety_inventory_bloc.dart';

/// Đăng ký DI cho phân hệ Bếp & Dinh dưỡng (`kitchen_ops`).
void registerKitchenOpsModule(GetIt sl) {
  sl
    ..registerLazySingleton<KitchenOpsRepository>(() => KitchenOpsRepositoryImpl(sl<ApiClient>()))
    ..registerFactory<ChefDailyBloc>(() => ChefDailyBloc(sl<KitchenOpsRepository>()))
    ..registerFactory<ChefMenusBloc>(() => ChefMenusBloc(sl<KitchenOpsRepository>()))
    ..registerFactory<ChefSafetyInventoryBloc>(() => ChefSafetyInventoryBloc(sl<KitchenOpsRepository>()))
    ..registerFactory<ChefKitchenHistoryBloc>(() => ChefKitchenHistoryBloc(sl<KitchenOpsRepository>()));
}
