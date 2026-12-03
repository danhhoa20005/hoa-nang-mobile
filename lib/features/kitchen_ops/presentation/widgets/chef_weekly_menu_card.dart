import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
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
            title: Text('Tuần ${menu.weekNumber} · ${menu.className}', style: theme.textTheme.titleMedium),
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
              title: 'Ghi chú phê duyệt từ Ban Giám hiệu',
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
                    indexLabel: _shortDayCode(day.dayOfWeek),
                    title: KitchenMenuDay.dayLabel(day.dayOfWeek),
                    subtitle: day.lunch.mainDishes.isEmpty
                        ? 'Chưa cập nhật món trưa'
                        : 'Trưa: ${day.lunch.mainDishes.map((e) => e.dishName).join(', ')}',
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
                label: 'Kiểm dị ứng',
                icon: Icons.health_and_safety_outlined,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: busy
                    ? null
                    : () => bloc.add(ChefMenuAllergiesChecked(classroomId: menu.classroomId, days: menu.days)),
              ),
              if (!isKitchenHelper && menu.isDraft)
                AppButton(
                  label: 'Chỉnh sửa',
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
                  label: 'Sao chép',
                  icon: Icons.copy_rounded,
                  variant: AppButtonVariant.outlined,
                  expand: false,
                  onPressed: busy
                      ? null
                      : () => showChefMenuCloneSheet(context, bloc: bloc, sourceMenu: menu, classrooms: classrooms),
                ),
              if (!isKitchenHelper && menu.isDraft)
                AppButton(
                  label: 'Gửi BGH duyệt',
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

  static String _shortDayCode(String dayOfWeek) => switch (dayOfWeek.toLowerCase()) {
    'monday' => 'T2',
    'tuesday' => 'T3',
    'wednesday' => 'T4',
    'thursday' => 'T5',
    'friday' => 'T6',
    'saturday' => 'T7',
    _ => 'NG',
  };

  Future<void> _confirmSubmit(BuildContext context, ChefMenusBloc bloc) async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Gửi Ban Giám hiệu duyệt?',
      message: 'Thực đơn tuần ${menu.weekNumber} lớp ${menu.className} sẽ chuyển sang trạng thái chờ phê duyệt.',
      confirmLabel: 'Gửi duyệt',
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
    final theme = Theme.of(context);
    final lunchMain = day.lunch.mainDishes.map((e) => e.dishName).join(', ');
    final lunchStirFry = day.lunch.stirFryDishes.map((e) => e.dishName).join(', ');
    final lunchSoup = day.lunch.soupDishes.map((e) => e.dishName).join(', ');
    final lunchDessert = day.lunch.desserts.map((e) => e.dishName).join(', ');
    final morningSnack = day.morningSnack.summaryText;
    final afternoonSnack = day.afternoonSnack.summaryText;

    final lines = [
      ('Sáng', day.breakfast.summaryText.isEmpty ? '—' : day.breakfast.summaryText),
      ('Phụ sáng', morningSnack.isEmpty ? '—' : morningSnack),
      ('Trưa chính', lunchMain.isEmpty ? '—' : lunchMain),
      if (lunchStirFry.isNotEmpty) ('Món xào', lunchStirFry),
      if (lunchSoup.isNotEmpty) ('Canh trưa', lunchSoup),
      if (lunchDessert.isNotEmpty) ('Tráng miệng', lunchDessert),
      ('Xế chiều', afternoonSnack.isEmpty ? '—' : afternoonSnack),
    ];

    return InkWell(
      borderRadius: AppRadius.row,
      onTap: onOpenDetail,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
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
              label: const Text('Xem chi tiết ngày'),
            ),
          ),
        ],
      ),
    );
  }
}
