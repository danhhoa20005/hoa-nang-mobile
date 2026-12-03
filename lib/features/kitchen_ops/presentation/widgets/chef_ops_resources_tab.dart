import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/kitchen_ops_resource_entities.dart';
import '../bloc/chef_safety_inventory_bloc.dart';
import 'chef_requests_sheets.dart';
import 'chef_supplier_equipment_sheets.dart';

/// Nhánh 3 của Tab 3: Đề xuất bếp, Đề xuất mua sắm, Nhà cung cấp và Thiết bị bếp.
class ChefOpsResourcesTab extends StatelessWidget {
  const ChefOpsResourcesTab({super.key, required this.state, required this.isKitchenHelper});

  final ChefSafetyInventoryState state;
  final bool isKitchenHelper;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final theme = Theme.of(context);
    final busy = state.submitStatus == SubmitStatus.submitting;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, 96),
      children: [
        AppSectionHeader(
          title: 'Đề xuất nhà bếp (${state.kitchenRequests.length})',
          actionLabel: isKitchenHelper ? null : '+ Tạo đề xuất',
          onAction: isKitchenHelper || busy ? null : () => showCreateKitchenRequestSheet(context, bloc: bloc),
        ),
        if (state.kitchenRequests.isEmpty)
          AppCard(
            child: Text(
              'Chưa có phiếu đề xuất nhà bếp.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final req in state.kitchenRequests) ...[
            _KitchenRequestCard(req: req),
            const SizedBox(height: AppSpacing.xs),
          ],
        if (state.procurementAvailable) ...[
          AppSectionHeader(
            title: 'Đề xuất mua sắm (${state.procurementRequests.length})',
            actionLabel: isKitchenHelper ? null : '+ Đề xuất mua',
            onAction: isKitchenHelper || busy
                ? null
                : () => showCreateProcurementRequestSheet(context, bloc: bloc, catalogItems: state.procurementItems),
          ),
          if (state.procurementRequests.isEmpty)
            AppCard(
              child: Text(
                'Chưa có đề xuất mua sắm tập trung.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            for (final pr in state.procurementRequests) ...[
              _ProcurementRequestCard(req: pr),
              const SizedBox(height: AppSpacing.xs),
            ],
        ],
        AppSectionHeader(
          title: 'Nhà cung cấp (${state.suppliers.length})',
          actionLabel: isKitchenHelper ? null : '+ Thêm NCC',
          onAction: isKitchenHelper || busy ? null : () => showCreateSupplierSheet(context, bloc: bloc),
        ),
        if (state.suppliers.isEmpty)
          AppCard(
            child: Text(
              'Chưa có danh sách nhà cung cấp.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final sup in state.suppliers) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text('${sup.name} (${sup.code})', style: theme.textTheme.titleSmall),
                subtitle: Text(
                  '${sup.phone}${sup.contactPerson.isNotEmpty ? ' · ${sup.contactPerson}' : ''}'
                  '${sup.address.isNotEmpty ? '\n${sup.address}' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: AppStatusChip(
                  label: sup.status == 'active' ? 'Đang hợp tác' : sup.status,
                  tone: sup.status == 'active' ? StatusTone.success : StatusTone.neutral,
                  dense: true,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        AppSectionHeader(
          title: 'Thiết bị nhà bếp (${state.equipments.length})',
          actionLabel: isKitchenHelper ? null : '+ Thêm thiết bị',
          onAction: isKitchenHelper || busy ? null : () => showCreateEquipmentSheet(context, bloc: bloc),
        ),
        if (state.equipments.isEmpty)
          AppCard(
            child: Text(
              'Chưa có thiết bị nhà bếp được khai báo.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          )
        else
          for (final eq in state.equipments) ...[
            _EquipmentCard(equipment: eq, isKitchenHelper: isKitchenHelper, busy: busy),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _KitchenRequestCard extends StatelessWidget {
  const _KitchenRequestCard({required this.req});

  final KitchenRequest req;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = switch (req.status) {
      'approved' || 'completed' => StatusTone.success,
      'rejected' => StatusTone.danger,
      _ => StatusTone.warning,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(req.title, style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${req.requestCode} · ${KitchenRequest.typeLabel(req.requestType)} · ${Formatters.money(req.totalEstimatedCost)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: req.statusLabel, tone: tone, dense: true),
          ),
          if (req.approvalNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text('Phản hồi: ${req.approvalNotes}', style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _ProcurementRequestCard extends StatelessWidget {
  const _ProcurementRequestCard({required this.req});

  final KitchenProcurementRequest req;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = switch (req.status) {
      'approved_l2' || 'purchased' => StatusTone.success,
      'approved_l1' => StatusTone.info,
      'rejected' => StatusTone.danger,
      _ => StatusTone.warning,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: AppCardHeader(
        title: Text(
          req.items.isNotEmpty ? req.items.map((e) => '${e.itemName} (×${e.quantity})').join(', ') : req.reason,
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${req.reason} · Dự kiến ${Formatters.money(req.totalEstimatedCost)}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        trailing: AppStatusChip(label: req.statusLabel, tone: tone, dense: true),
      ),
    );
  }
}

class _EquipmentCard extends StatelessWidget {
  const _EquipmentCard({required this.equipment, required this.isKitchenHelper, required this.busy});

  final KitchenEquipment equipment;
  final bool isKitchenHelper;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = context.read<ChefSafetyInventoryBloc>();
    final tone = switch (equipment.condition) {
      'good' => StatusTone.success,
      'maintenance_needed' || 'repairing' => StatusTone.warning,
      'broken' => StatusTone.danger,
      _ => StatusTone.neutral,
    };

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text('${equipment.name} (${equipment.code})', style: theme.textTheme.titleSmall),
            subtitle: Text(
              '${KitchenEquipment.categoryLabel(equipment.category)} · ${equipment.location}'
              ' · ${equipment.maintenanceLogs.length} lần bảo dưỡng',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(
              label: KitchenEquipment.conditionLabel(equipment.condition),
              tone: tone,
              dense: true,
            ),
          ),
          if (!isKitchenHelper) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              label: 'Ghi nhật ký bảo dưỡng',
              icon: Icons.build_outlined,
              variant: AppButtonVariant.outlined,
              expand: false,
              onPressed: busy ? null : () => showEquipmentMaintenanceSheet(context, bloc: bloc, equipment: equipment),
            ),
          ],
        ],
      ),
    );
  }
}
