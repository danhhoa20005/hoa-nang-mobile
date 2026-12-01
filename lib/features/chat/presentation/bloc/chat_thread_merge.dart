part of 'chat_thread_bloc.dart';

/// Các hàm thuần gộp danh sách tin nhắn giữa server và tin cục bộ (đang gửi/chưa rõ/lỗi).
ThreadItem _serverItem(ChatMessage message) => ThreadItem(key: message.id, message: message);

List<ThreadItem> _replaceItem(List<ThreadItem> items, String key, ThreadItem replacement) =>
    items.map((item) => item.key == key ? replacement : item).toList(growable: false);

List<ThreadItem> _replaceServerMessage(List<ThreadItem> items, ChatMessage updated) => items
    .map((item) => !item.isLocal && item.message.id == updated.id ? _serverItem(updated) : item)
    .toList(growable: false);

/// Gộp lô tin mới nhất với các tin cũ đã phân trang và đối chiếu tin `unknown` (HN-R08):
/// nếu tin `unknown` đã thực sự xuất hiện trên server (cùng người gửi, cùng nội dung trong ±2 phút),
/// tự động gỡ bản cục bộ để tránh hiện trùng hoặc khiến người dùng bấm gửi lại.
({List<ThreadItem> items, bool hasMore}) _mergeLatestBatch(
  List<ThreadItem> current,
  MessageBatch latest,
  bool currentHasMore,
) {
  final server = current.where((i) => !i.isLocal).toList(growable: false);
  final existingServerIds = server.map((i) => i.message.id).toSet();
  final newlyArrived = latest.items.where((m) => !existingServerIds.contains(m.id)).toList();

  final locals = <ThreadItem>[];
  final matchedNewIds = <String>{};
  for (final item in current.where((i) => i.isLocal)) {
    if (item.delivery == DeliveryState.unknown) {
      final match = newlyArrived.where((m) {
        if (matchedNewIds.contains(m.id)) return false;
        if (m.senderId != item.message.senderId) return false;
        if (m.body.trim() != item.message.body.trim()) return false;
        final localTime = item.message.createdAt;
        final serverTime = m.createdAt;
        if (localTime == null || serverTime == null) return true;
        return serverTime.difference(localTime).abs() <= const Duration(minutes: 2);
      }).firstOrNull;
      if (match != null) {
        matchedNewIds.add(match.id);
        continue;
      }
    }
    locals.add(item);
  }

  if (latest.items.isEmpty) return (items: locals, hasMore: false);

  final latestIds = latest.items.map((m) => m.id).toSet();
  final firstOverlap = server.indexWhere((i) => latestIds.contains(i.message.id));
  final lastOverlap = server.lastIndexWhere((i) => latestIds.contains(i.message.id));

  if (firstOverlap == -1) {
    return (items: [...latest.items.map(_serverItem), ...locals], hasMore: latest.hasMore);
  }

  final prefix = server.sublist(0, firstOverlap);
  final suffix = server.sublist(lastOverlap + 1).where((i) => !latestIds.contains(i.message.id));
  final merged = [...prefix, ...latest.items.map(_serverItem), ...suffix, ...locals];
  return (items: merged, hasMore: prefix.isNotEmpty ? currentHasMore : latest.hasMore);
}
