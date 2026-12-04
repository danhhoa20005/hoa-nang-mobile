import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/lucian_send_button.dart';
import '../../domain/usecases/chat_usecases.dart';

/// Ô nhập và gửi tin nhắn ở đáy luồng trò chuyện.
class ChatComposer extends StatefulWidget {
  const ChatComposer({super.key, required this.sending, required this.onSubmit});

  final bool sending;
  final ValueChanged<String> onSubmit;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text;
    if (!ChatRules.isValidBody(text) || widget.sending) return;
    widget.onSubmit(text);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canSend = !widget.sending && ChatRules.isValidBody(_controller.text);
    return Material(
      color: theme.colorScheme.surface,
      elevation: 0,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.xs, AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: ChatRules.maxBody,
                    textInputAction: TextInputAction.newline,
                    textCapitalization: TextCapitalization.sentences,
                    textAlignVertical: TextAlignVertical.center,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.chatInputHint,
                      counterText: '',
                      isDense: true,
                      constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xxs),
                LucianSendButton(
                  tooltip: l10n.commonSend,
                  enabled: canSend,
                  sending: widget.sending,
                  onPressed: canSend ? _send : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
