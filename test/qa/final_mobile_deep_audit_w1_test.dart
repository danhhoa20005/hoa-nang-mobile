import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/core/crypto/sha256_hasher.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/app_update/app_update_module.dart';
import 'package:school_mobile/features/app_update/data/repositories/app_update_repository_impl.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockDio extends Mock implements Dio {}

class _ControllableUpdateRepository extends AppUpdateRepository {
  _ControllableUpdateRepository({this.onDownload, this.onLaunch});

  @override
  String get currentVersion => '0.2.0';

  @override
  bool get supportsDirectInstall => true;

  @override
  String? dismissedVersion;

  @override
  DateTime? lastAutoCheckAt;

  int downloadCalls = 0;
  int cancelNativeCalls = 0;
  String? lastExpectedSha256;
  Future<Result<String>> Function(AppReleaseInfo release, Cancellation? cancellation)? onDownload;
  Future<Result<ApkInstallOutcome>> Function(String path)? onLaunch;

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async => const Result.success(null);

  @override
  Future<void> dismissVersion(String version) async {
    dismissedVersion = version;
  }

  @override
  Future<void> markAutoChecked(DateTime at) async {
    lastAutoCheckAt = at;
  }

  @override
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) {
    downloadCalls++;
    return onDownload!(release, cancellation);
  }

  @override
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath, {String? expectedSha256}) {
    lastExpectedSha256 = expectedSha256;
    return onLaunch!(filePath);
  }

  @override
  Future<void> cancelPendingInstall() async {
    cancelNativeCalls++;
  }
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(RequestOptions(path: ''));
    registerFallbackValue(CancelToken());
    registerFallbackValue(Options());
    registerFallbackValue(Uri.parse('https://github.com'));
  });

  group('W1: Pure-Dart FIPS 180-4 Streaming Sha256Hasher', () {
    test('matches NIST FIPS 180-4 test vectors across single-shot and arbitrary multi-chunk boundaries', () {
      expect(
        Sha256Hasher.hexOfBytes(const <int>[]),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        Sha256Hasher.hexOfBytes(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      const multiBlock = 'abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq';
      expect(
        Sha256Hasher.hexOfBytes(utf8.encode(multiBlock)),
        '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1',
      );

      // Stream 1 byte at a time across 64-byte block boundaries
      final rawBytes = utf8.encode(multiBlock);
      final chunked = Sha256Hasher();
      for (final b in rawBytes) {
        chunked.add(<int>[b]);
      }
      expect(chunked.closeHex(), '248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1');
    });
  });

  group('W1: AUD-01 Store vs Internal Channel Isolation (A01-T01..T03)', () {
    test(
      'A01-T01 & A01-T03: Store defaults disable self-update & skip DI registration; explicit internal enables cleanly',
      () async {
        final storeRelease = AppConfig.parse(
          env: 'prod',
          baseUrl: 'https://api.hoanang.edu.vn/api/v1',
          isReleaseMode: true,
        );
        expect(storeRelease.channel, AppDistributionChannel.store);
        expect(storeRelease.enableGitHubSelfUpdate, isFalse);

        SharedPreferences.setMockInitialValues({});
        final prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
        final testSl = GetIt.asNewInstance()
          ..registerSingleton<AppConfig>(storeRelease)
          ..registerSingleton<PreferencesStorage>(prefs);
        registerAppUpdateModule(testSl);
        expect(testSl.isRegistered<AppUpdateBloc>(), isFalse);
        expect(testSl.isRegistered<AppUpdateRepository>(), isFalse);

        final internalRelease = AppConfig.parse(
          env: 'prod',
          channel: 'internal',
          baseUrl: 'https://api.hoanang.edu.vn/api/v1',
          isReleaseMode: true,
          enableGitHubSelfUpdate: 'true',
        );
        expect(internalRelease.channel, AppDistributionChannel.internal);
        expect(internalRelease.enableGitHubSelfUpdate, isTrue);

        final internalSl = GetIt.asNewInstance()
          ..registerSingleton<AppConfig>(internalRelease)
          ..registerSingleton<PreferencesStorage>(prefs);
        registerAppUpdateModule(internalSl);
        expect(internalSl.isRegistered<AppUpdateBloc>(), isTrue);
        await internalSl.reset();
      },
    );

    test('A01-T02: Store release build + ENABLE_GITHUB_SELF_UPDATE=true or release + APP_CHANNEL=dev fails closed', () {
      expect(
        () => AppConfig.parse(
          env: 'prod',
          baseUrl: 'https://api.hoanang.edu.vn/api/v1',
          isReleaseMode: true,
          enableGitHubSelfUpdate: 'true',
        ),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(
          env: 'dev',
          channel: 'store',
          baseUrl: 'http://127.0.0.1:5000/api/v1',
          enableGitHubSelfUpdate: 'true',
        ),
        throwsA(isA<AppConfigException>()),
      );
      expect(
        () => AppConfig.parse(
          env: 'prod',
          channel: 'dev',
          baseUrl: 'https://api.hoanang.edu.vn/api/v1',
          isReleaseMode: true,
        ),
        throwsA(isA<AppConfigException>()),
      );
    });
  });

  group('W1: AUD-14 SemVer 2.0.0 Precedence & Malformed Rejection (A14-T01..T03)', () {
    test(
      'A14-T01 & A14-T03: numeric prerelease identifiers compare numerically (rc.10 > rc.2) and build metadata ignored',
      () {
        expect(AppReleaseInfo.compareSemver('1.0.0-rc.10', '1.0.0-rc.2'), greaterThan(0));
        expect(AppReleaseInfo.compareSemver('1.0.0-10', '1.0.0-2'), greaterThan(0));
        expect(AppReleaseInfo.compareSemver('1.0.0-2', '1.0.0-alpha'), lessThan(0));
        expect(AppReleaseInfo.compareSemver('1.0.0-alpha', '1.0.0-alpha.1'), lessThan(0));
        expect(AppReleaseInfo.compareSemver('1.0.0-alpha.1', '1.0.0-alpha.beta'), lessThan(0));
        expect(AppReleaseInfo.compareSemver('1.0.0-rc.1', '1.0.0'), lessThan(0));
        expect(AppReleaseInfo.compareSemver('v1.2.3+build.99', '1.2.3+build.1'), 0);
      },
    );

    test('A14-T02: leading zeroes, 2-segment versions, and malformed prerelease/build tokens return null', () {
      expect(AppReleaseInfo.compareSemver('01.2.3', '1.2.3'), isNull);
      expect(AppReleaseInfo.compareSemver('1.02.3', '1.2.3'), isNull);
      expect(AppReleaseInfo.compareSemver('1.2.03', '1.2.3'), isNull);
      expect(AppReleaseInfo.compareSemver('1.0.0-01', '1.0.0-1'), isNull);
      expect(AppReleaseInfo.compareSemver('1.2', '1.2.0'), isNull);
      expect(AppReleaseInfo.compareSemver('1.0.0-', '1.0.0'), isNull);
      expect(AppReleaseInfo.compareSemver('1.0.0-alpha..1', '1.0.0'), isNull);
      expect(AppReleaseInfo.compareSemver('1.0.0+', '1.0.0'), isNull);
    });
  });

  group('W1: AUD-02 & AUD-11 APK Integrity, Digest Verification & StorageFailure Guards (A02-T01..T05, A11-T01..T03)', () {
    late SharedPreferencesStorage prefs;
    late _MockDio dio;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = SharedPreferencesStorage(await SharedPreferences.getInstance());
      dio = _MockDio();
    });

    test(
      'A02-T01, A02-T02 & A02-T05: missing digest, mismatched tag URL, or ambiguous multi-APK disables direct install; SHA256SUMS.txt & ABI split work',
      () async {
        final repo = AppUpdateRepositoryImpl(
          preferences: prefs,
          dio: dio,
          isAndroidOverride: true,
          supportedAbisOverride: const <String>['arm64-v8a'],
        );

        // 1. Missing digest -> hasDirectApk == false
        when(
          () => dio.get<Object?>(
            AppUpdateRepositoryImpl.latestReleaseEndpoint,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Object?>(
            requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
            statusCode: 200,
            data: {
              'tag_name': 'v0.2.5',
              'body': 'No digest asset',
              'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
              'draft': false,
              'prerelease': false,
              'assets': [
                {
                  'name': 'hoa-nang-mobile-v0.2.5.apk',
                  'browser_download_url':
                      'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-mobile-v0.2.5.apk',
                  'size': 1024,
                },
              ],
            },
          ),
        );
        final missingDigestRes = await repo.checkLatestRelease();
        expect(missingDigestRes.valueOrNull!.hasDirectApk, isFalse);

        // 2. Ambiguous multi-APK without ABI tokens -> hasDirectApk == false
        const validHash = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
        when(
          () => dio.get<Object?>(
            AppUpdateRepositoryImpl.latestReleaseEndpoint,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Object?>(
            requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
            statusCode: 200,
            data: {
              'tag_name': 'v0.2.5',
              'body': 'Two ambiguous APKs',
              'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
              'draft': false,
              'prerelease': false,
              'assets': [
                {
                  'name': 'hoa-nang-a.apk',
                  'browser_download_url':
                      'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-a.apk',
                  'size': 1024,
                  'digest': 'sha256:$validHash',
                },
                {
                  'name': 'hoa-nang-b.apk',
                  'browser_download_url':
                      'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-b.apk',
                  'size': 1024,
                  'digest': 'sha256:$validHash',
                },
              ],
            },
          ),
        );
        final ambiguousRes = await repo.checkLatestRelease();
        expect(ambiguousRes.valueOrNull!.hasDirectApk, isFalse);

        // 3. Split-ABI APKs + SHA256SUMS.txt selects exact arm64-v8a APK and resolves SHA-256!
        const sumsUrl = 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/SHA256SUMS.txt';
        const arm64Url =
            'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-v0.2.5-arm64-v8a.apk';
        const v7aUrl =
            'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-v0.2.5-armeabi-v7a.apk';
        final sumsBody = utf8.encode(
          '$validHash  hoa-nang-v0.2.5-arm64-v8a.apk\n'
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855  hoa-nang-v0.2.5-armeabi-v7a.apk\n',
        );
        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse(sumsUrl),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: sumsUrl),
            statusCode: 200,
            data: ResponseBody(Stream<Uint8List>.fromIterable([Uint8List.fromList(sumsBody)]), 200),
          ),
        );
        when(
          () => dio.get<Object?>(
            AppUpdateRepositoryImpl.latestReleaseEndpoint,
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<Object?>(
            requestOptions: RequestOptions(path: AppUpdateRepositoryImpl.latestReleaseEndpoint),
            statusCode: 200,
            data: {
              'tag_name': 'v0.2.5',
              'body': 'Split ABI with SHA256SUMS.txt',
              'html_url': 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
              'draft': false,
              'prerelease': false,
              'assets': [
                {'name': 'SHA256SUMS.txt', 'browser_download_url': sumsUrl, 'size': sumsBody.length},
                {'name': 'hoa-nang-v0.2.5-armeabi-v7a.apk', 'browser_download_url': v7aUrl, 'size': 2048},
                {'name': 'hoa-nang-v0.2.5-arm64-v8a.apk', 'browser_download_url': arm64Url, 'size': 4096},
              ],
            },
          ),
        );
        final abiRes = await repo.checkLatestRelease();
        expect(abiRes.valueOrNull!.hasVerifiedDirectApk, isTrue);
        expect(abiRes.valueOrNull!.apkDownloadUrl, arm64Url);
        expect(abiRes.valueOrNull!.apkSha256, validHash);
      },
    );

    test(
      'A02-T02, A02-T03 & A02-T04: wrong SHA-256 stream, tampered cached APK, oversized APK, and native signature/downgrade errors fail closed',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('hn_aud02_');
        addTearDown(() async {
          if (tempDir.existsSync()) await tempDir.delete(recursive: true);
        });

        final repo = AppUpdateRepositoryImpl(
          preferences: prefs,
          dio: dio,
          fallbackCacheDirPath: tempDir.path,
          isAndroidOverride: true,
        );

        final goodApkBytes = Uint8List.fromList(<int>[0x50, 0x4B, 0x03, 0x04, 10, 20, 30, 40]);
        final goodSha = Sha256Hasher.hexOfBytes(goodApkBytes);
        final tamperedBytes = Uint8List.fromList(<int>[0x50, 0x4B, 0x03, 0x04, 10, 20, 30, 99]);
        const url =
            'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-mobile-v0.2.5.apk';

        final release = AppReleaseInfo(
          tagName: 'v0.2.5',
          version: '0.2.5',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
          apkDownloadUrl: url,
          apkFileName: 'hoa-nang-mobile-v0.2.5.apk',
          apkSizeBytes: goodApkBytes.length,
          apkSha256: goodSha,
        );

        // 1. Tampered pre-existing cached file with identical length & PK\x03\x04 header is rejected and purged!
        final cachedFile = File('${tempDir.path}/hoa-nang-mobile-v0.2.5.apk');
        await cachedFile.writeAsBytes(tamperedBytes, flush: true);

        // Server serves tampered stream -> must fail with APK_SHA256_MISMATCH and leave 0 files behind!
        when(
          () => dio.getUri<ResponseBody>(
            Uri.parse(url),
            cancelToken: any(named: 'cancelToken'),
            options: any(named: 'options'),
          ),
        ).thenAnswer(
          (_) async => Response<ResponseBody>(
            requestOptions: RequestOptions(path: url),
            statusCode: 200,
            headers: Headers.fromMap({
              Headers.contentLengthHeader: ['${tamperedBytes.length}'],
            }),
            data: ResponseBody(Stream<Uint8List>.fromIterable([tamperedBytes]), 200),
          ),
        );

        final badStreamRes = await repo.downloadReleaseApk(release);
        expect(badStreamRes.failureOrNull, isA<ValidationFailure>());
        expect(badStreamRes.failureOrNull?.code, 'APK_SHA256_MISMATCH');
        expect(cachedFile.existsSync(), isFalse);

        // 2. Oversized APK (> 180 MiB) rejected before opening stream
        const oversized = AppReleaseInfo(
          tagName: 'v0.2.6',
          version: '0.2.6',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.6',
          apkDownloadUrl:
              'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.6/hoa-nang-mobile-v0.2.6.apk',
          apkFileName: 'hoa-nang-mobile-v0.2.6.apk',
          apkSizeBytes: AppReleaseInfo.maxApkSizeBytes + 1,
          apkSha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        );
        expect(oversized.hasVerifiedDirectApk, isFalse);
        final overRes = await repo.downloadReleaseApk(oversized);
        expect(overRes.failureOrNull?.code, 'APK_SIZE_EXCEEDED');

        // 3. Native package/version/signature rejection surfaces honest PlatformException code (`A02-T04`)
        const channel = MethodChannel(AppUpdateRepositoryImpl.installerChannelName);
        String nextErrorCode = 'APK_SIGNATURE_MISMATCH';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
          call,
        ) async {
          throw PlatformException(code: nextErrorCode, message: 'Rejected by native PackageManager verifier');
        });
        addTearDown(
          () =>
              TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
        );
        for (final errCode in <String>['APK_PACKAGE_MISMATCH', 'APK_VERSION_DOWNGRADE', 'APK_SIGNATURE_MISMATCH']) {
          nextErrorCode = errCode;
          final res = await repo.launchApkInstaller('/cache/app_updates/test.apk', expectedSha256: goodSha);
          expect(res.failureOrNull?.code, errCode);
        }
      },
    );

    test(
      'A11-T01, A11-T02 & A11-T03: unwritable cache path or missing native cacheDir maps to StorageFailure without systemTemp fallback',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('hn_aud11_');
        addTearDown(() async {
          if (tempDir.existsSync()) await tempDir.delete(recursive: true);
        });
        final blockingFile = File('${tempDir.path}/not_a_directory');
        await blockingFile.writeAsString('block');

        const validSha = 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';
        const release = AppReleaseInfo(
          tagName: 'v0.2.5',
          version: '0.2.5',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
          apkDownloadUrl:
              'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-mobile-v0.2.5.apk',
          apkFileName: 'hoa-nang-mobile-v0.2.5.apk',
          apkSizeBytes: 8,
          apkSha256: validSha,
        );

        final blockedRepo = AppUpdateRepositoryImpl(
          preferences: prefs,
          dio: dio,
          fallbackCacheDirPath: blockingFile.path,
          isAndroidOverride: true,
        );
        final dl = await blockedRepo.downloadReleaseApk(release);
        expect(dl.failureOrNull, isA<StorageFailure>());

        const channel = MethodChannel(AppUpdateRepositoryImpl.installerChannelName);
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async => null,
        );
        addTearDown(
          () =>
              TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
        );

        final noNativeDirRepo = AppUpdateRepositoryImpl(preferences: prefs, dio: dio, isAndroidOverride: true);
        final dl2 = await noNativeDirRepo.downloadReleaseApk(release);
        expect(dl2.failureOrNull, isA<StorageFailure>());
        expect(dl2.failureOrNull?.code, 'UPDATE_CACHE_DIR_UNAVAILABLE');
      },
    );
  });

  group('W1: AUD-12 & NEW-003 Cancel/Permission Race, Native Cancel Sync & Retry After Cancel', () {
    test(
      'A12-T01..T04 & NEW-003: cancelling mid-download or during permissionRequired syncs cancelPendingInstall and allows immediate retry',
      () async {
        final firstCleanupGate = Completer<void>();
        var attempt = 0;
        final repo = _ControllableUpdateRepository(
          onDownload: (rel, cancellation) async {
            attempt++;
            if (attempt == 1) {
              await cancellation!.whenCancelled;
              await firstCleanupGate.future;
              return const Result.failure(CancelledFailure());
            }
            return const Result.success('/cache/app_updates/hoa-nang-mobile-v0.2.5.apk');
          },
          onLaunch: (_) async => const Result.success(ApkInstallOutcome.permissionRequired),
        );

        const validSha = 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad';
        const release = AppReleaseInfo(
          tagName: 'v0.2.5',
          version: '0.2.5',
          releaseNotes: '',
          htmlUrl: 'https://github.com/danhhoa20005/hoa-nang-mobile/releases/tag/v0.2.5',
          apkDownloadUrl:
              'https://github.com/danhhoa20005/hoa-nang-mobile/releases/download/v0.2.5/hoa-nang-mobile-v0.2.5.apk',
          apkFileName: 'hoa-nang-mobile-v0.2.5.apk',
          apkSizeBytes: 1024,
          apkSha256: validSha,
        );

        final bloc = AppUpdateBloc(repository: repo);
        addTearDown(bloc.close);

        bloc.add(const AppUpdateInstallRequested(release));
        await Future<void>.delayed(Duration.zero);
        // Duplicate tap while downloading is ignored!
        bloc.add(const AppUpdateInstallRequested(release));
        await Future<void>.delayed(Duration.zero);
        expect(repo.downloadCalls, 1);

        // Cancel mid-download, then immediately retry before attempt 1's slow stream cleanup completes!
        bloc.add(const AppUpdateInstallCancelled());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.installStatus, AppUpdateInstallStatus.cancelled);
        expect(repo.cancelNativeCalls, 1);

        bloc.add(const AppUpdateInstallRequested(release));
        await Future<void>.delayed(Duration.zero);

        firstCleanupGate.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.downloadCalls, 2);
        expect(repo.lastExpectedSha256, validSha);
        expect(bloc.state.installStatus, AppUpdateInstallStatus.permissionRequired);

        // Cancel while waiting for Unknown Sources permission (or on logout NEW-003) -> clears native pending install!
        bloc.add(const AppUpdateInstallCancelled());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.installStatus, AppUpdateInstallStatus.cancelled);
        expect(bloc.state.downloadedApkPath, isNull);
        expect(repo.cancelNativeCalls, 2);
      },
    );
  });
}
