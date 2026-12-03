import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_device_mappings_sheet.dart';
import 'hr_shared_widgets.dart';

/// Phân đoạn 3 của Tab 3 — Tổng quan sinh trắc học, thiết bị, sự kiện chưa ánh xạ & ánh xạ khuôn mặt.
class HrBiometricsTab extends StatelessWidget {
  const HrBiometricsTab({super.key, required this.state});

  final HrAttendanceState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
    final overview = state.biometricOverview;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (overview != null) ...[
          HrKpiGrid(
            items: [
              HrKpiItem(
                label: 'Thiết bị chấm công',
                value: '${overview.totalDevices}',
                icon: Icons.devices_other_rounded,
                tone: StatusTone.primary,
              ),
              HrKpiItem(
                label: 'Hồ sơ có khuôn mặt',
                value: '${overview.withBiometricFaceCount}/${overview.activeWithCodeCount}',
                icon: Icons.face_rounded,
                tone: StatusTone.success,
              ),
              HrKpiItem(
                label: 'Slot đã nạp máy',
                value: '${overview.storedOnDevicesCount}/${overview.totalSlotCapacity}',
                icon: Icons.memory_rounded,
                tone: StatusTone.info,
              ),
              HrKpiItem(
                label: 'Chưa khớp hồ sơ',
                value: '${overview.unmatchedOnDevicesCount}',
                icon: Icons.link_off_rounded,
                tone: overview.unmatchedOnDevicesCount > 0 ? StatusTone.warning : StatusTone.success,
              ),
            ],
          ),
        ],
        const AppSectionHeader(title: 'Danh sách thiết bị', topPadding: AppSpacing.md),
        if (state.devices.isEmpty)
          const AppEmptyState(
            title: 'Chưa có thiết bị chấm công',
            message: 'Quản trị trường sẽ khai báo máy Hikvision/chấm công để HR ánh xạ nhân sự.',
            icon: Icons.devices_other_rounded,
          )
        else
          for (final dev in state.devices) ...[
            _DeviceCard(device: dev, onOpenMappings: () => _openMappings(context, bloc, dev)),
            const SizedBox(height: AppSpacing.xs),
          ],
        const AppSectionHeader(title: 'Sự kiện quét chưa ánh xạ', topPadding: AppSpacing.md),
        if (state.unmappedEvents.isEmpty)
          const AppCard(child: Text('Tất cả sự kiện quét từ thiết bị đã được ánh xạ đầy đủ.'))
        else
          for (final ev in state.unmappedEvents) ...[
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: AppCardHeader(
                title: Text(
                  'ID máy: ${ev.externalPersonId}',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  'Thiết bị ${ev.deviceCode} · ${ev.authenticationMethod} · ${Formatters.dateTime(ev.occurredAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                trailing: const AppStatusChip(label: 'Chưa ánh xạ', tone: StatusTone.warning, dense: true),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }

  void _openMappings(BuildContext context, HrAttendanceBloc bloc, BiometricDevice device) {
    bloc.add(HrDeviceMappingsRequested(device.id));
    showHrDeviceMappingsSheet(
      context,
      bloc: bloc,
      device: device,
      candidates: state.biometricOverview?.quickLinkCandidates ?? const [],
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onOpenMappings});

  final BiometricDevice device;
  final VoidCallback onOpenMappings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (statusLabel, statusTone) = HrStatusDisplay.deviceStatus(device.status);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(device.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            subtitle: Text(
              '${device.deviceCode} · ${device.campus}${device.location.isNotEmpty ? ' · ${device.location}' : ''}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            trailing: AppStatusChip(label: statusLabel, tone: statusTone, dense: true),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Bộ nhớ: ${device.currentStoredUsers}/${device.maxUserCapacity} người · '
            '${device.currentStoredFaces} khuôn mặt · Chưa ánh xạ: ${device.unmappedCount}',
            style: theme.textTheme.bodySmall,
          ),
          if (device.lastSeenAt != null) ...[
            const SizedBox(height: 2),
            Text(
              'Kết nối gần nhất: ${Formatters.dateTime(device.lastSeenAt)}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: onOpenMappings,
            icon: const Icon(Icons.link_rounded, size: 16),
            label: const Text('Quản lý ánh xạ khuôn mặt / ID máy'),
          ),
        ],
      ),
    );
  }
}
