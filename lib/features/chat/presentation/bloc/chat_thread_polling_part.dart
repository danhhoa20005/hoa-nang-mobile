part of 'chat_thread_bloc.dart';

/// Phần polling foreground có backoff mũ và đánh dấu đã đọc của [ChatThreadBloc].
extension _ChatThreadPollingHandlers on ChatThreadBloc {
  Future<void> _onPollTicked(ChatPollTicked event, Emitter<ChatThreadState> emit) async {
    if (!_visible || state.conversationId.isEmpty) return;
    if (state.status == LoadStatus.loading || state.status == LoadStatus.failure) return;

    _pollCancellation?.cancel();
    final cancellation = _pollCancellation = Cancellation();
    final convId = state.conversationId;
    final generation = _generation;
    final result = await _getMessages(convId, cancellation: cancellation);
    if (cancellation.isCancelled ||
        generation != _generation ||
        !_visible ||
        convId != state.conversationId ||
        emit.isDone) {
      return;
    }

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        // NOTE: Backoff mũ khi lỗi mạng/server để tránh xả request nền.
        _consecutivePollErrors++;
        _schedulePoll();
      },
      (batch) {
        _consecutivePollErrors = 0;
        final merged = _mergeLatestBatch(state.items, batch, state.hasMore);
        emit(
          state.copyWith(
            status: merged.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            items: merged.items,
            hasMore: merged.hasMore,
            lastUpdated: DateTime.now(),
          ),
        );
        _markReadIfNeeded(batch.items, 0);
        _schedulePoll();
      },
    );
  }

  void _onVisibilityChanged(ChatThreadVisibilityChanged event, Emitter<ChatThreadState> emit) {
    _visible = event.visible;
    if (!_visible) {
      _stopPolling();
      return;
    }
    if (state.conversationId.isNotEmpty && (state.status.hasContent || state.status == LoadStatus.empty)) {
      _consecutivePollErrors = 0;
      if (!isClosed) add(const ChatPollTicked());
    }
  }

  void _schedulePoll() {
    _pollTimer?.cancel();
    if (!_visible || isClosed || state.conversationId.isEmpty) return;
    final factor = 1 << _consecutivePollErrors.clamp(0, 4);
    final delayMs = (_pollInterval.inMilliseconds * factor).clamp(
      _pollInterval.inMilliseconds,
      _maxPollInterval.inMilliseconds,
    );
    _pollTimer = Timer(Duration(milliseconds: delayMs), () {
      if (!isClosed && _visible) add(const ChatPollTicked());
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _pollCancellation?.cancel();
    _pollCancellation = null;
  }

  void _markReadIfNeeded(List<ChatMessage> serverMessages, int initialUnread) {
    if (state.conversationId.isEmpty || serverMessages.isEmpty) return;
    final newest = serverMessages.last;
    if (newest.id.isEmpty || newest.id == _lastMarkedReadId) return;
    final hasUnreadFromOther =
        initialUnread > 0 || serverMessages.any((m) => m.senderId != state.myUserId && m.readAt == null && !m.deleted);
    if (!hasUnreadFromOther) return;
    _lastMarkedReadId = newest.id;
    // NOTE: Đánh dấu đã đọc là thao tác phụ trợ; không chặn hiển thị tin nhắn.
    unawaited(_markRead(state.conversationId, upTo: newest.id));
  }
}
