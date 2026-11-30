import '../../../../core/network/api_response.dart';
import '../../domain/entities/app_update_entities.dart';

/// Chuyển đổi phản hồi GitHub API `GET /repos/{owner}/{repo}/releases/latest`
/// sang [AppReleaseInfo] có kiểm soát URL HTTPS & mã băm SHA-256.
abstract final class GitHubReleaseMapper {
  static final RegExp _sha256Pattern = RegExp(r'sha-?256\s*[:=]\s*`?([a-fA-F0-9]{64})`?', caseSensitive: false);

  /// Trả `null` nếu bản phát hành là nháp/prerelease, thiếu tag hợp lệ hoặc URL không tin cậy.
  static AppReleaseInfo? fromJson(JsonMap json) {
    if (json.boolOr('draft') || json.boolOr('prerelease')) return null;
    final tag = json.strOr('tag_name');
    final version = AppVersion.tryParse(tag);
    final htmlUrl = json.strOr('html_url');
    if (version == null || !AppUpdateUrlGuard.isTrustedHttpsUrl(htmlUrl)) return null;

    final body = json.strOr('body');
    final publishedAt = json.dateTime('published_at');
    final assets = json.objList('assets');

    String? apkUrl;
    String? apkName;
    var apkSize = 0;

    for (final asset in assets) {
      final name = asset.strOr('name');
      final url = asset.strOr('browser_download_url');
      if (!name.toLowerCase().endsWith('.apk')) continue;
      if (!AppUpdateUrlGuard.isTrustedHttpsUrl(url)) continue;
      // Ưu tiên APK release phổ quát (universal / app-release.apk).
      if (apkUrl == null || name.toLowerCase().contains('release')) {
        apkUrl = url;
        apkName = name;
        apkSize = asset.intOr('size');
      }
    }

    final shaMatch = _sha256Pattern.firstMatch(body);
    final expectedSha = shaMatch?.group(1)?.toLowerCase();

    return AppReleaseInfo(
      tagName: tag,
      version: version,
      releaseNotes: body.trim(),
      htmlUrl: htmlUrl,
      publishedAt: publishedAt,
      apkDownloadUrl: apkUrl,
      apkFileName: apkName,
      apkSizeBytes: apkSize,
      expectedSha256: expectedSha,
    );
  }
}
