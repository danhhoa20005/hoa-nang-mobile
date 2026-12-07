import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/lucian_send_button.dart';
import '../../domain/usecases/chat_usecases.dart';
import '../bloc/chat_draft_memory.dart';

/// Ô nhập và gửi tin nhắn ở đáy luồng trò chuyện: hỗ trợ lưu nháp trong RAM theo phiên,
/// gợi ý nhắn nhanh theo vai trò (Phụ huynh / Giáo viên), chỉnh sửa trực tiếp và bộ đếm ký tự.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.sending,
    required this.onSubmit,
    this.conversationId = '',
    this.isParent = true,
    this.showQuickRepliesInitially = false,
    this.editingMessageId,
    this.editingInitialBody,
    this.onSubmitEdit,
    this.onCancelEdit,
  });

  final bool sending;
  final ValueChanged<String> onSubmit;
  final String conversationId;
  final bool isParent;
  final bool showQuickRepliesInitially;
  final String? editingMessageId;
  final String? editingInitialBody;
  final void Function(String messageId, String body)? onSubmitEdit;
  final VoidCallback? onCancelEdit;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  late bool _quickRepliesOpen;
  late int _draftGeneration;

  bool get _isEditing => widget.editingMessageId != null && widget.editingMessageId!.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _draftGeneration = ChatDraftMemory.generation;
    _quickRepliesOpen = widget.showQuickRepliesInitially;
    final initialText = _isEditing ? (widget.editingInitialBody ?? '') : ChatDraftMemory.read(widget.conversationId);
    _controller = TextEditingController(text: initialText);
  }

  @override
  void didUpdateWidget(covariant ChatComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editingMessageId != widget.editingMessageId) {
      if (_isEditing) {
        final next = widget.editingInitialBody ?? '';
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
        _focusNode.requestFocus();
      } else {
        final restored = ChatDraftMemory.read(widget.conversationId);
        _controller.value = TextEditingValue(
          text: restored,
          selection: TextSelection.collapsed(offset: restored.length),
        );
      }
      setState(() {});
    } else if (oldWidget.conversationId != widget.conversationId && !_isEditing) {
      _draftGeneration = ChatDraftMemory.generation;
      final restored = ChatDraftMemory.read(widget.conversationId);
      _controller.text = restored;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    if (!_isEditing) {
      ChatDraftMemory.write(widget.conversationId, value, expectedGeneration: _draftGeneration);
    }
    setState(() {});
  }

  void _insertQuickReply(String template) {
    final current = _controller.text.trim();
    final next = current.isEmpty ? template : '$current $template';
    if (next.length > ChatRules.maxBody) return;
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    if (!_isEditing) {
      ChatDraftMemory.write(widget.conversationId, next, expectedGeneration: _draftGeneration);
    }
    _focusNode.requestFocus();
    setState(() {});
  }

  void _send() {
    final text = _controller.text;
    if (!ChatRules.isValidBody(text) || widget.sending) return;
    if (_isEditing && widget.onSubmitEdit != null) {
      final trimmed = text.trim();
      if (trimmed == (widget.editingInitialBody ?? '').trim()) {
        widget.onCancelEdit?.call();
        return;
      }
      widget.onSubmitEdit!(widget.editingMessageId!, trimmed);
      return;
    }
    widget.onSubmit(text);
    ChatDraftMemory.remove(widget.conversationId);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final trimmedLen = _controller.text.trim().length;
    final rawLen = _controller.text.length;
    final canSend = !widget.sending && trimmedLen > 0 && rawLen <= ChatRules.maxBody;
    final quickTemplates = widget.isParent
        ? <String>[l10n.chatQuickParent1, l10n.chatQuickParent2, l10n.chatQuickParent3, l10n.chatQuickParent4]
        : <String>[l10n.chatQuickTeacher1, l10n.chatQuickTeacher2, l10n.chatQuickTeacher3, l10n.chatQuickTeacher4];

    return Material(
      color: scheme.surface,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isEditing)
                Container(
                  color: scheme.secondaryContainer.withValues(alpha: 0.55),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xxs),
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: scheme.primary),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: AppReadableText(
                          l10n.chatEditingBanner,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.chatCancelEdit,
                        onPressed: widget.onCancelEdit,
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                ),
              if (_quickRepliesOpen && !_isEditing)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, 2),
                  child: Row(
                    children: [
                      for (var i = 0; i < quickTemplates.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.xs),
                        ActionChip(
                          avatar: Icon(Icons.bolt_rounded, size: 15, color: scheme.primary),
                          label: Text(quickTemplates[i], style: theme.textTheme.labelMedium),
                          onPressed: widget.sending ? null : () => _insertQuickReply(quickTemplates[i]),
                        ),
                      ],
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.xs, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!_isEditing)
                      IconButton(
                        tooltip: l10n.chatQuickRepliesToggle,
                        onPressed: () => setState(() => _quickRepliesOpen = !_quickRepliesOpen),
                        icon: Icon(
                          _quickRepliesOpen ? Icons.keyboard_hide_outlined : Icons.auto_awesome_outlined,
                          color: _quickRepliesOpen ? scheme.primary : scheme.onSurfaceVariant,
                        ),
                      ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            minLines: 1,
                            maxLines: 4,
                            maxLength: ChatRules.maxBody,
                            textInputAction: TextInputAction.newline,
                            textCapitalization: TextCapitalization.sentences,
                            textAlignVertical: TextAlignVertical.center,
                            onChanged: _onTextChanged,
                            decoration: InputDecoration(
                              hintText: l10n.chatInputHint,
                              counterText: '',
                              isDense: true,
                              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md,
                                vertical: AppSpacing.sm,
                              ),
                            ),
                          ),
                          if (rawLen >= 1500)
                            Padding(
                              padding: const EdgeInsets.only(top: 2, right: AppSpacing.xs),
                              child: Text(
                                l10n.chatCharCount(rawLen, ChatRules.maxBody),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: rawLen >= ChatRules.maxBody ? scheme.error : scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    LucianSendButton(
                      tooltip: _isEditing ? l10n.commonSave : l10n.commonSend,
                      enabled: canSend,
                      sending: widget.sending,
                      onPressed: canSend ? _send : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
