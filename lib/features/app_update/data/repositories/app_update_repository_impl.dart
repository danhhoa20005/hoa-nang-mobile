import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../domain/entities/app_update_entities.dart';
import '../../domain/repositories/app_update_repository.dart';
import '../mappers/github_release_mapper.dart';

/// Triển khai kiểm tra & tải cập nhật qua GitHub Releases.
///
/// SECURITY:
/// - Dùng một [Dio] hoàn toàn độc lập, KHÔNG gắn JWT trường học (`Authorization`).
/// - Chỉ cho phép tải từ các host GitHub HTTPS tin cậy ([AppUpdateUrlGuard]).
/// - Kiểm tra SHA-256 (nếu bản phát hành đính kèm) trước khi mở trình cài đặt APK.
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  AppUpdateRepositoryImpl({
    required String githubRepo,
    required AppUpdatePlatform platform,
    required PreferencesStorage preferences,
    required NetworkInfo networkInfo,
    Dio? httpClient,
    DateTime Function()? clock,
  }) : _githubRepo = githubRepo.trim(),
       _platform = platform,
       _prefs = preferences,
       _networkInfo = networkInfo,
       _clock = clock ?? DateTime.now,
       _dio =
           httpClient ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 10),
               receiveTimeout: const Duration(seconds: 15),
               headers: const {'Accept': 'application/vnd.github+json', 'User-Agent': 'HoaNangSchoolMobile'},
               followRedirects: true,
               maxRedirects: 5,
             ),
           );

  /// Khoảng giãn tối thiểu giữa 2 lần tự động kiểm tra khi mở app (tránh gọi dồn dập).
  static const Duration autoCheckInterval = Duration(hours: 6);

  final String _githubRepo;
  final AppUpdatePlatform _platform;
  final PreferencesStorage _prefs;
  final NetworkInfo _networkInfo;
  final DateTime Function() _clock;
  final Dio _dio;

  @override
  bool get isConfigured => _githubRepo.isNotEmpty;

  @override
  bool get supportsDirectApkInstall => _platform.supportsDirectApkInstall;

  @override
  Future<AppVersion> getCurrentVersion() => _platform.getCurrentVersion();

  @override
  Future<Result<UpdateCheckResult>> checkForUpdate({
    bool respectThrottle = false,
    bool respectSkip = true,
    Cancellation? cancellation,
  }) async {
    final current = await _platform.getCurrentVersion();
    if (!isConfigured) {
      return Success(UpdateCheckResult(currentVersion: current, hasUpdate: false));
    }

    if (respectThrottle) {
      final lastMs = _prefs.lastUpdateCheckEpochMs;
      if (lastMs != null) {
        final elapsed = _clock().difference(DateTime.fromMillisecondsSinceEpoch(lastMs));
        if (elapsed >= Duration.zero && elapsed < autoCheckInterval) {
          return Success(UpdateCheckResult(currentVersion: current, hasUpdate: false));
        }
      }
    }

    if (!await _networkInfo.isConnected) {
      return const Err(NetworkFailure());
    }

    final token = _bindCancellation(cancellation);

    try {
      final response = await _dio.get<Object?>(
        'https://api.github.com/repos/$_githubRepo/releases/latest',
        cancelToken: token,
      );
      await _prefs.setLastUpdateCheckEpochMs(_clock().millisecondsSinceEpoch);
      final map = requireMap(response.data);
      final release = GitHubReleaseMapper.fromJson(map);
      if (release == null || !release.version.isNewerThan(current)) {
        return Success(UpdateCheckResult(currentVersion: current, latestRelease: release, hasUpdate: false));
      }
      final skippedTag = _prefs.skippedUpdateVersion;
      final isSkipped = respectSkip && skippedTag != null && skippedTag == release.tagName;
      return Success(
        UpdateCheckResult(currentVersion: current, latestRelease: release, hasUpdate: true, isSkipped: isSkipped),
      );
    } on DioException catch (e) {
      // NOTE: 404 trên `/releases/latest` nghĩa là repo chưa xuất bản Release nào → xem như đã mới nhất.
      if (e.response?.statusCode == 404) {
        await _prefs.setLastUpdateCheckEpochMs(_clock().millisecondsSinceEpoch);
        return Success(UpdateCheckResult(currentVersion: current, hasUpdate: false));
      }
      return Err(_mapDioError(e));
    } on AppException catch (e) {
      return Err(e.failure);
    } catch (_) {
      return const Err(UnknownFailure());
    }
  }

  @override
  Future<Result<String>> downloadApk(
    AppReleaseInfo release, {
    required void Function(double progress) onProgress,
    Cancellation? cancellation,
  }) async {
    final downloadUrl = release.apkDownloadUrl;
    if (!release.hasDirectApk || downloadUrl == null) {
      return const Err(ValidationFailure(message: 'Bản phát hành chưa có tệp cài đặt APK hợp lệ.'));
    }
    if (!await _networkInfo.isConnected) {
      return const Err(NetworkFailure());
    }

    final token = _bindCancellation(cancellation);

    File? partFile;
    try {
      final cacheDirPath = await _platform.getUpdateCacheDir();
      await _cleanupOldApks(Directory(cacheDirPath));
      final safeTag = release.tagName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
      final finalPath = '$cacheDirPath/hoa_nang_$safeTag.apk';
      final partPath = '$finalPath.part';
      partFile = File(partPath);
      if (partFile.existsSync()) await partFile.delete();

      final response = await _dio.download(
        downloadUrl,
        partPath,
        cancelToken: token,
        deleteOnError: true,
        options: Options(receiveTimeout: const Duration(minutes: 5)),
        onReceiveProgress: (received, total) {
          final denominator = total > 0 ? total : release.apkSizeBytes;
          if (denominator > 0) {
            onProgress((received / denominator).clamp(0.0, 1.0));
          }
        },
      );

      // SECURITY: Xác minh đích cuối cùng sau redirect vẫn thuộc host GitHub HTTPS tin cậy.
      if (!AppUpdateUrlGuard.isTrustedHttpsUrl(response.realUri.toString())) {
        if (partFile.existsSync()) await partFile.delete();
        return const Err(ValidationFailure(message: 'Nguồn tải chuyển hướng ra ngoài máy chủ GitHub tin cậy.'));
      }

      // SECURITY: Xác minh mã băm SHA-256 nếu bản phát hành công bố checksum.
      final expectedSha = release.expectedSha256;
      if (expectedSha != null && expectedSha.isNotEmpty) {
        final actualSha = await _platform.sha256File(partPath);
        if (actualSha.toLowerCase() != expectedSha.toLowerCase()) {
          await partFile.delete();
          return const Err(
            ValidationFailure(message: 'Mã kiểm tra SHA-256 không khớp. Tệp tải về đã bị hủy để đảm bảo an toàn.'),
          );
        }
      }

      final targetFile = File(finalPath);
      if (targetFile.existsSync()) await targetFile.delete();
      await partFile.rename(finalPath);
      return Success(finalPath);
    } on DioException catch (e) {
      if (partFile != null && partFile.existsSync()) {
        await partFile.delete();
      }
      return Err(_mapDioError(e));
    } catch (_) {
      if (partFile != null && partFile.existsSync()) {
        await partFile.delete();
      }
      return const Err(UnknownFailure());
    }
  }

  @override
  Future<Result<void>> installApk(String filePath) async {
    try {
      await _platform.installApk(filePath);
      return const Success(null);
    } catch (_) {
      return const Err(
        UnknownFailure(message: 'Không thể mở trình cài đặt APK. Bạn có thể mở trang GitHub để tải thủ công.'),
      );
    }
  }

  @override
  Future<Result<void>> openReleasePage(String url) async {
    try {
      await _platform.openExternalUrl(url);
      return const Success(null);
    } catch (_) {
      return const Err(ValidationFailure(message: 'Liên kết phát hành không hợp lệ hoặc không thể mở trình duyệt.'));
    }
  }

  @override
  Future<void> skipVersion(String tagName) => _prefs.setSkippedUpdateVersion(tagName);

  /// Chuyển tín hiệu [Cancellation] tầng domain sang [CancelToken] của Dio.
  CancelToken _bindCancellation(Cancellation? cancellation) {
    final token = CancelToken();
    if (cancellation != null) {
      if (cancellation.isCancelled) {
        token.cancel('cancelled');
      } else {
        unawaited(
          cancellation.whenCancelled.then((_) {
            if (!token.isCancelled) token.cancel('cancelled');
          }),
        );
      }
    }
    return token;
  }

  /// Dọn các file APK tạm của các lần cập nhật trước để tránh phình bộ nhớ cache.
  Future<void> _cleanupOldApks(Directory dir) async {
    if (!dir.existsSync()) return;
    await for (final entity in dir.list()) {
      if (entity is File && (entity.path.endsWith('.apk') || entity.path.endsWith('.part'))) {
        await entity.delete();
      }
    }
  }

  Failure _mapDioError(DioException e) {
    if (e.type == DioExceptionType.cancel) return const CancelledFailure();
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const TimeoutFailure();
    }
    if (e.type == DioExceptionType.connectionError) return const NetworkFailure();
    final status = e.response?.statusCode ?? 0;
    if (status == 403 || status == 429) {
      return const RateLimitedFailure(
        message: 'GitHub tạm giới hạn tần suất kiểm tra cập nhật. Vui lòng thử lại sau ít phút.',
      );
    }
    if (status >= 500) return ServerFailure(statusCode: status);
    return const UnknownFailure();
  }
}
