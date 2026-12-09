import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/di/injector.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/app_tokens.dart';
import 'core/config/app_build_info.dart';
import 'core/diagnostics/redacted_error_reporter.dart';
import 'core/logging/redacted_logger.dart';
import 'l10n/gen/app_localizations.dart';

/// Phân loại lỗi khởi động trước `runApp()` (`OPS-02`):
/// - [configuration]: Lỗi cấu hình/bảo mật bắt buộc -> **fail-closed**, không cho retry, không tự chuyển server.
/// - [recoverable]: Lỗi bộ nhớ thiết lập hoặc đăng ký DI tạm thời -> cho phép single-flight retry sau khi reset DI.
enum BootstrapFaultKind { configuration, recoverable }

/// Trạng thái sự cố khởi động đã được làm sạch (không chứa stack trace, URL nội bộ hay PII).
class BootstrapFault {
  const BootstrapFault({required this.kind, required this.code});

  final BootstrapFaultKind kind;
  final String code;

  bool get canRetry => kind == BootstrapFaultKind.recoverable;
}

/// Bộ điều phối khởi động single-flight có khả năng phục hồi khi xảy ra lỗi trước `runApp()` (`OPS-02`).
class BootstrapRunner {
  BootstrapRunner({
    AppConfig Function()? configLoader,
    Future<void> Function(AppConfig config)? dependencyInitializer,
    Future<void> Function()? optionalPlatformInitializer,
  }) : _configLoader = configLoader ?? AppConfig.fromEnvironment,
       _dependencyInitializer = dependencyInitializer ?? configureDependencies,
       _optionalPlatformInitializer = optionalPlatformInitializer ?? _defaultOptionalPlatformSetup;

  final AppConfig Function() _configLoader;
  final Future<void> Function(AppConfig config) _dependencyInitializer;
  final Future<void> Function() _optionalPlatformInitializer;

  Future<BootstrapFault?>? _inFlight;

  /// Thực thi một lượt khởi tạo theo cơ chế single-flight; trả `null` nếu thành công,
  /// hoặc [BootstrapFault] đã phân loại nếu thất bại.
  Future<BootstrapFault?> runAttempt() {
    final existing = _inFlight;
    if (existing != null) return existing;
    final future = _execute();
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) {
        _inFlight = null;
      }
    });
  }

  Future<BootstrapFault?> _execute() async {
    final AppConfig config;
    try {
      config = _configLoader();
    } on AppConfigException catch (e, st) {
      RedactedLogger.log('Bootstrap config rejected', name: 'bootstrap', error: e, stackTrace: st);
      return const BootstrapFault(kind: BootstrapFaultKind.configuration, code: 'BOOT_CFG_INVALID');
    } on Object catch (e, st) {
      RedactedLogger.log('Bootstrap unexpected config error', name: 'bootstrap', error: e, stackTrace: st);
      return const BootstrapFault(kind: BootstrapFaultKind.configuration, code: 'BOOT_CFG_ERROR');
    }

    // Dịch vụ nền tảng tùy chọn (edge-to-edge overlay) không được làm hỏng luồng khởi động chính.
    try {
      await _optionalPlatformInitializer();
    } on Object catch (e, st) {
      RedactedLogger.log('Optional platform setup degraded', name: 'bootstrap', error: e, stackTrace: st);
    }

    try {
      await Future.wait<void>([
        initializeDateFormatting('vi'),
        initializeDateFormatting('en'),
        _dependencyInitializer(config),
      ]);
      return null;
    } on AppConfigException catch (e, st) {
      RedactedLogger.log('Bootstrap security/config fault', name: 'bootstrap', error: e, stackTrace: st);
      await resetDependencies();
      return const BootstrapFault(kind: BootstrapFaultKind.configuration, code: 'BOOT_SEC_INVALID');
    } on PlatformException catch (e, st) {
      RedactedLogger.log('Bootstrap storage platform fault', name: 'bootstrap', error: e, stackTrace: st);
      await resetDependencies();
      return const BootstrapFault(kind: BootstrapFaultKind.recoverable, code: 'BOOT_STORAGE_IO');
    } on Object catch (e, st) {
      RedactedLogger.log('Bootstrap dependency fault', name: 'bootstrap', error: e, stackTrace: st);
      await resetDependencies();
      return const BootstrapFault(kind: BootstrapFaultKind.recoverable, code: 'BOOT_DI_INIT');
    }
  }

  static Future<void> _defaultOptionalPlatformSetup() async {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
      ),
    );
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}

/// Khởi tạo ứng dụng: gắn bộ bắt lỗi che PII trước tiên, giới hạn `ImageCache`, chạy [BootstrapRunner]
/// và hiển thị giao diện phục hồi tối giản nếu lỗi xảy ra trước khi [SchoolApp] sẵn sàng (`OPS-02`).
Future<void> bootstrap() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      RedactedErrorReporter.installGlobalHook();
      RedactedLogger.installGlobalErrorHandlers();
      // PERFORMANCE: Giới hạn bộ đệm ảnh giải mã (64MB / 120 ảnh) tránh phình RAM trên máy Android tầm trung.
      PaintingBinding.instance.imageCache
        ..maximumSize = 120
        ..maximumSizeBytes = 64 << 20;

      final runner = BootstrapRunner();
      final fault = await runner.runAttempt();
      if (fault == null) {
        runApp(const SchoolApp());
      } else {
        runApp(BootstrapRecoveryHost(initialFault: fault, runner: runner));
      }
    },
    (error, stack) {
      RedactedErrorReporter.instance.recordUnhandledException(error, source: 'ZONE_ERROR');
      RedactedLogger.log('Uncaught: ${error.runtimeType}', name: 'app', error: error, stackTrace: stack);
    },
  );
}

/// Widget gốc tối giản, độc lập hoàn toàn với `GetIt`, `SharedPreferences` và `Firebase` (`OPS-02`).
/// Khi người dùng bấm *Thử lại* và khởi tạo thành công, chuyển thẳng sang ứng dụng chính mà không cần kill app.
class BootstrapRecoveryHost extends StatefulWidget {
  const BootstrapRecoveryHost({super.key, required this.initialFault, required this.runner, this.recoveredBuilder});

  final BootstrapFault initialFault;
  final BootstrapRunner runner;
  final WidgetBuilder? recoveredBuilder;

  @override
  State<BootstrapRecoveryHost> createState() => _BootstrapRecoveryHostState();
}

class _BootstrapRecoveryHostState extends State<BootstrapRecoveryHost> {
  late BootstrapFault? _fault = widget.initialFault;
  bool _retrying = false;

  Future<void> _handleRetry() async {
    if (_retrying || _fault == null || !_fault!.canRetry) return;
    setState(() => _retrying = true);
    final nextFault = await widget.runner.runAttempt();
    if (!mounted) return;
    setState(() {
      _retrying = false;
      _fault = nextFault;
    });
  }

  @override
  Widget build(BuildContext context) {
    final fault = _fault;
    if (fault == null) {
      final builder = widget.recoveredBuilder;
      return builder != null ? builder(context) : const SchoolApp();
    }
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(RoleTheme.neutral, Brightness.light),
      themeMode: ThemeMode.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _BootstrapRecoveryScreen(fault: fault, retrying: _retrying, onRetry: fault.canRetry ? _handleRetry : null),
    );
  }
}

class _BootstrapRecoveryScreen extends StatelessWidget {
  const _BootstrapRecoveryScreen({required this.fault, required this.retrying, this.onRetry});

  final BootstrapFault fault;
  final bool retrying;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bodyText = fault.canRetry ? l10n.bootstrapRecoveryRecoverableBody : l10n.bootstrapRecoveryConfigBody;
    final diagCode = '${fault.code} · ${AppBuildInfo.fullVersion}';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppSizes.dialogMaxWidthPhone),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    fault.canRetry ? Icons.refresh_rounded : Icons.gpp_maybe_outlined,
                    size: AppSizes.featureIcon,
                    color: scheme.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.bootstrapRecoveryTitle, textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    bodyText,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                    decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: AppRadius.chip),
                    child: Text(
                      l10n.bootstrapRecoveryCodeLabel(diagCode),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: AppSpacing.xl),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: double.infinity, minHeight: AppSizes.buttonMinHeight),
                      child: FilledButton.icon(
                        key: const ValueKey<String>('bootstrap.retry'),
                        onPressed: retrying ? null : onRetry,
                        icon: retrying
                            ? const SizedBox(
                                width: AppSizes.iconSm,
                                height: AppSizes.iconSm,
                                child: CircularProgressIndicator(strokeWidth: AppSizes.borderWidth),
                              )
                            : const Icon(Icons.refresh_rounded),
                        label: Text(l10n.commonRetry),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
