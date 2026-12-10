import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/app_update/domain/entities/app_release_info.dart';
import 'package:school_mobile/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:school_mobile/features/app_update/presentation/bloc/app_update_bloc.dart';

const _release = AppReleaseInfo(
  tagName: 'v0.3.0',
  version: '0.3.0',
  releaseNotes: '',
  htmlUrl: 'https://github.com/danhhoa20005/kindexa/releases/tag/v0.3.0',
  apkDownloadUrl: 'https://github.com/danhhoa20005/kindexa/releases/download/v0.3.0/kindexa-v0.3.0.apk',
  apkFileName: 'kindexa-v0.3.0.apk',
  apkSizeBytes: 100,
  apkSha256: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
);

class _ControlledRepository extends AppUpdateRepository {
  final downloads = <Completer<Result<String>>>[];
  final cancellations = <Cancellation?>[];
  final launchedPaths = <String>[];
  int nativeCancelCalls = 0;

  @override
  String get currentVersion => '0.2.5';

  @override
  bool get supportsDirectInstall => true;

  @override
  String? get dismissedVersion => null;

  @override
  DateTime? get lastAutoCheckAt => null;

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async =>
      const Result.success(_release);

  @override
  Future<void> dismissVersion(String version) async {}

  @override
  Future<void> markAutoChecked(DateTime at) async {}

  @override
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) {
    final completion = Completer<Result<String>>();
    downloads.add(completion);
    cancellations.add(cancellation);
    return completion.future;
  }

  @override
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath, {String? expectedSha256}) async {
    launchedPaths.add(filePath);
    return const Result.success(ApkInstallOutcome.launched);
  }

  @override
  Future<void> cancelPendingInstall() async {
    nativeCancelCalls++;
  }
}

Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('SEC-02: duplicate install preserves the accepted download through successful installation', () async {
    final repository = _ControlledRepository();
    final bloc = AppUpdateBloc(repository: repository);
    addTearDown(bloc.close);

    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    expect(repository.downloads, hasLength(1));
    expect(repository.cancellations.single!.isCancelled, isFalse);

    repository.downloads.single.complete(const Result.success('/cache/app_updates/accepted.apk'));
    await _flush();
    expect(repository.launchedPaths, ['/cache/app_updates/accepted.apk']);
    expect(bloc.state.installStatus, AppUpdateInstallStatus.installerLaunched);
  });

  test('SEC-02: duplicate followed by failed download reaches failure and permits an explicit retry', () async {
    final repository = _ControlledRepository();
    final bloc = AppUpdateBloc(repository: repository);
    addTearDown(bloc.close);

    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    repository.downloads.single.complete(const Result.failure(NetworkFailure()));
    await _flush();
    expect(bloc.state.installStatus, AppUpdateInstallStatus.failed);
    expect(repository.launchedPaths, isEmpty);

    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    expect(repository.downloads, hasLength(2));
    repository.downloads.last.complete(const Result.success('/cache/app_updates/retry.apk'));
    await _flush();
    expect(repository.launchedPaths, ['/cache/app_updates/retry.apk']);
  });

  test('SEC-02: cancel then retry owns completion even when old download succeeds late', () async {
    final repository = _ControlledRepository();
    final bloc = AppUpdateBloc(repository: repository);
    addTearDown(bloc.close);

    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    bloc.add(const AppUpdateInstallCancelled());
    await _flush();
    expect(repository.cancellations.first!.isCancelled, isTrue);
    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    expect(repository.downloads, hasLength(2));

    repository.downloads.first.complete(const Result.success('/cache/app_updates/stale.apk'));
    await _flush();
    expect(repository.launchedPaths, isEmpty);
    expect(bloc.state.installStatus, AppUpdateInstallStatus.downloading);
    repository.downloads.last.complete(const Result.success('/cache/app_updates/current.apk'));
    await _flush();
    expect(repository.launchedPaths, ['/cache/app_updates/current.apk']);
    expect(bloc.state.installStatus, AppUpdateInstallStatus.installerLaunched);
  });

  test('SEC-02: logout cancellation never launches a late successful download', () async {
    final repository = _ControlledRepository();
    final bloc = AppUpdateBloc(repository: repository);
    addTearDown(bloc.close);

    bloc.add(const AppUpdateInstallRequested(_release));
    await _flush();
    bloc.add(const AppUpdateInstallCancelled());
    await _flush();
    repository.downloads.single.complete(const Result.success('/cache/app_updates/stale.apk'));
    await _flush();
    expect(repository.launchedPaths, isEmpty);
    expect(bloc.state.installStatus, AppUpdateInstallStatus.cancelled);
  });
}
