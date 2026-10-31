import 'dart:developer' as developer;
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'app/app.dart';
import 'app/app_dependencies.dart';

/// Bộ quan sát vòng đời `Bloc` toàn cục phục vụ ghi nhật ký kỹ thuật an toàn.
///
/// Tuyệt đối không in JWT token hoặc mật khẩu ra nhật ký.
class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onTransition(
    Bloc<dynamic, dynamic> bloc,
    Transition<dynamic, dynamic> transition,
  ) {
    super.onTransition(bloc, transition);
    developer.log(
      '${bloc.runtimeType}: ${transition.event.runtimeType}',
      name: 'HoaNangBloc',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    developer.log(
      'Lỗi trong ${bloc.runtimeType}: $error',
      name: 'HoaNangBloc',
      error: error,
      stackTrace: stackTrace,
    );
    super.onError(bloc, error, stackTrace);
  }
}

/// Khởi tạo môi trường Flutter, rào chắn lỗi toàn cục (`FlutterError` & `PlatformDispatcher`),
/// `Bloc.observer` và bảng phụ thuộc trước khi chạy ứng dụng.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    developer.log(
      'Lỗi khung giao diện Flutter: ${details.exceptionAsString()}',
      name: 'HoaNangCrashGuard',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    developer.log(
      'Lỗi bất đồng bộ chưa bắt: $error',
      name: 'HoaNangCrashGuard',
      error: error,
      stackTrace: stack,
    );
    return true;
  };

  Bloc.observer = const AppBlocObserver();
  final dependencies = AppDependencies.create();
  runApp(HoaNangApp(dependencies: dependencies));
}
