part of 'chat_thread_bloc.dart';

/// Các hàm thuần gộp danh sách tin nhắn giữa server và tin cục bộ (đang gửi/chưa rõ/lỗi).
ThreadItem _serverItem(ChatMessage message) => ThreadItem(key: message.id, message: message);

List<ThreadItem> _replaceItem(List<ThreadItem> items, String key, ThreadItem replacement) =>
    items.map((item) => item.key == key ? replacement : item).toList(growable: false);

List<ThreadItem> _replaceServerMessage(List<ThreadItem> items, ChatMessage updated) => items
    .map((item) => !item.isLocal && item.message.id == updated.id ? _serverItem(updated) : item)
    .toList(growable: false);

/// Khử trùng theo `message.id` (bản mới hơn ghi đè để phản ánh `editedAt`/`deleted`/`readAt` mới nhất)
/// và sắp xếp ổn định theo thứ tự thời gian `createdAt` cũ → mới (MF-09 / MTEST-20).
List<ThreadItem> _dedupeAndOrderServerItems(Iterable<ThreadItem> items) {
  final byId = <String, ThreadItem>{};
  final withoutId = <ThreadItem>[];
  for (final item in items) {
    final id = item.message.id;
    if (id.isEmpty) {
      withoutId.add(item);
    } else {
      byId[id] = item;
    }
  }
  final indexed = <({int index, ThreadItem item})>[];
  var idx = 0;
  for (final item in [...byId.values, ...withoutId]) {
    indexed.add((index: idx++, item: item));
  }
  indexed.sort((a, b) {
    final aTime = a.item.message.createdAt;
    final bTime = b.item.message.createdAt;
    if (aTime != null && bTime != null) {
      final cmp = aTime.compareTo(bTime);
      if (cmp != 0) return cmp;
    }
    return a.index.compareTo(b.index);
  });
  return List<ThreadItem>.unmodifiable([for (final entry in indexed) entry.item]);
}

/// Gộp lô tin mới nhất với các tin cũ đã phân trang và đối chiếu tin `unknown` (HN-R08):
/// nếu tin `unknown` đã thực sự xuất hiện trên server (cùng người gửi, cùng nội dung trong ±2 phút),
/// tự động gỡ bản cục bộ để tránh hiện trùng hoặc khiến người dùng bấm gửi lại.
({List<ThreadItem> items, bool hasMore}) _mergeLatestBatch(
  List<ThreadItem> current,
  MessageBatch latest,
  bool currentHasMore,
) {
  final server = current.where((i) => !i.isLocal).toList(growable: false);

  final locals = <ThreadItem>[];
  final matchedServerIds = <String>{};
  for (final item in current.where((i) => i.isLocal)) {
    if (item.delivery == DeliveryState.unknown) {
      final match = latest.items.where((m) {
        if (matchedServerIds.contains(m.id)) return false;
        if (m.senderId != item.message.senderId) return false;
        if (m.body.trim() != item.message.body.trim()) return false;
        final localTime = item.message.createdAt;
        final serverTime = m.createdAt;
        if (localTime == null || serverTime == null) return true;
        return serverTime.difference(localTime).abs() <= const Duration(minutes: 2);
      }).firstOrNull;
      if (match != null) {
        matchedServerIds.add(match.id);
        continue;
      }
    }
    locals.add(item);
  }

  if (latest.items.isEmpty) return (items: List<ThreadItem>.unmodifiable(locals), hasMore: false);

  final normalizedLatest = _dedupeAndOrderServerItems(latest.items.map(_serverItem));
  final latestIds = normalizedLatest.map((i) => i.message.id).where((id) => id.isNotEmpty).toSet();
  final firstOverlap = server.indexWhere((i) => latestIds.contains(i.message.id));
  final lastOverlap = server.lastIndexWhere((i) => latestIds.contains(i.message.id));

  if (firstOverlap == -1) {
    // Nếu lô mới không còn giao với lịch sử cũ nhưng server báo hết trang cũ (`!latest.hasMore`),
    // hợp nhất toàn bộ và khử trùng theo thời gian để không làm rơi tin đã tải.
    if (!latest.hasMore && server.isNotEmpty) {
      final mergedNoGap = _dedupeAndOrderServerItems([...server, ...normalizedLatest]);
      return (items: List<ThreadItem>.unmodifiable([...mergedNoGap, ...locals]), hasMore: currentHasMore);
    }
    return (items: List<ThreadItem>.unmodifiable([...normalizedLatest, ...locals]), hasMore: latest.hasMore);
  }

  final prefix = server.sublist(0, firstOverlap);
  final suffix = server.sublist(lastOverlap + 1).where((i) => !latestIds.contains(i.message.id));
  final mergedServer = _dedupeAndOrderServerItems([...prefix, ...normalizedLatest, ...suffix]);
  return (
    items: List<ThreadItem>.unmodifiable([...mergedServer, ...locals]),
    hasMore: prefix.isNotEmpty ? currentHasMore : latest.hasMore,
  );
}
