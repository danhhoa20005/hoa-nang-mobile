part of 'chat_thread_bloc.dart';

/// Các hàm thuần gộp danh sách tin nhắn giữa server và tin cục bộ (đang gửi/lỗi).
ThreadItem _serverItem(ChatMessage message) => ThreadItem(key: message.id, message: message);

List<ThreadItem> _replaceItem(List<ThreadItem> items, String key, ThreadItem replacement) =>
    items.map((item) => item.key == key ? replacement : item).toList(growable: false);

List<ThreadItem> _replaceServerMessage(List<ThreadItem> items, ChatMessage updated) => items
    .map((item) => !item.isLocal && item.message.id == updated.id ? _serverItem(updated) : item)
    .toList(growable: false);

/// Gộp lô tin mới nhất với các tin cũ đã phân trang và giữ nguyên tin cục bộ ở cuối.
({List<ThreadItem> items, bool hasMore}) _mergeLatestBatch(
  List<ThreadItem> current,
  MessageBatch latest,
  bool currentHasMore,
) {
  final locals = current.where((i) => i.isLocal).toList(growable: false);
  final server = current.where((i) => !i.isLocal).toList(growable: false);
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
