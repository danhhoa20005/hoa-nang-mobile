import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_accordion.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_daily_entities.dart';
import '../../domain/entities/kitchen_menu_entities.dart';
import '../bloc/chef_menus_bloc.dart';
import 'chef_menu_clone_sheet.dart';
import 'chef_menu_editor_sheet.dart';

/// Nhánh 1 của Tab 2: Thực đơn tuần theo lớp, cảnh báo dị ứng (**Lucian #072**),
/// chi tiết món theo ngày dạng **Lucian #044** accordion, sao chép & gửi BGH duyệt.
class ChefWeeklyMenusTab extends StatelessWidget {
  const ChefWeeklyMenusTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefMenusState state;
  final bool isKitchenHelper;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefMenusBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final selectedClass = state.selectedClassroom;
    final alerts = state.dietaryAlerts;
    final busy = state.submitStatus == SubmitStatus.submitting;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        HnStatStrip(
          items: [
            HnStatItem(label: 'Lớp học', value: '${state.classrooms.length}', accentColor: theme.colorScheme.primary),
            HnStatItem(label: 'Thực đơn', value: '${state.menus.length}', accentColor: sem.info),
            HnStatItem(label: 'Món ăn', value: '${state.dishes.length}', accentColor: sem.success),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (state.classrooms.isNotEmpty) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final cls in state.classrooms) ...[
                  AppFilterChip(
                    label: cls.name,
                    selected: cls.id == state.selectedClassroomId,
                    onSelected: (_) => bloc.add(ChefMenusClassroomSelected(cls.id)),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (alerts != null && alerts.count > 0) ...[
          _DietaryAlertBanner(alerts: alerts),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.hasCheckedAllergies) ...[
          LucianInlineAlert(
            tone: state.checkedWarnings.isEmpty ? LucianAlertTone.success : LucianAlertTone.danger,
            title: state.checkedWarnings.isEmpty
                ? 'Kết quả kiểm tra dị ứng: An toàn (0 xung đột)'
                : 'Phát hiện ${state.checkedWarnings.length} xung đột dị ứng',
            message: state.checkedWarnings.isEmpty
                ? 'Thực đơn phù hợp với danh sách dị ứng của lớp đang chọn.'
                : 'Cần điều chỉnh món ăn hoặc đánh dấu khay thay thế cho các bé sau.',
            details: state.checkedWarnings.isEmpty
                ? null
                : state.checkedWarnings
                      .take(8)
                      .map(
                        (w) =>
                            '• ${w.studentName}: dị ứng ${KitchenAllergenCatalog.label(w.allergenMatched)} — '
                            'món "${w.dishName}" (${KitchenMenuDay.dayLabel(w.dayOfWeek)})',
                      )
                      .join('\n'),
            detailsLabel: 'Xem danh sách xung đột',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (!isKitchenHelper && selectedClass != null) ...[
          AppButton(
            label: 'Tạo thực đơn tuần mới',
            icon: Icons.add_rounded,
            onPressed: busy
                ? null
                : () => showChefMenuEditorSheet(
                    context,
                    bloc: bloc,
                    classroomId: selectedClass.id,
                    classroomName: selectedClass.name,
                    dishes: state.dishes,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (state.menus.isEmpty)
          AppCard(
            child: Text(
              'Lớp ${selectedClass?.name ?? ''} chưa có thực đơn tuần nào.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final menu in state.menus) ...[
            _WeeklyMenuCard(
              menu: menu,
              classrooms: state.classrooms,
              dishes: state.dishes,
              isKitchenHelper: isKitchenHelper,
              busy: busy,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}

class _DietaryAlertBanner extends StatelessWidget {
  const _DietaryAlertBanner({required this.alerts});

  final ClassroomAllergySummary alerts;

  @override
  Widget build(BuildContext context) {
    final blocked = alerts.blockedAllergens.map(KitchenAllergenCatalog.label).join(', ');
    final details = alerts.alerts
        .take(5)
        .map(
          (student) =>
              '• ${student.studentName}: ${student.allergies.map((a) => KitchenAllergenCatalog.label(a.allergen)).join(', ')}'
              '${student.medicalNote.isNotEmpty ? ' · ${student.medicalNote}' : ''}',
        )
        .join('\n');

    return LucianInlineAlert(
      tone: LucianAlertTone.danger,
      icon: Icons.no_meals_rounded,
      title: 'Cảnh báo dị ứng lớp ${alerts.classroomName} (${alerts.count} học sinh)',
      message: blocked.isEmpty
          ? 'Có ${alerts.count} học sinh cần theo dõi chế độ ăn riêng.'
          : 'Nhóm dị nguyên cần loại trừ: $blocked.',
      details: details.isEmpty ? null : details,
      detailsLabel: 'Danh sách học sinh dị ứng',
    );
  }
}

class _WeeklyMenuCard extends StatelessWidget {
  const _WeeklyMenuCard({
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
                    body: _MenuDayBreakdown(day: day),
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
  const _MenuDayBreakdown({required this.day});

  final KitchenMenuDay day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lunchMain = day.lunch.mainDishes.map((e) => e.dishName).join(', ');
    final lunchSoup = day.lunch.soupDishes.map((e) => e.dishName).join(', ');
    final snack = day.afternoonSnack.summaryText;
    final lines = [
      ('Sáng', day.breakfast.summaryText.isEmpty ? '—' : day.breakfast.summaryText),
      ('Trưa chính', lunchMain.isEmpty ? '—' : lunchMain),
      if (lunchSoup.isNotEmpty) ('Canh trưa', lunchSoup),
      if (snack.isNotEmpty) ('Xế chiều', snack),
    ];

    return Column(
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
      ],
    );
  }
}
