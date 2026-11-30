import 'dart:io';

import 'package:flutter/services.dart';

import '../../domain/entities/app_update_entities.dart';
import '../../domain/repositories/app_update_repository.dart';

/// Kết nối tới `MainActivity.kt` (Android) và `AppDelegate.swift` (iOS) qua MethodChannel.
class MethodChannelAppUpdatePlatform implements AppUpdatePlatform {
  MethodChannelAppUpdatePlatform({MethodChannel? channel, bool? supportsDirectApkInstallOverride})
    : _channel = channel ?? const MethodChannel('vn.hoanang.school/app_update'),
      _supportsDirectApkInstallOverride = supportsDirectApkInstallOverride;

  static const AppVersion _fallbackVersion = AppVersion(major: 0, minor: 1, patch: 0, buildNumber: 1);

  final MethodChannel _channel;
  final bool? _supportsDirectApkInstallOverride;

  @override
  bool get supportsDirectApkInstall => _supportsDirectApkInstallOverride ?? Platform.isAndroid;

  @override
  Future<AppVersion> getCurrentVersion() async {
    try {
      final map = await _channel.invokeMapMethod<String, Object?>('getAppVersion');
      if (map == null) return _fallbackVersion;
      final name = map['versionName']?.toString() ?? '0.1.0';
      final build = (map['buildNumber'] as num?)?.toInt() ?? 1;
      return AppVersion.tryParse(name, overrideBuildNumber: build) ?? _fallbackVersion;
    } on MissingPluginException {
      // NOTE: môi trường widget test không đăng ký channel native.
      return _fallbackVersion;
    } on PlatformException {
      return _fallbackVersion;
    }
  }

  @override
  Future<String> getUpdateCacheDir() async {
    final path = await _channel.invokeMethod<String>('getUpdateCacheDir');
    if (path == null || path.isEmpty) {
      throw const FormatException('Không thể khởi tạo thư mục tạm cập nhật');
    }
    return path;
  }

  @override
  Future<String> sha256File(String filePath) async {
    final hash = await _channel.invokeMethod<String>('sha256File', {'path': filePath});
    if (hash == null || hash.length != 64) {
      throw const FormatException('Không thể tính mã kiểm tra SHA-256 của tệp cập nhật');
    }
    return hash.toLowerCase();
  }

  @override
  Future<void> installApk(String filePath) async {
    await _channel.invokeMethod<bool>('installApk', {'path': filePath});
  }

  @override
  Future<void> openExternalUrl(String url) async {
    if (!AppUpdateUrlGuard.isTrustedHttpsUrl(url)) {
      throw const FormatException('Liên kết cập nhật không thuộc nguồn GitHub tin cậy');
    }
    await _channel.invokeMethod<bool>('openExternalUrl', {'url': url});
  }
}
