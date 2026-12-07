import 'dart:async';

import 'package:dio/dio.dart';

import '../../../../core/config/app_build_info.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/logging/redacted_logger.dart';
import '../../../../core/network/failure_mapper.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/app_release_info.dart';
import '../../domain/repositories/app_update_repository.dart';

/// Triển khai [AppUpdateRepository] truy vấn siêu dữ liệu phát hành qua HTTPS công khai.
///
/// SECURITY (FR-020):
/// - Dùng [Dio] độc lập (không gắn `AuthInterceptor`), tuyệt đối không gửi JWT nhà trường ra ngoài.
/// - Chỉ đọc siêu dữ liệu văn bản (`tag_name`, `body`, `html_url`, `published_at`); bỏ qua hoàn toàn
///   danh sách `assets` nhị phân, không tải APK/IPA và không yêu cầu `REQUEST_INSTALL_PACKAGES`.
/// - Xác thực nghiêm ngặt `html_url` phải bắt đầu bằng `https://github.com/danhhoa20005/hoa-nang-mobile/`.
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl({
    required PreferencesStorage preferences,
    Dio? dio,
    String currentVersion = defaultAppVersion,
  }) : _prefs = preferences,
       _dio = dio ?? _createReleaseDio(),
       _ownsDio = dio == null,
       _currentVersion = AppReleaseInfo.normalizeVersion(currentVersion);

  static const String defaultAppVersion = AppBuildInfo.appVersion;
  static const String latestReleaseEndpoint =
      'https://api.github.com/repos/danhhoa20005/hoa-nang-mobile/releases/latest';
  static const Duration _networkTimeout = Duration(seconds: 8);

  final PreferencesStorage _prefs;
  final Dio _dio;
  final bool _ownsDio;
  final String _currentVersion;

  static Dio _createReleaseDio() {
    return Dio(
      BaseOptions(
        connectTimeout: _networkTimeout,
        receiveTimeout: _networkTimeout,
        sendTimeout: _networkTimeout,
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
    } catch (e, st) {
      RedactedLogger.log('Failed to persist dismissed update version', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<void> markAutoChecked(DateTime at) async {
    try {
      await _prefs.setLastUpdateAutoCheckAt(at);
    } catch (e, st) {
      RedactedLogger.log('Failed to persist lastAutoCheckAt', name: 'app_update', error: e, stackTrace: st);
    }
  }

  @override
  Future<Result<AppReleaseInfo?>> checkLatestRelease({Cancellation? cancellation}) async {
    if (cancellation != null && cancellation.isCancelled) {
      return const Result.failure(CancelledFailure());
    }
    final cancelToken = CancelToken();
    if (cancellation != null) {
      unawaited(
        cancellation.whenCancelled.then((_) {
          if (!cancelToken.isCancelled) cancelToken.cancel('cancelled');
        }),
      );
    }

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

    return Result.success(
      AppReleaseInfo(
        tagName: tagName,
        version: version,
        releaseNotes: releaseNotes,
        htmlUrl: htmlUrl,
        publishedAt: publishedAt,
      ),
    );
  }
}
