import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/result/cancellation.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/usecases/chat_usecases.dart';

part 'chat_thread_event.dart';
part 'chat_thread_merge.dart';
part 'chat_thread_state.dart';

/// Quản lý một luồng trò chuyện: tải lịch sử theo cursor `before`, gửi tin
/// (không tự retry khi lỗi), sửa/xóa tin của mình và polling foreground có backoff.
class ChatThreadBloc extends Bloc<ChatThreadEvent, ChatThreadState> {
  ChatThreadBloc({
    required GetConversation getConversation,
    required GetMessages getMessages,
    required SendMessage sendMessage,
    required EditMessage editMessage,
    required DeleteMessage deleteMessage,
    required MarkConversationRead markRead,
    Duration pollInterval = const Duration(seconds: 10),
    Duration maxPollInterval = const Duration(seconds: 60),
  }) : _getConversation = getConversation,
       _getMessages = getMessages,
       _sendMessage = sendMessage,
       _editMessage = editMessage,
       _deleteMessage = deleteMessage,
       _markRead = markRead,
       _pollInterval = pollInterval,
       _maxPollInterval = maxPollInterval,
       super(const ChatThreadState()) {
    on<ChatThreadStarted>(_onStarted, transformer: restartable());
    on<ChatThreadRefreshed>(_onRefreshed, transformer: restartable());
    on<ChatOlderRequested>(_onOlderRequested, transformer: droppable());
    on<ChatOutgoingEvent>(_onOutgoing, transformer: droppable());
    on<ChatFailedMessageDiscarded>(_onDiscardFailed);
    on<ChatMessageActionEvent>(_onMessageAction, transformer: sequential());
    on<ChatPollTicked>(_onPollTicked, transformer: droppable());
    on<ChatThreadVisibilityChanged>(_onVisibilityChanged);
  }

  final GetConversation _getConversation;
  final GetMessages _getMessages;
  final SendMessage _sendMessage;
  final EditMessage _editMessage;
  final DeleteMessage _deleteMessage;
  final MarkConversationRead _markRead;
  final Duration _pollInterval;
  final Duration _maxPollInterval;

  Cancellation? _loadCancellation;
  Cancellation? _pollCancellation;
  Timer? _pollTimer;
  bool _visible = true;
  int _consecutivePollErrors = 0;
  int _localSeq = 0;
  String? _lastMarkedReadId;

  /// Phục vụ kiểm thử: xác nhận timer polling đã dừng khi ẩn màn hình hoặc đóng BLoC.
  @visibleForTesting
  bool get isPollingActive => _pollTimer?.isActive ?? false;

  Future<void> _onStarted(ChatThreadStarted event, Emitter<ChatThreadState> emit) async {
    _stopPolling();
    _loadCancellation?.cancel();
    final cancellation = _loadCancellation = Cancellation();
    _consecutivePollErrors = 0;
    _lastMarkedReadId = null;

    emit(ChatThreadState(conversationId: event.conversationId, myUserId: event.myUserId, status: LoadStatus.loading));

    final convFuture = _getConversation(event.conversationId, cancellation: cancellation);
    final msgFuture = _getMessages(event.conversationId, cancellation: cancellation);
    final convResult = await convFuture;
    final msgResult = await msgFuture;
    if (cancellation.isCancelled) return;

    final conversation = convResult.valueOrNull;
    final convFailure = convResult.failureOrNull;
    if (convFailure != null && convFailure is! CancelledFailure && msgResult.failureOrNull == null) {
      // Nếu không còn quyền/không tìm thấy hội thoại thì báo lỗi rõ.
      if (convFailure is NotFoundFailure || convFailure is ForbiddenFailure) {
        emit(state.copyWith(status: LoadStatus.failure, failure: convFailure));
        return;
      }
    }

    msgResult.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        emit(state.copyWith(status: LoadStatus.failure, conversation: conversation, failure: failure));
      },
      (batch) {
        final items = batch.items.map(_serverItem).toList(growable: false);
        emit(
          state.copyWith(
            status: items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            conversation: conversation,
            items: items,
            hasMore: batch.hasMore,
            loadingOlder: false,
            lastUpdated: DateTime.now(),
            clearFailure: true,
          ),
        );
        _markReadIfNeeded(batch.items, conversation?.unreadCount ?? 0);
        _schedulePoll();
      },
    );
  }

  Future<void> _onRefreshed(ChatThreadRefreshed event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    _loadCancellation?.cancel();
    final cancellation = _loadCancellation = Cancellation();
    final hasLoaded = state.status.hasContent || state.status == LoadStatus.empty || state.conversation != null;
    emit(state.copyWith(status: hasLoaded ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true));

    Conversation? conversation = state.conversation;
    if (conversation == null) {
      final convRes = await _getConversation(state.conversationId, cancellation: cancellation);
      if (cancellation.isCancelled) return;
      conversation = convRes.valueOrNull;
    }

    final result = await _getMessages(state.conversationId, cancellation: cancellation);
    if (cancellation.isCancelled) return;

    result.fold(
      (failure) {
        if (failure is CancelledFailure) return;
        final fallbackStatus = hasLoaded
            ? (state.items.isEmpty ? LoadStatus.empty : LoadStatus.success)
            : LoadStatus.failure;
        emit(state.copyWith(status: fallbackStatus, conversation: conversation, failure: failure));
      },
      (batch) {
        _consecutivePollErrors = 0;
        final merged = _mergeLatestBatch(state.items, batch, state.hasMore);
        emit(
          state.copyWith(
            status: merged.items.isEmpty ? LoadStatus.empty : LoadStatus.success,
            conversation: conversation,
            items: merged.items,
            hasMore: merged.hasMore,
            lastUpdated: DateTime.now(),
            clearFailure: true,
          ),
        );
        _markReadIfNeeded(batch.items, conversation?.unreadCount ?? 0);
        _schedulePoll();
      },
    );
  }

  Future<void> _onOlderRequested(ChatOlderRequested event, Emitter<ChatThreadState> emit) async {
    final beforeId = state.oldestServerId;
    if (!state.hasMore || state.loadingOlder || beforeId == null || state.conversationId.isEmpty) return;
    final convId = state.conversationId;
    emit(state.copyWith(loadingOlder: true, clearFailure: true));
    final result = await _getMessages(convId, before: beforeId, cancellation: _loadCancellation);
    if (convId != state.conversationId) return;
    result.fold(
      (failure) => emit(state.copyWith(loadingOlder: false, failure: failure is CancelledFailure ? null : failure)),
      (batch) {
        final known = state.items.where((i) => !i.isLocal).map((i) => i.message.id).toSet();
        final older = batch.items.where((m) => !known.contains(m.id)).map(_serverItem);
        emit(state.copyWith(items: [...older, ...state.items], hasMore: batch.hasMore, loadingOlder: false));
      },
    );
  }

  Future<void> _onOutgoing(ChatOutgoingEvent event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    switch (event) {
      case ChatMessageSubmitted(:final body):
        if (!ChatRules.isValidBody(body)) return;
        final trimmed = body.trim();
        final localKey = 'local-${++_localSeq}';
        final pending = ThreadItem(
          key: localKey,
          message: ChatMessage(id: '', senderId: state.myUserId, body: trimmed, createdAt: DateTime.now()),
          delivery: DeliveryState.sending,
        );
        emit(state.copyWith(status: LoadStatus.success, items: [...state.items, pending], clearFailure: true));
        await _deliverLocal(localKey, trimmed, emit);
      case ChatMessageRetried(:final localKey):
        final existing = state.items.where((i) => i.key == localKey && i.delivery == DeliveryState.failed).firstOrNull;
        if (existing == null) return;
        final updated = _replaceItem(
          state.items,
          localKey,
          existing.copyWith(delivery: DeliveryState.sending, clearFailure: true),
        );
        emit(state.copyWith(items: updated, clearFailure: true));
        await _deliverLocal(localKey, existing.message.body, emit);
    }
  }

  Future<void> _deliverLocal(String localKey, String body, Emitter<ChatThreadState> emit) async {
    final convId = state.conversationId;
    final result = await _sendMessage(convId, body);
    if (convId != state.conversationId) return;
    result.fold(
      // SECURITY/UX: Không bao giờ tự gửi lại; chuyển sang failed để người dùng chủ động gửi lại.
      (failure) {
        final updated = state.items
            .map(
              (item) => item.key == localKey ? item.copyWith(delivery: DeliveryState.failed, failure: failure) : item,
            )
            .toList(growable: false);
        emit(state.copyWith(items: updated));
      },
      (sent) {
        final alreadyFromPoll = state.items.any((i) => !i.isLocal && i.message.id == sent.id);
        final updated = <ThreadItem>[];
        for (final item in state.items) {
          if (item.key == localKey) {
            if (!alreadyFromPoll) updated.add(_serverItem(sent));
          } else {
            updated.add(item);
          }
        }
        emit(state.copyWith(status: LoadStatus.success, items: updated, lastUpdated: DateTime.now()));
      },
    );
  }

  void _onDiscardFailed(ChatFailedMessageDiscarded event, Emitter<ChatThreadState> emit) {
    final next = state.items
        .where((i) => !(i.key == event.localKey && i.delivery == DeliveryState.failed))
        .toList(growable: false);
    emit(state.copyWith(status: next.isEmpty ? LoadStatus.empty : LoadStatus.success, items: next));
  }

  Future<void> _onMessageAction(ChatMessageActionEvent event, Emitter<ChatThreadState> emit) async {
    if (state.conversationId.isEmpty) return;
    if (event is ChatMessageEdited && !ChatRules.isValidBody(event.body)) return;
    final convId = state.conversationId;
    emit(state.copyWith(actionStatus: SubmitStatus.submitting, clearActionFailure: true));
    final result = switch (event) {
      ChatMessageEdited(:final messageId, :final body) => await _editMessage(convId, messageId, body),
      ChatMessageDeleted(:final messageId) => await _deleteMessage(convId, messageId),
    };
    if (convId != state.conversationId) return;
    result.fold(
      (failure) => emit(state.copyWith(actionStatus: SubmitStatus.failure, actionFailure: failure)),
      (updated) => emit(
        state.copyWith(
          actionStatus: SubmitStatus.success,
          items: _replaceServerMessage(state.items, updated),
          lastUpdated: DateTime.now(),
        ),
      ),
    );
  }

  Future<void> _onPollTicked(ChatPollTicked event, Emitter<ChatThreadState> emit) async {
    if (!_visible || state.conversationId.isEmpty) return;
    if (state.status == LoadStatus.loading || state.status == LoadStatus.failure) return;

    _pollCancellation?.cancel();
    final cancellation = _pollCancellation = Cancellation();
    final convId = state.conversationId;
    final result = await _getMessages(convId, cancellation: cancellation);
    if (cancellation.isCancelled || !_visible || convId != state.conversationId) return;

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
      add(const ChatPollTicked());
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

  @override
  Future<void> close() {
    _stopPolling();
    _loadCancellation?.cancel();
    return super.close();
  }
}
