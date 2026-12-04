import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_readable_text.dart';
import '../../../../core/widgets/hn_progress.dart';
import '../bloc/child_selector_bloc.dart';

/// Nút chọn con phẳng chuẩn Green & Sunshine (P02 — Spec §12: viền 2dp, không đổ bóng mờ).
/// Chạm mở bottom sheet khi phụ huynh có nhiều con; dùng chung cho mọi màn phụ huynh.
class ChildSwitcher extends StatelessWidget {
  const ChildSwitcher({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChildSelectorBloc, ChildSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.children != b.children,
      builder: (context, state) {
        final child = state.selected;
        if (child == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final content = Row(
          mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
          children: [
            AppAvatar(
              name: child.fullName,
              photoUrl: child.avatarUrl,
              size: compact ? AppSizes.avatarSm : AppSizes.avatarMd - 4,
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              fit: compact ? FlexFit.loose : FlexFit.tight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppReadableText(
                    child.fullName,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                    singleLineOnly: compact,
                  ),
                  if (child.className.isNotEmpty)
                    AppReadableText(
                      child.className,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      singleLineOnly: compact,
                    ),
                ],
              ),
            ),
            if (state.hasMultiple) ...[
              const SizedBox(width: AppSpacing.xs),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xs),
                decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, borderRadius: AppRadius.input),
                child: Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: theme.colorScheme.onPrimaryContainer),
              ),
            ],
          ],
        );

        if (compact) {
          if (!state.hasMultiple) return Semantics(label: child.fullName, child: content);
          return Semantics(
            button: true,
            label: context.l10n.studentsSwitchChild,
            child: InkWell(
              borderRadius: AppRadius.input,
              onTap: () => showChildPicker(context),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  child: content,
                ),
              ),
            ),
          );
        }

        return AppCard(
          onTap: state.hasMultiple ? () => showChildPicker(context) : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm + 2, vertical: AppSpacing.xs + 2),
          semanticLabel: state.hasMultiple ? context.l10n.studentsSwitchChild : child.fullName,
          child: content,
        );
      },
    );
  }
}

/// Bottom sheet chọn con (P02) dùng [HnSelectionCard] phẳng chuẩn Green & Sunshine.
Future<void> showChildPicker(BuildContext context) {
  final bloc = context.read<ChildSelectorBloc>();
  return showAppBottomSheet<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.studentsSwitchChild, style: Theme.of(sheetContext).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            for (var i = 0; i < bloc.state.children.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.xs),
              HnSelectionCard(
                title: bloc.state.children[i].fullName,
                subtitle: bloc.state.children[i].className,
                leading: AppAvatar(
                  name: bloc.state.children[i].fullName,
                  photoUrl: bloc.state.children[i].avatarUrl,
                  size: AppSizes.avatarSm,
                ),
                selected: bloc.state.children[i].id == bloc.state.selectedId,
                onTap: () {
                  bloc.add(ChildSelected(bloc.state.children[i].id));
                  Navigator.of(sheetContext).pop();
                },
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
