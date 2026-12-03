import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_inputs.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/hn_management_layout.dart';
import '../../../../core/widgets/lucian_checklist_card.dart';
import '../../../../core/widgets/lucian_inline_alert.dart';
import '../../domain/entities/kitchen_safety_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_food_sample_sheets.dart';
import 'chef_kitchen_history_sheet.dart';
import 'chef_safety_step_sheet.dart';

/// Nhánh 1 của Tab 3: Kiểm thực 3 bước (**Lucian #014**), cảnh báo khóa 24h (**Lucian #072**) & Sổ lưu mẫu.
class ChefSafetyTab extends StatelessWidget {
  const ChefSafetyTab({super.key, required this.state, this.now});

  final ChefSafetyInventoryState state;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final sem = context.semantic;
    final clockNow = now ?? DateTime.now();
    final todayKey = SchoolTime.todayKey(clockNow);
    final selectedDate = SchoolTime.parseDateKey(state.dateKey) ?? SchoolTime.now(clockNow);
    final isToday = state.dateKey == todayKey;
    final safetyDay = state.safetyDay;
    final busy = state.submitStatus == SubmitStatus.submitting;

    final readyMeals = KitchenMealSlot.values.where((slot) => safetyDay?.inspectionFor(slot)?.stage == 'ready').length;
    final lockedSamples = state.foodSamples.where((s) => s.isActiveForAction && !s.canDisposeNormal(clockNow)).length;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppDateSelector(
            date: selectedDate,
            onChanged: (d) => bloc.add(ChefSafetyInventoryLoaded(dateKey: SchoolTime.dateKey(d))),
          ),
          const SizedBox(height: AppSpacing.sm),
          HnStatStrip(
            items: [
              HnStatItem(
                label: 'Đạt 3 bước',
                value: '$readyMeals/${KitchenMealSlot.values.length}',
                accentColor: sem.success,
              ),
              HnStatItem(label: 'Mẫu lưu', value: '${state.foodSamples.length}', accentColor: sem.info),
              HnStatItem(
                label: 'Khóa 24h',
                value: '$lockedSamples',
                accentColor: lockedSamples > 0 ? sem.warning : theme.colorScheme.onSurface,
              ),
            ],
          ),
          if (state.hasPartialLoadErrors) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: 'Một phần dữ liệu ATTP/kho chưa tải đủ',
              message: 'Không tải được: ${state.partialLoadErrors.join(', ')}.',
              action: AppButton(
                label: 'Thử lại',
                icon: Icons.refresh_rounded,
                variant: AppButtonVariant.outlined,
                expand: false,
                onPressed: () => bloc.add(const ChefSafetyInventoryRefreshed()),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Lịch sử bếp (kiểm thực · mẫu 24h · kho · đối soát)',
            icon: Icons.history_rounded,
            variant: AppButtonVariant.outlined,
            onPressed: () => showChefKitchenHistorySheet(
              context,
              initialTab: KitchenHistoryTab.inspections,
              initialDateKey: state.dateKey,
            ),
          ),
          if ((safetyDay?.missingMenus ?? 0) > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.warning,
              title: 'Thiếu thực đơn công bố trong ngày',
              message: 'Còn ${safetyDay!.missingMenus} lớp chưa có thực đơn công bố cho ngày này.',
            ),
          ],
          if (lockedSamples > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            LucianInlineAlert(
              tone: LucianAlertTone.info,
              icon: Icons.lock_clock_rounded,
              title: 'Khóa hủy mẫu trước 24 giờ',
              message:
                  'Hiện có $lockedSamples mẫu thức ăn đang trong thời hạn lưu mẫu bắt buộc 24 giờ; '
                  'chỉ có thể niêm phong hoặc gửi xét nghiệm trước thời hạn.',
            ),
          ],
          const AppSectionHeader(title: 'Kiểm thực 3 bước theo bữa'),
          for (final slot in KitchenMealSlot.values) ...[
            _MealInspectionCard(
              slot: slot,
              inspection: safetyDay?.inspectionFor(slot),
              expectedDishes: safetyDay?.expectedDishesFor(slot) ?? const [],
              allergyConflicts: safetyDay?.allergyConflictsFor(slot) ?? 0,
              isToday: isToday,
              busy: busy,
              onTapStep: (step) => showChefSafetyStepSheet(
                context,
                bloc: bloc,
                mealType: slot,
                step: step,
                existing: safetyDay?.inspectionFor(slot),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppSectionHeader(
            title: 'Sổ lưu mẫu thức ăn 24h (${state.foodSamples.length})',
            actionLabel: isToday ? '+ Lưu mẫu mới' : null,
            onAction: isToday && !busy
                ? () => showCreateFoodSampleSheet(context, bloc: bloc, safetyDay: safetyDay, now: clockNow)
                : null,
          ),
          if (state.foodSamples.isEmpty)
            AppCard(
              child: Text(
                'Chưa có mẫu thức ăn nào được ghi nhận.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            for (final sample in state.foodSamples) ...[
              _FoodSampleCard(
                sample: sample,
                now: clockNow,
                busy: busy,
                onDispose: () => showDisposeFoodSampleSheet(context, bloc: bloc, sample: sample, now: clockNow),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _MealInspectionCard extends StatelessWidget {
  const _MealInspectionCard({
    required this.slot,
    required this.inspection,
    required this.expectedDishes,
    required this.allergyConflicts,
    required this.isToday,
    required this.busy,
    required this.onTapStep,
  });

  final KitchenMealSlot slot;
  final KitchenFoodInspection? inspection;
  final List<String> expectedDishes;
  final int allergyConflicts;
  final bool isToday;
  final bool busy;
  final ValueChanged<int> onTapStep;

  @override
  Widget build(BuildContext context) {
    final sem = context.semantic;
    final s1Done = inspection?.step1?.passed ?? false;
    final s2Done = inspection?.step2?.passed ?? false;
    final s3Done = inspection?.step3?.passed ?? false;

    bool canEdit(int step) => !busy && isToday && (inspection == null ? step == 1 : inspection!.canEditStep(step));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LucianChecklistCard(
          title: slot.label,
          subtitle: expectedDishes.isEmpty ? 'Chưa có món trong thực đơn công bố' : expectedDishes.join(' · '),
          allDoneSubtitle: 'Hoàn tất đủ 3 bước kiểm thực · Sẵn sàng chia suất',
          items: [
            LucianChecklistItem(
              id: '${slot.name}-1',
              title: s1Done ? 'B1 · Nguyên liệu (Đạt)' : 'B1 · Nguyên liệu đầu vào',
              subtitle: 'Nguồn gốc, bao bì & cảm quan nguyên liệu tươi mới',
              completed: s1Done,
              tag: s1Done ? 'Đạt' : (canEdit(1) ? 'Kiểm tra' : 'Khóa'),
              tagColor: s1Done ? sem.success : sem.info,
              onTap: canEdit(1) ? () => onTapStep(1) : null,
            ),
            LucianChecklistItem(
              id: '${slot.name}-2',
              title: s2Done ? 'B2 · Chế biến (Đạt)' : 'B2 · Quá trình chế biến',
              subtitle: 'Vệ sinh bếp, dụng cụ, tách sống-chín & nhiệt độ nấu',
              completed: s2Done,
              tag: s2Done ? 'Đạt' : (canEdit(2) ? 'Kiểm tra' : 'Chờ B1'),
              tagColor: s2Done ? sem.success : sem.warning,
              onTap: canEdit(2) ? () => onTapStep(2) : null,
            ),
            LucianChecklistItem(
              id: '${slot.name}-3',
              title: s3Done ? 'B3 · Chia suất (Đạt)' : 'B3 · Trước khi chia suất & ăn',
              subtitle: 'Cảm quan món chín, khử khuẩn khay & đã lưu mẫu 24h',
              completed: s3Done,
              tag: s3Done ? 'Đạt' : (canEdit(3) ? 'Kiểm tra' : 'Chờ B2'),
              tagColor: s3Done ? sem.success : Theme.of(context).colorScheme.primary,
              onTap: canEdit(3) ? () => onTapStep(3) : null,
            ),
          ],
        ),
        if (allergyConflicts > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          LucianInlineAlert(
            tone: LucianAlertTone.danger,
            title: '$allergyConflicts xung đột dị ứng cần xử lý trước B3',
            message: 'Kiểm tra thực đơn ${slot.label.toLowerCase()} và ghi nhận món thay thế cho bé dị ứng.',
          ),
        ],
      ],
    );
  }
}

class _FoodSampleCard extends StatelessWidget {
  const _FoodSampleCard({required this.sample, required this.now, required this.busy, required this.onDispose});

  final KitchenFoodSample sample;
  final DateTime now;
  final bool busy;
  final VoidCallback onDispose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remaining = sample.remainingUntil24h(now);
    final canDisposeNormal = sample.canDisposeNormal(now);
    final statusTone = switch (sample.status) {
      'disposed_normal' => StatusTone.success,
      'investigating' => StatusTone.warning,
      'sent_to_lab' => StatusTone.danger,
      _ => canDisposeNormal ? StatusTone.info : StatusTone.primary,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(sample.dishName, style: theme.textTheme.titleMedium),
            subtitle: Text(
              '${sample.sampleCode} · ${KitchenMealSlot.labelFor(sample.mealType)} · '
              '${sample.sampleWeightGram.round()}${sample.sampleUnit} · ${sample.storageTemperature}°C (${sample.storageFridge})',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: sample.statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (sample.storedAt != null)
                AppStatusChip(
                  label: 'Lưu: ${Formatters.dateTime(sample.storedAt)}',
                  tone: StatusTone.neutral,
                  icon: Icons.schedule_rounded,
                  dense: true,
                ),
              if (sample.isActiveForAction)
                AppStatusChip(
                  label: formatSample24hRemaining(remaining),
                  tone: canDisposeNormal ? StatusTone.success : StatusTone.warning,
                  icon: canDisposeNormal ? Icons.lock_open_rounded : Icons.lock_clock_rounded,
                  dense: true,
                ),
            ],
          ),
          if (sample.isActiveForAction) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: canDisposeNormal ? 'Hủy mẫu sau 24h / Xử lý' : 'Niêm phong / Gửi xét nghiệm (khóa hủy 24h)',
              icon: canDisposeNormal ? Icons.delete_sweep_outlined : Icons.shield_outlined,
              variant: canDisposeNormal ? AppButtonVariant.primary : AppButtonVariant.outlined,
              expand: false,
              onPressed: busy ? null : onDispose,
            ),
          ],
        ],
      ),
    );
  }
}
