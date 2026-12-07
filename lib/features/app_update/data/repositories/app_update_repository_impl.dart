import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/config/app_build_info.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/network/failure_mapper.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/app_release_info.dart';
import '../../domain/repositories/app_update_repository.dart';

/// Triển khai [AppUpdateRepository] truy vấn siêu dữ liệu phát hành qua HTTPS công khai,
/// tải tệp `.apk` chính thức và gọi trình cài đặt hệ thống trên Android cho kênh tự cập nhật nội bộ.
///
/// SECURITY:
/// - Dùng [Dio] độc lập (không gắn `AuthInterceptor`), tuyệt đối không gửi JWT nhà trường ra ngoài.
/// - Mọi bước tải gói `.apk` đều xác thực HTTPS + danh sách trắng tên miền tải tài nguyên chính thức của GitHub,
///   kiểm tra dung lượng tệp và 4 byte đầu `PK\x03\x04` trước khi chuyển cho `FileProvider` cài đặt.
class AppUpdateRepositoryImpl extends AppUpdateRepository {
  AppUpdateRepositoryImpl({
    required PreferencesStorage preferences,
    Dio? dio,
    MethodChannel? installerChannel,
    String? fallbackCacheDirPath,
    bool? isAndroidOverride,
    String currentVersion = defaultAppVersion,
  }) : _prefs = preferences,
       _dio = dio ?? _createReleaseDio(),
       _ownsDio = dio == null,
       _installerChannel = installerChannel ?? const MethodChannel(installerChannelName),
       _fallbackCacheDirPath = fallbackCacheDirPath,
       _isAndroidOverride = isAndroidOverride,
       _currentVersion = AppReleaseInfo.normalizeVersion(currentVersion);

  static const String defaultAppVersion = AppBuildInfo.appVersion;
  static const String installerChannelName = 'vn.hoanang.school/app_installer';
  static const String latestReleaseEndpoint =
      'https://api.github.com/repos/danhhoa20005/hoa-nang-mobile/releases/latest';
  static const Duration _metadataTimeout = Duration(seconds: 8);
  static const Duration _apkReceiveTimeout = Duration(minutes: 4);
  static const int _maxRedirectHops = 4;

  static const Set<String> _allowedDownloadHosts = {
    'github.com',
    'objects.githubusercontent.com',
    'release-assets.githubusercontent.com',
    'github-releases.githubusercontent.com',
  };

  final PreferencesStorage _prefs;
  final Dio _dio;
  final bool _ownsDio;
  final MethodChannel _installerChannel;
  final String? _fallbackCacheDirPath;
  final bool? _isAndroidOverride;
  final String _currentVersion;

  static Dio _createReleaseDio() {
    return Dio(
      BaseOptions(
        connectTimeout: _metadataTimeout,
        receiveTimeout: _metadataTimeout,
        sendTimeout: _metadataTimeout,
        responseType: ResponseType.json,
        followRedirects: false,
        headers: const {'Accept': 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28'},
      ),
    );
  }

  void dispose() {
    if (_ownsDio) {
      _dio.close(force: true);
    }
  }

  @override
  bool get supportsDirectInstall => _isAndroidOverride ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  @override
  String get currentVersion => _currentVersion;

  @override
  String? get dismissedVersion => _prefs.dismissedUpdateVersion;

  @override
  DateTime? get lastAutoCheckAt => _prefs.lastUpdateAutoCheckAt;

  @override
  Future<void> dismissVersion(String version) async {
    final normalized = AppReleaseInfo.normalizeVersion(version);
    try {
      await _prefs.setDismissedUpdateVersion(normalized);
    } on Object catch (e, st) {
      RedactedLogger.log('Failed to persist dismissed update version', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> markAutoChecked(DateTime at) async {
    try {
      await _prefs.setLastUpdateAutoCheckAt(at);
    } on Object catch (e, st) {
      RedactedLogger.log('Failed to persist lastAutoCheckAt', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async {
    if (cancellation != null && cancellation.isCancelled) {
      return const Result.failure(CancelledFailure());
    }
    final cancelToken = _bindCancelToken(cancellation);
    try {
      final response = await _dio.get<Object?>(
        latestReleaseEndpoint,
        cancelToken: cancelToken,
        options: Options(headers: const {'Accept': 'application/vnd.github+json'}),
      );
      return _parseReleasePayload(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return const Result.success(null);
      }
      return Result.failure(mapDioException(e));
    } on FormatException {
      return const Result.failure(MalformedResponseFailure());
    }
  }

  @override
  Future<Result<String>> downloadReleaseApk(
    AppReleaseInfo release, {
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async {
    final rawUrl = release.apkDownloadUrl?.trim() ?? '';
    if (!supportsDirectInstall || !AppReleaseInfo.isValidOfficialApkDownloadUrl(rawUrl)) {
      return const Result.failure(ValidationFailure(code: 'INVALID_APK_URL'));
    }
    if (cancellation?.isCancelled ?? false) {
      return const Result.failure(CancelledFailure());
    }

    final dir = await _resolveUpdateCacheDirectory();
    final safeVersion = AppReleaseInfo.normalizeVersion(release.version).replaceAll(RegExp(r'[^0-9A-Za-z._-]'), '_');
    final targetFile = File('${dir.path}/hoa-nang-mobile-v$safeVersion.apk');
    if (await _isUsableCachedApk(targetFile, release.apkSizeBytes)) {
      final size = await targetFile.length();
      onProgress?.call(size, size);
      return Result.success(targetFile.path);
    }

    await _pruneOldUpdateFiles(dir, keepName: targetFile.uri.pathSegments.last);
    final partFile = File('${targetFile.path}.part');
    final cancelToken = _bindCancelToken(cancellation);

    try {
      final streamResponse = await _openAllowlistedApkStream(rawUrl, cancelToken);
      final body = streamResponse.data;
      if (body == null) {
        return const Result.failure(MalformedResponseFailure());
      }
      final headerTotal = int.tryParse(streamResponse.headers.value(Headers.contentLengthHeader) ?? '') ?? -1;
      final expectedTotal = (release.apkSizeBytes != null && release.apkSizeBytes! > 0)
          ? release.apkSizeBytes!
          : headerTotal;
      await _writeVerifiedStreamToFile(
        stream: body.stream,
        partFile: partFile,
        expectedTotal: expectedTotal,
        onProgress: onProgress,
        cancellation: cancellation,
      );
      await partFile.rename(targetFile.path);
      return Result.success(targetFile.path);
    } on DioException catch (e) {
      await _deleteQuietly(partFile);
      return Result.failure(mapDioException(e));
    } on AppException catch (e) {
      await _deleteQuietly(partFile);
      return Result.failure(e.failure);
    } on Object catch (e, st) {
      await _deleteQuietly(partFile);
      RedactedLogger.log('APK download failed', name: 'app_update', error: e, stackTrace: st);
      return const Result.failure(NetworkFailure());
    }
  }

  @override
  Future<Result<ApkInstallOutcome>> launchApkInstaller(String filePath) async {
    if (!supportsDirectInstall || filePath.trim().isEmpty) {
      return const Result.failure(ModuleUnavailableFailure());
    }
    try {
      final status = await _installerChannel.invokeMethod<String>('installApk', <String, Object?>{
        'filePath': filePath.trim(),
      });
      return switch (status) {
        'launched' => const Result.success(ApkInstallOutcome.launched),
        'permission_required' => const Result.success(ApkInstallOutcome.permissionRequired),
        _ => const Result.failure(UnknownFailure(code: 'INSTALLER_UNAVAILABLE')),
      };
    } on MissingPluginException {
      return const Result.failure(ModuleUnavailableFailure());
    } on PlatformException catch (e, st) {
      RedactedLogger.log('Native APK installer error: ${e.code}', name: 'app_update', error: e, stackTrace: st);
      return Result.failure(UnknownFailure(code: e.code.isEmpty ? 'INSTALL_FAILED' : e.code));
    }
  }

  static CancelToken _bindCancelToken(Cancellation? cancellation) {
    final cancelToken = CancelToken();
    if (cancellation != null) {
      unawaited(
        cancellation.whenCancelled.then((_) {
          if (!cancelToken.isCancelled) cancelToken.cancel('cancelled');
        }),
      );
    }
    return cancelToken;
  }

  Future<Response<ResponseBody>> _openAllowlistedApkStream(String initialUrl, CancelToken cancelToken) async {
    var currentUri = Uri.parse(initialUrl);
    for (var hop = 0; hop <= _maxRedirectHops; hop++) {
      if (currentUri.scheme != 'https' || !_allowedDownloadHosts.contains(currentUri.host.toLowerCase())) {
        throw const AppException(MalformedResponseFailure());
      }
      final response = await _dio.getUri<ResponseBody>(
        currentUri,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          followRedirects: false,
          receiveTimeout: _apkReceiveTimeout,
          headers: const {'Accept': 'application/octet-stream'},
          validateStatus: (code) => code != null && ((code >= 200 && code < 300) || (code >= 301 && code <= 308)),
        ),
      );
      final status = response.statusCode ?? 0;
      if (status >= 200 && status < 300) return response;
      final location = response.headers.value('location')?.trim() ?? '';
      if (location.isEmpty) throw const AppException(MalformedResponseFailure());
      currentUri = currentUri.resolve(location);
    }
    throw const AppException(MalformedResponseFailure());
  }

  Future<void> _writeVerifiedStreamToFile({
    required Stream<Uint8List> stream,
    required File partFile,
    required int expectedTotal,
    ApkDownloadProgressCallback? onProgress,
    Cancellation? cancellation,
  }) async {
    await _deleteQuietly(partFile);
    await partFile.parent.create(recursive: true);
    final sink = partFile.openWrite();
    var received = 0;
    final headerBytes = <int>[];
    try {
      await for (final chunk in stream) {
        if (cancellation?.isCancelled ?? false) throw const AppException(CancelledFailure());
        if (headerBytes.length < 4) {
          final needed = 4 - headerBytes.length;
          headerBytes.addAll(chunk.take(needed));
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress?.call(received, expectedTotal);
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    final validZipMagic =
        headerBytes.length == 4 &&
        headerBytes[0] == 0x50 &&
        headerBytes[1] == 0x4B &&
        headerBytes[2] == 0x03 &&
        headerBytes[3] == 0x04;
    if (!validZipMagic || received <= 0 || (expectedTotal > 0 && received != expectedTotal)) {
      throw const AppException(MalformedResponseFailure());
    }
  }

  Future<Directory> _resolveUpdateCacheDirectory() async {
    final overridePath = _fallbackCacheDirPath;
    if (overridePath != null && overridePath.isNotEmpty) {
      final dir = Directory(overridePath);
      await dir.create(recursive: true);
      return dir;
    }
    try {
      final nativePath = await _installerChannel.invokeMethod<String>('getUpdateCacheDir');
      if (nativePath != null && nativePath.trim().isNotEmpty) {
        final dir = Directory(nativePath.trim());
        await dir.create(recursive: true);
        return dir;
      }
    } on Object {
      // Fallback sang thư mục tạm cục bộ trong môi trường test.
    }
    final fallback = Directory('${Directory.systemTemp.path}/hoanang_app_updates');
    await fallback.create(recursive: true);
    return fallback;
  }

  static Future<bool> _isUsableCachedApk(File file, int? expectedBytes) async {
    if (!file.existsSync()) return false;
    final length = await file.length();
    if (length < 4 || (expectedBytes != null && expectedBytes > 0 && length != expectedBytes)) {
      return false;
    }
    final head = await file.openRead(0, 4).fold<List<int>>(<int>[], (acc, b) => acc..addAll(b));
    return head.length == 4 && head[0] == 0x50 && head[1] == 0x4B && head[2] == 0x03 && head[3] == 0x04;
  }

  static Future<void> _pruneOldUpdateFiles(Directory dir, {required String keepName}) async {
    if (!dir.existsSync()) return;
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is File && entity.uri.pathSegments.last != keepName) {
        await _deleteQuietly(entity);
      }
    }
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (file.existsSync()) await file.delete();
    } on Object {
      // Bỏ qua lỗi xóa tệp tạm.
    }
  }

  Result<AppReleaseInfo?> _parseReleasePayload(Object? data) {
    if (data is! Map) {
      return const Result.failure(MalformedResponseFailure());
    }
    if (data['draft'] == true || data['prerelease'] == true) {
      return const Result.success(null);
    }
    final rawTag = data['tag_name'];
    final rawUrl = data['html_url'];
    if (rawTag is! String || rawTag.trim().isEmpty || rawUrl is! String) {
      return const Result.failure(MalformedResponseFailure());
    }

    final htmlUrl = rawUrl.trim();
    if (!AppReleaseInfo.isValidOfficialReleaseUrl(htmlUrl)) {
      return const Result.failure(MalformedResponseFailure());
    }

    final tagName = rawTag.trim();
    final version = AppReleaseInfo.normalizeVersion(tagName);
    if (AppReleaseInfo.compareSemver(version, _currentVersion) == null) {
      return const Result.failure(MalformedResponseFailure());
    }

    final rawBody = data['body'];
    final releaseNotes = rawBody is String ? rawBody.trim() : '';
    final rawPublished = data['published_at'];
    final publishedAt = rawPublished is String ? DateTime.tryParse(rawPublished) : null;
    final apkAsset = _extractVerifiedApkAsset(data['assets']);

    return Result.success(
      AppReleaseInfo(
        tagName: tagName,
        version: version,
        releaseNotes: releaseNotes,
        htmlUrl: htmlUrl,
        publishedAt: publishedAt,
        apkDownloadUrl: apkAsset?.url,
        apkFileName: apkAsset?.name,
        apkSizeBytes: apkAsset?.size,
      ),
    );
  }

  static ({String url, String name, int? size})? _extractVerifiedApkAsset(Object? rawAssets) {
    if (rawAssets is! List) return null;
    for (final item in rawAssets) {
      if (item is! Map) continue;
      final rawUrl = item['browser_download_url'];
      final rawName = item['name'];
      if (rawUrl is! String || !AppReleaseInfo.isValidOfficialApkDownloadUrl(rawUrl)) continue;
      final name = rawName is String && rawName.trim().isNotEmpty ? rawName.trim() : 'hoa-nang-mobile.apk';
      if (!name.toLowerCase().endsWith('.apk')) continue;
      final rawSize = item['size'];
      final size = rawSize is int && rawSize > 0 ? rawSize : null;
      return (url: rawUrl.trim(), name: name, size: size);
    }
    return null;
  }
}
