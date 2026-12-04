import 'package:get_it/get_it.dart';

import '../../core/network/api_client.dart';
import '../auth/presentation/bloc/auth_bloc.dart';
import 'data/repositories/parent_home_repository_impl.dart';
import 'domain/repositories/parent_home_repository.dart';
import 'presentation/bloc/parent_home_bloc.dart';

/// Đăng ký phụ thuộc của feature `parent_home`.
void registerParentHomeModule(GetIt sl) {
  sl
    ..registerLazySingleton<ParentHomeRepository>(() => ParentHomeRepositoryImpl(sl<ApiClient>()))
    ..registerFactory(
      () => ParentHomeBloc(
        repository: sl<ParentHomeRepository>(),
        isModuleEnabled: (module) => sl<AuthBloc>().state.session?.tenant.isModuleEnabled(module) ?? false,
      ),
    );
}
