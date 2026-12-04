import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_meal_dish_detail_sheet.dart';
import 'chef_menu_clone_sheet.dart';
import 'chef_menu_editor_sheet.dart';

/// Thẻ hiển thị một thực đơn tuần của lớp với đầy đủ 4 bữa & 4 nhóm món trưa (`CH02`) và drill-down ngày (`CH03`).
class ChefWeeklyMenuCard extends StatelessWidget {
  const ChefWeeklyMenuCard({
    super.key,
    required this.menu,
    required this.classrooms,
    required this.dishes,
    required this.isKitchenHelper,
    required this.busy,
  });

  final KitchenWeeklyMenu menu;
  final List<KitchenClassroomSummary> classrooms;
  final List<KitchenDish> dishes;
  final bool isKitchenHelper;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final bloc = context.read<ChefMenusBloc>();
    final statusTone = switch (menu.status) {
      'published' => StatusTone.success,
      'pending_approval' => StatusTone.warning,
      'archived' => StatusTone.neutral,
      _ => StatusTone.info,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(l10n.kitchWeekClassHeader(menu.weekNumber, menu.className), style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${Formatters.date(menu.startDate)} – ${Formatters.date(menu.endDate)} · ${menu.schoolYear}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: menu.statusLabel, tone: statusTone, dense: true),
          ),
          if (menu.approvalNote.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: l10n.kitchApprovalNoteTitle,
              message: menu.approvalNote,
            ),
          ],
          if (menu.days.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianAccordion(
              initialOpenIndex: 0,
              items: [
                for (final day in menu.days)
                  LucianAccordionItem(
                    indexLabel: _shortDayCode(l10n, day.dayOfWeek),
                    title: KitchenMenuDay.dayLabel(day.dayOfWeek),
                    subtitle: day.lunch.mainDishes.isEmpty
                        ? l10n.kitchLunchUnset
                        : l10n.kitchLunchPreview(day.lunch.mainDishes.map((e) => e.dishName).join(', ')),
                    body: _MenuDayBreakdown(
                      day: day,
                      onOpenDetail: () => showChefMenuDayDetailSheet(context, menu: menu, day: day, dishes: dishes),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                label: l10n.kitchBtnCheckAllergies,
                icon: Icons.health_and_safety_outlined,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: busy
                    ? null
                    : () => bloc.add(ChefMenuAllergiesChecked(classroomId: menu.classroomId, days: menu.days)),
              ),
              if (!isKitchenHelper && menu.isDraft)
                AppButton(
                  label: l10n.kitchEdit,
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy
                      ? null
                      : () => showChefMenuEditorSheet(
                          context,
                          bloc: bloc,
                          classroomId: menu.classroomId,
                          classroomName: menu.className,
                          dishes: dishes,
                          existing: menu,
                        ),
                ),
              if (!isKitchenHelper)
                AppButton(
                  label: l10n.kitchBtnClone,
                  icon: Icons.copy_rounded,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy
                      ? null
                      : () => showChefMenuCloneSheet(context, bloc: bloc, sourceMenu: menu, classrooms: classrooms),
                ),
              if (!isKitchenHelper && menu.isDraft)
                AppButton(
                  label: l10n.kitchBtnSubmitForApproval,
                  icon: Icons.send_rounded,
                  expand: false,
                  onPressed: busy ? null : () => _confirmSubmit(context, bloc),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static String _shortDayCode(AppLocalizations l10n, String dayOfWeek) => switch (dayOfWeek.toLowerCase()) {
    'monday' => l10n.kitchDayShortMon,
    'tuesday' => l10n.kitchDayShortTue,
    'wednesday' => l10n.kitchDayShortWed,
    'thursday' => l10n.kitchDayShortThu,
    'friday' => l10n.kitchDayShortFri,
    'saturday' => l10n.kitchDayShortSat,
    _ => l10n.kitchDayShortFallback,
  };

  Future<void> _confirmSubmit(BuildContext context, ChefMenusBloc bloc) async {
    final l10n = context.l10n;
    final ok = await showAppConfirmDialog(
      context,
      title: l10n.kitchSubmitMenuConfirmTitle,
      message: l10n.kitchSubmitMenuConfirmMsg(menu.weekNumber, menu.className),
      confirmLabel: l10n.kitchBtnSendApproval,
      icon: Icons.send_rounded,
    );
    if (ok && context.mounted) {
      bloc.add(ChefMenuSubmitted(menuId: menu.id));
    }
  }
}

class _MenuDayBreakdown extends StatelessWidget {
  const _MenuDayBreakdown({required this.day, required this.onOpenDetail});

  final KitchenMenuDay day;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final lunchMain = day.lunch.mainDishes.map((e) => e.dishName).join(', ');
    final lunchStirFry = day.lunch.stirFryDishes.map((e) => e.dishName).join(', ');
    final lunchSoup = day.lunch.soupDishes.map((e) => e.dishName).join(', ');
    final lunchDessert = day.lunch.desserts.map((e) => e.dishName).join(', ');
    final morningSnack = day.morningSnack.summaryText;
    final afternoonSnack = day.afternoonSnack.summaryText;

    final lines = [
      (l10n.kitchMealShortBreakfast, day.breakfast.summaryText.isEmpty ? '—' : day.breakfast.summaryText),
      (l10n.kitchMealMorningSnack, morningSnack.isEmpty ? '—' : morningSnack),
      (l10n.kitchLunchMainShort, lunchMain.isEmpty ? '—' : lunchMain),
      if (lunchStirFry.isNotEmpty) (l10n.kitchLunchStirFryShort, lunchStirFry),
      if (lunchSoup.isNotEmpty) (l10n.kitchLunchSoupShort, lunchSoup),
      if (lunchDessert.isNotEmpty) (l10n.kitchDishDessert, lunchDessert),
      (l10n.kitchMealAfternoonSnack, afternoonSnack.isEmpty ? '—' : afternoonSnack),
    ];

    return InkWell(
      borderRadius: AppRadius.row,
      onTap: onOpenDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: RichText(
                text: TextSpan(
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(text: value),
                  ],
                ),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
              onPressed: onOpenDetail,
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: Text(l10n.kitchViewDayDetailsBtn),
            ),
          ),
        ],
      ),
    );
  }
}
