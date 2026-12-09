import 'package:flutter/foundation.dart';

import '../../core/platform/external_link_launcher.dart';

/// Môi trường build của ứng dụng.
enum AppEnvironment { development, staging, production }

/// Kênh phân phối gói cài đặt (`AUD-01`):
/// - [store]: Google Play / Apple App Store (mặc định ở bản release/production; khóa cứng tự cập nhật ngoài Store).
/// - [internal]: Bản phân phối thử nghiệm nội bộ ngoài Store (chỉ mở tự cập nhật khi truyền tường minh).
/// - [dev]: Bản phát triển cục bộ không phải release.
enum AppDistributionChannel { store, internal, dev }

/// Cấu hình runtime đọc từ `--dart-define`.
///
/// SECURITY: Không hard-code IP LAN hay secret trong mã nguồn. Base URL được
/// truyền lúc build: `--dart-define=API_BASE_URL=... --dart-define=APP_ENV=dev`.
/// Bản release (`kReleaseMode`) luôn ép môi trường tối thiểu `production`,
/// mặc định kênh `store` và bắt buộc HTTPS, kể cả khi quên truyền `APP_ENV`.
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    this.channel = AppDistributionChannel.store,
    this.privacyPolicyUrl,
    this.termsUrl,
    this.supportUrl,
    this.accountDeletionUrl,
    this.enableGitHubSelfUpdate = false,
    this.enableChat = true,
    this.fcmEnabled = false,
    this.fcmProdApproved = false,
    this.fcmDevTest = false,
  });

  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment('APP_ENV');
    const rawChannel = String.fromEnvironment('APP_CHANNEL');
    const url = String.fromEnvironment('API_BASE_URL');
    const privacyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');
    const termsUrl = String.fromEnvironment('TERMS_URL');
    const supportUrl = String.fromEnvironment('SUPPORT_URL');
    const deletionUrl = String.fromEnvironment('ACCOUNT_DELETION_URL');
    const selfUpdateFlag = String.fromEnvironment('ENABLE_GITHUB_SELF_UPDATE');
    const chatEnabledFlag = String.fromEnvironment('CHAT_ENABLED');
    const requireStoreUrlsFlag = String.fromEnvironment('REQUIRE_STORE_URLS');
    const requireDeletionUrlFlag = String.fromEnvironment('REQUIRE_ACCOUNT_DELETION_URL');
    const fcmEnabledFlag = String.fromEnvironment('FCM_ENABLED');
    const fcmProdApprovedFlag = String.fromEnvironment('FCM_PROD_APPROVED');
    const fcmDevTestFlag = String.fromEnvironment('FCM_DEV_TEST');
    final env = rawEnv.isEmpty ? (kReleaseMode ? 'prod' : 'dev') : rawEnv;
    return AppConfig.parse(
      env: env,
      channel: rawChannel,
      baseUrl: url,
      isReleaseMode: kReleaseMode,
      privacyPolicyUrl: privacyUrl,
      termsUrl: termsUrl,
      supportUrl: supportUrl,
      accountDeletionUrl: deletionUrl,
      enableGitHubSelfUpdate: selfUpdateFlag,
      enableChat: chatEnabledFlag,
      enforceStoreUrls: _parseBoolFlag(requireStoreUrlsFlag),
      requireAccountDeletionUrl: requireDeletionUrlFlag.trim().isEmpty ? true : _parseBoolFlag(requireDeletionUrlFlag),
      fcmEnabled: fcmEnabledFlag,
      fcmProdApproved: fcmProdApprovedFlag,
      fcmDevTest: fcmDevTestFlag,
    );
  }

  /// Tách riêng để kiểm thử quy tắc xác thực cấu hình.
  factory AppConfig.parse({
    required String env,
    required String baseUrl,
    String? channel,
    bool isReleaseMode = false,
    String? privacyPolicyUrl,
    String? termsUrl,
    String? supportUrl,
    String? accountDeletionUrl,
    String? enableGitHubSelfUpdate,
    String? enableChat,
    bool enforceStoreUrls = false,
    bool requireAccountDeletionUrl = true,
    String? fcmEnabled,
    String? fcmProdApproved,
    String? fcmDevTest,
  }) {
    final parsedEnv = switch (env.trim().toLowerCase()) {
      'prod' || 'production' => AppEnvironment.production,
      'staging' => AppEnvironment.staging,
      _ => AppEnvironment.development,
    };
    // SECURITY: bản release không bao giờ chạy ở chế độ development.
    final environment = isReleaseMode && parsedEnv == AppEnvironment.development
        ? AppEnvironment.production
        : parsedEnv;
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.isEmpty) {
      throw const AppConfigException('Missing API_BASE_URL (--dart-define=API_BASE_URL=...)');
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      throw AppConfigException('Invalid API_BASE_URL: $trimmed');
    }
    // SECURITY: chỉ development (debug/profile) mới được phép HTTP (LAN nội bộ).
    if ((isReleaseMode || environment != AppEnvironment.development) && uri.scheme != 'https') {
      throw const AppConfigException('Release/Staging/Production requires HTTPS');
    }

    final isProdLike = isReleaseMode || environment == AppEnvironment.production;
    final normalizedChannel = (channel ?? '').trim().toLowerCase();
    final resolvedChannel = switch (normalizedChannel) {
      '' =>
        isProdLike
            ? AppDistributionChannel.store
            : (environment == AppEnvironment.staging ? AppDistributionChannel.internal : AppDistributionChannel.dev),
      'store' => AppDistributionChannel.store,
      'internal' => AppDistributionChannel.internal,
      'dev' || 'development' =>
        (!isReleaseMode && environment == AppEnvironment.development)
            ? AppDistributionChannel.dev
            : throw const AppConfigException('APP_CHANNEL=dev is forbidden in release/staging/production builds'),
      _ => throw AppConfigException('Invalid APP_CHANNEL: $normalizedChannel'),
    };

    final rawSelfUpdate = (enableGitHubSelfUpdate ?? '').trim().toLowerCase();
    final bool? explicitSelfUpdate = switch (rawSelfUpdate) {
      '' => null,
      'true' || '1' || 'yes' => true,
      'false' || '0' || 'no' => false,
      _ => throw AppConfigException('Invalid ENABLE_GITHUB_SELF_UPDATE: $enableGitHubSelfUpdate'),
    };

    // SECURITY (AUD-01 / HN-REL-09): Kênh Store tuyệt đối cấm bật tự cập nhật ngoài Store (fail-closed).
    if (resolvedChannel == AppDistributionChannel.store && explicitSelfUpdate == true) {
      throw const AppConfigException(
        'SECURITY (AUD-01): ENABLE_GITHUB_SELF_UPDATE cannot be enabled when APP_CHANNEL=store',
      );
    }
    final resolvedSelfUpdate = switch (resolvedChannel) {
      AppDistributionChannel.store => false,
      AppDistributionChannel.internal => explicitSelfUpdate ?? false,
      AppDistributionChannel.dev => explicitSelfUpdate ?? (!isReleaseMode && environment == AppEnvironment.development),
    };

    final resolvedChatEnabled = switch ((enableChat ?? '').trim().toLowerCase()) {
      '' => true,
      'true' || '1' || 'yes' => true,
      'false' || '0' || 'no' => false,
      _ => throw AppConfigException('Invalid CHAT_ENABLED: $enableChat'),
    };

    final parsedPrivacyUrl = _parseOptionalHttps(privacyPolicyUrl);
    final parsedTermsUrl = _parseOptionalHttps(termsUrl);
    final parsedSupportUrl = _parseOptionalHttps(supportUrl);
    final parsedAccountDeletionUrl = _parseOptionalHttps(accountDeletionUrl);

    if (enforceStoreUrls && resolvedChannel == AppDistributionChannel.store) {
      final missing = <String>[
        if (parsedPrivacyUrl == null) 'PRIVACY_POLICY_URL',
        if (parsedTermsUrl == null) 'TERMS_URL',
        if (parsedSupportUrl == null) 'SUPPORT_URL',
        if (requireAccountDeletionUrl && parsedAccountDeletionUrl == null) 'ACCOUNT_DELETION_URL',
      ];
      if (missing.isNotEmpty) {
        throw AppConfigException('Missing or invalid public HTTPS Store URLs: ${missing.join(', ')}');
      }
    }

    // MF-16: FCM mặc định TẮT ở mọi bản build; ở production / kReleaseMode luôn khóa cứng
    // trừ khi cả FCM_ENABLED=true và FCM_PROD_APPROVED=true được phê duyệt sau M3/M4.
    final requestedFcm = _parseBoolFlag(fcmEnabled);
    final prodApproved = _parseBoolFlag(fcmProdApproved);
    final resolvedFcmEnabled = requestedFcm && (!isProdLike || prodApproved);
    // §6.1 / §11: Cờ hỗ trợ lấy FID kiểm thử M2 cô lập — chỉ cho phép ở bản dev không phải release.
    final resolvedFcmDevTest =
        !isReleaseMode && environment == AppEnvironment.development && resolvedFcmEnabled && _parseBoolFlag(fcmDevTest);
    return AppConfig(
      environment: environment,
      channel: resolvedChannel,
      apiBaseUrl: trimmed,
      privacyPolicyUrl: parsedPrivacyUrl,
      termsUrl: parsedTermsUrl,
      supportUrl: parsedSupportUrl,
      accountDeletionUrl: parsedAccountDeletionUrl,
      enableGitHubSelfUpdate: resolvedSelfUpdate,
      enableChat: resolvedChatEnabled,
      fcmEnabled: resolvedFcmEnabled,
      fcmProdApproved: isProdLike && resolvedFcmEnabled && prodApproved,
      fcmDevTest: resolvedFcmDevTest,
    );
  }

  static bool _parseBoolFlag(String? raw) => switch ((raw ?? '').trim().toLowerCase()) {
    'true' || '1' || 'yes' => true,
    _ => false,
  };

  /// Chỉ chấp nhận URL công khai HTTPS hợp lệ cho các trang pháp lý/hỗ trợ (HN-007/HN-008/HN9-014).
  /// Từ chối URL rỗng, `http://`, IP nội bộ/loopback, `localhost`, `.local`, `.invalid` và `example.*`.
  static String? _parseOptionalHttps(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!ExternalLinkLauncher.isValidPublicHttpsUrl(trimmed)) return null;
    return trimmed;
  }

  final AppEnvironment environment;
  final AppDistributionChannel channel;
  final String apiBaseUrl;

  /// URL HTTPS công khai cho Chính sách quyền riêng tư (chỉ hiển thị khi đã cấu hình chính thức).
  final String? privacyPolicyUrl;

  /// URL HTTPS công khai cho Điều khoản sử dụng.
  final String? termsUrl;

  /// URL HTTPS công khai cho Trung tâm hỗ trợ nhà trường.
  final String? supportUrl;

  /// URL HTTPS công khai cho biểu mẫu yêu cầu quyền dữ liệu / xóa tài khoản.
  final String? accountDeletionUrl;

  /// Cho phép kiểm tra bản phát hành qua GitHub Releases cho bản cài nội bộ (mặc định tắt ở bản Store).
  final bool enableGitHubSelfUpdate;

  /// Cho phép bật/tắt phân hệ nhắn tin hai chiều ở cấp bản dựng (`--dart-define=CHAT_ENABLED`, mặc định `true`).
  final bool enableChat;

  /// Cho phép khởi tạo và đăng ký Firebase Cloud Messaging có điều kiện (mặc định `false` — MF-16).
  final bool fcmEnabled;

  /// Xác nhận bản production đã được phê duyệt hợp đồng Backend Push & DPO/Store (mặc định `false`).
  final bool fcmProdApproved;

  /// Cho phép nút sao chép FID đã che trong bản kiểm thử cô lập `APP_ENV=dev` (mặc định `false`, khóa cứng ở staging/prod/release).
  final bool fcmDevTest;

  bool get isProduction => environment == AppEnvironment.production;
  bool get isStoreChannel => channel == AppDistributionChannel.store;

  Uri get apiUri => Uri.parse(apiBaseUrl);
}

class AppConfigException implements Exception {
  const AppConfigException(this.message);

  final String message;

  @override
  String toString() => 'AppConfigException: $message';
}
