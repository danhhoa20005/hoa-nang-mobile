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
  Stream<bool>? _sharedStream;

  static bool _hasLink(List<ConnectivityResult> results) => results.any((r) => r != ConnectivityResult.none);

  /// NOTE: Phát ngay trạng thái kết nối ban đầu (cold-start offline) rồi tiếp
  /// tục theo dõi sự kiện đổi mạng; chia sẻ dạng broadcast cho nhiều widget.
  @override
  Stream<bool> get onStatusChanged => _sharedStream ??= Stream<bool>.multi((controller) {
    StreamSubscription<List<ConnectivityResult>>? sub;
    var last = true;
    var hasEmitted = false;
    var eventEpoch = 0;
    void emit(bool online) {
      if (controller.isClosed) return;
      if (hasEmitted && online == last) return;
      hasEmitted = true;
      last = online;
      controller.add(online);
    }

    sub = _connectivity.onConnectivityChanged.listen((results) {
      eventEpoch++;
      emit(_hasLink(results));
    }, onError: (_) {});
    final snapshotEpoch = eventEpoch;
    unawaited(
      _connectivity
          .checkConnectivity()
          .then((results) {
            if (eventEpoch == snapshotEpoch) {
              emit(_hasLink(results));
            }
          })
          .catchError((_) {}),
    );
    controller.onCancel = () => sub?.cancel();
  }, isBroadcast: true);

  @override
  Future<bool> get isConnected async => _hasLink(await _connectivity.checkConnectivity());
}
