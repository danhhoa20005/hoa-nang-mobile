import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../bloc/class_selector_bloc.dart';

/// Nút chọn lớp cho giáo viên phụ trách nhiều lớp. Dùng chung cho mọi màn giáo viên.
class ClassSwitcher extends StatelessWidget {
  const ClassSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassSelectorBloc, ClassSelectorState>(
      buildWhen: (a, b) => a.selectedId != b.selectedId || a.classrooms != b.classrooms,
      builder: (context, state) {
        final selected = state.selected;
        if (selected == null) return const SizedBox.shrink();
        final theme = Theme.of(context);
        final label = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.groups_rounded, size: AppSizes.iconSm, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(selected.name, style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
            ),
            if (state.hasMultiple) const Icon(Icons.arrow_drop_down_rounded),
          ],
        );
        if (!state.hasMultiple) return label;
        return Semantics(
          button: true,
          label: context.l10n.classroomsSwitchClass,
          child: InkWell(
            borderRadius: AppRadius.input,
            onTap: () => showClassPicker(context),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.minTouch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                child: Center(child: label),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Bottom sheet chọn lớp.
Future<void> showClassPicker(BuildContext context) {
  final bloc = context.read<ClassSelectorBloc>();
  return showAppBottomSheet<void>(
    context,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.xs),
            child: Text(context.l10n.classroomsSwitchClass, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final c in bloc.state.classrooms)
            ListTile(
              minTileHeight: AppSizes.minTouch + 8,
              leading: const Icon(Icons.groups_outlined),
              title: Text(c.name),
              subtitle: Text(context.l10n.classroomsStudentCount(c.studentCount)),
              trailing: c.id == bloc.state.selectedId ? const Icon(Icons.check_circle_rounded) : null,
              selected: c.id == bloc.state.selectedId,
              onTap: () {
                bloc.add(ClassSelected(c.id));
                Navigator.of(sheetContext).pop();
              },
            ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    ),
  );
}
