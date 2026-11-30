import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_update_entities.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/domain/usecases/app_update_usecases.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:school_mobile/features/app_update/presentation/widgets/app_update_dialog.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAppUpdateRepo extends Mock implements AppUpdateRepository {}

void main() {
  const currentV = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1);
  const newRelease = AppReleaseInfo(
    tagName: 'v0.2.0',
    version: AppVersion(major: 0, minor: 2, patch: 0),
    releaseNotes: '- Cải thiện tốc độ điểm danh\n- Bổ sung nhận suất ăn',
    htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.0',
    apkDownloadUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.0/app-release.apk',
    apkFileName: 'app-release.apk',
    apkSizeBytes: 32 * 1024 * 1024,
    expectedSha256: 'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2',
  );

  setUpAll(() {
    registerFallbackValue(newRelease);
    registerFallbackValue(Cancellation());
  });

  late _MockAppUpdateRepo repo;

  AppUpdateBloc makeBloc({bool android = true, bool configured = true}) {
    when(() => repo.isConfigured).thenReturn(configured);
    when(() => repo.supportsDirectApkInstall).thenReturn(android);
    when(() => repo.getCurrentVersion()).thenAnswer((_) async => currentV);
    return AppUpdateBloc(
      checkAppUpdate: CheckAppUpdate(repo),
      downloadAppUpdate: DownloadAppUpdate(repo),
      installAppUpdate: InstallAppUpdate(repo),
    );
  }

  setUp(() {
    repo = _MockAppUpdateRepo();
  });

  group('AppUpdateBloc', () {
    blocTest<AppUpdateBloc, AppUpdateState>(
      'kiểm tra khởi động phát hiện bản mới chưa bỏ qua → mở hộp thoại (promptSeq = 1)',
      setUp: () {
        when(
          () => repo.checkForUpdate(respectThrottle: true, respectSkip: true, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async => const Success(
            UpdateCheckResult(currentVersion: currentV, latestRelease: newRelease, hasUpdate: true, isSkipped: false),
          ),
        );
      },
      build: makeBloc,
      act: (b) => b.add(const AppUpdateStartupChecked()),
      verify: (b) {
        expect(b.state.status, AppUpdateStatus.available);
        expect(b.state.release, newRelease);
        expect(b.state.promptSeq, 1);
      },
    );

    blocTest<AppUpdateBloc, AppUpdateState>(
      'kiểm tra khởi động gặp phiên bản đã bỏ qua → không làm phiền người dùng (promptSeq = 0)',
      setUp: () {
        when(
          () => repo.checkForUpdate(respectThrottle: true, respectSkip: true, cancellation: any(named: 'cancellation')),
        ).thenAnswer(
          (_) async => const Success(
            UpdateCheckResult(currentVersion: currentV, latestRelease: newRelease, hasUpdate: true, isSkipped: true),
          ),
        );
      },
      build: makeBloc,
      act: (b) => b.add(const AppUpdateStartupChecked()),
      verify: (b) {
        expect(b.state.status, AppUpdateStatus.available);
        expect(b.state.promptSeq, 0);
      },
    );

    blocTest<AppUpdateBloc, AppUpdateState>(
      'kiểm tra khởi động mất mạng → giữ trạng thái idle im lặng (feedbackSeq = 0)',
      setUp: () {
        when(
          () => repo.checkForUpdate(respectThrottle: true, respectSkip: true, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Err(NetworkFailure()));
      },
      build: makeBloc,
      act: (b) => b.add(const AppUpdateStartupChecked()),
      verify: (b) {
        expect(b.state.status, AppUpdateStatus.idle);
        expect(b.state.failure, isNull);
        expect(b.state.feedbackSeq, 0);
      },
    );

    blocTest<AppUpdateBloc, AppUpdateState>(
      'kiểm tra thủ công báo đã mới nhất (feedbackSeq = 1)',
      setUp: () {
        when(
          () =>
              repo.checkForUpdate(respectThrottle: false, respectSkip: false, cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Success(UpdateCheckResult(currentVersion: currentV, hasUpdate: false)));
      },
      build: makeBloc,
      act: (b) => b.add(const AppUpdateManualChecked()),
      verify: (b) {
        expect(b.state.status, AppUpdateStatus.upToDate);
        expect(b.state.feedbackSeq, 1);
      },
    );

    blocTest<AppUpdateBloc, AppUpdateState>(
      'Android tải APK thành công → gọi installApk',
      setUp: () {
        when(
          () => repo.downloadApk(
            newRelease,
            onProgress: any(named: 'onProgress'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) async {
          final onProgress = inv.namedArguments[#onProgress] as void Function(double);
          onProgress(0.5);
          onProgress(1.0);
          return const Success('/cache/updates/hoa_nang_v0.2.0.apk');
        });
        when(() => repo.installApk('/cache/updates/hoa_nang_v0.2.0.apk')).thenAnswer((_) async => const Success(null));
      },
      build: () => makeBloc(android: true),
      seed: () => const AppUpdateState(
        status: AppUpdateStatus.available,
        currentVersion: currentV,
        release: newRelease,
        supportsDirectApkInstall: true,
      ),
      act: (b) => b.add(const AppUpdateDownloadRequested()),
      verify: (b) {
        verify(() => repo.installApk('/cache/updates/hoa_nang_v0.2.0.apk')).called(1);
        expect(b.state.status, AppUpdateStatus.available);
        expect(b.state.progress, 1.0);
      },
    );

    blocTest<AppUpdateBloc, AppUpdateState>(
      'iOS không cài APK trực tiếp → mở trang GitHub Releases',
      setUp: () {
        when(() => repo.openReleasePage(newRelease.htmlUrl)).thenAnswer((_) async => const Success(null));
      },
      build: () => makeBloc(android: false),
      seed: () => const AppUpdateState(
        status: AppUpdateStatus.available,
        currentVersion: currentV,
        release: newRelease,
        supportsDirectApkInstall: false,
      ),
      act: (b) => b.add(const AppUpdateDownloadRequested()),
      verify: (_) {
        verify(() => repo.openReleasePage(newRelease.htmlUrl)).called(1);
        verifyNever(() => repo.installApk(any()));
      },
    );
  });

  group('AppUpdateDialog widget', () {
    testWidgets('hiển thị phiên bản, SHA-256 và nút Tải & cài đặt trên Android', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<AppUpdateBloc>(
            create: (_) => makeBloc(android: true)
              ..emit(
                const AppUpdateState(
                  status: AppUpdateStatus.available,
                  currentVersion: currentV,
                  release: newRelease,
                  supportsDirectApkInstall: true,
                ),
              ),
            child: const Scaffold(body: AppUpdateDialog()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Có phiên bản mới'), findsOneWidget);
      expect(find.textContaining('v0.2.0'), findsWidgets);
      expect(find.text('Có xác minh toàn vẹn SHA-256'), findsOneWidget);
      expect(find.text('Tải & cài đặt'), findsOneWidget);
      expect(find.text('Bỏ qua bản này'), findsOneWidget);
    });
  });
}
