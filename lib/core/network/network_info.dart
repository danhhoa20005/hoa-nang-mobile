import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Tín hiệu kết nối mạng của thiết bị.
///
/// NOTE: Đây chỉ là gợi ý cho UI (banner offline). Có kết nối Wi-Fi không đảm
/// bảo tới được máy chủ — request vẫn là nguồn xác minh cuối cùng.
abstract interface class NetworkInfo {
  Stream<bool> get onStatusChanged;
  Future<bool> get isConnected;
}

class ConnectivityNetworkInfo implements NetworkInfo {
  ConnectivityNetworkInfo([Connectivity? connectivity]) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  static bool _hasLink(List<ConnectivityResult> results) => results.any((r) => r != ConnectivityResult.none);

  @override
  Stream<bool> get onStatusChanged => _connectivity.onConnectivityChanged.map(_hasLink).distinct();

  @override
  Future<bool> get isConnected async => _hasLink(await _connectivity.checkConnectivity());
}
