import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../bloc/child_selector_bloc.dart';

/// Nút chọn con (hiện tên con đang chọn + lớp). Chạm để mở bottom sheet khi
/// phụ huynh có nhiều con. Dùng chung cho mọi màn phụ huynh.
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
            AppAvatar(name: child.fullName, size: compact ? AppSizes.avatarSm : AppSizes.avatarMd),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(child.fullName, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
                  if (child.className.isNotEmpty)
                    Text(child.className, style: theme.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            if (state.hasMultiple) ...[
              const SizedBox(width: AppSpacing.xxs),
              Icon(Icons.keyboard_arrow_down_rounded, color: theme.colorScheme.onSurfaceVariant),
            ],
          ],
        );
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
      },
    );
  }
}

/// Bottom sheet chọn con.
Future<void> showChildPicker(BuildContext context) {
  final bloc = context.read<ChildSelectorBloc>();
  return showAppBottomSheet<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
            child: Text(context.l10n.studentsSwitchChild, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final child in bloc.state.children)
            ListTile(
              minTileHeight: AppSizes.minTouch + 8,
              leading: AppAvatar(name: child.fullName, size: AppSizes.avatarSm),
              title: Text(child.fullName),
              subtitle: Text(child.className),
              trailing: child.id == bloc.state.selectedId ? const Icon(Icons.check_circle_rounded) : null,
              selected: child.id == bloc.state.selectedId,
              onTap: () {
                bloc.add(ChildSelected(child.id));
                Navigator.of(sheetContext).pop();
              },
            ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    ),
  );
}
