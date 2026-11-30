import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/domain/entities/auth_entities.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/settings/presentation/bloc/settings_bloc.dart';
import '../l10n/gen/app_localizations.dart';
import 'di/injector.dart';
import 'router/app_router.dart';
import 'shell/session_scope.dart';
import 'theme/app_theme.dart';

/// Widget gốc: theme theo vai trò, bản địa hóa, router theo phiên.
class SchoolApp extends StatefulWidget {
  const SchoolApp({super.key});

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  final AuthBloc _authBloc = sl<AuthBloc>();
  late final GoRouter _router = createRouter(_authBloc);

  @override
  void initState() {
    super.initState();
    _authBloc.add(const AuthStarted());
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<SettingsBloc>.value(value: sl<SettingsBloc>()),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, settings) {
          final role = context.select<AuthBloc, UserRole?>((b) => b.state.role);
          final roleTheme = switch (role) {
            UserRole.teacher => RoleTheme.teacher,
            UserRole.parent => RoleTheme.parent,
            _ => RoleTheme.neutral,
          };
          return MaterialApp.router(
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(roleTheme, Brightness.light),
            darkTheme: AppTheme.build(roleTheme, Brightness.dark),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
            // NOTE: BLoC ngữ cảnh (con/lớp đang chọn) gắn theo phiên, nằm trên
            // Navigator để cả màn trong shell và màn toàn màn hình dùng chung.
            builder: (context, child) => SessionScope(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
