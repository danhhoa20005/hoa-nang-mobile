import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_dialogs.dart';
import '../../../../core/widgets/app_states.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../bloc/hr_attendance_bloc.dart';
import 'hr_shared_widgets.dart';

/// Mở bottom sheet xem, thêm/cập nhật và xóa ánh xạ ID máy chấm công ↔ nhân sự / học sinh.
Future<void> showHrDeviceMappingsSheet(
  BuildContext context, {
  required HrAttendanceBloc bloc,
  required BiometricDevice device,
  required List<QuickLinkCandidate> candidates,
}) {
  return showAppBottomSheet<void>(
    context,
    builder: (_) => BlocProvider<HrAttendanceBloc>.value(
      value: bloc,
      child: _DeviceMappingsSheet(device: device, candidates: candidates),
    ),
  );
}

class _DeviceMappingsSheet extends StatefulWidget {
  const _DeviceMappingsSheet({required this.device, required this.candidates});

  final BiometricDevice device;
  final List<QuickLinkCandidate> candidates;

  @override
  State<_DeviceMappingsSheet> createState() => _DeviceMappingsSheetState();
}

class _DeviceMappingsSheetState extends State<_DeviceMappingsSheet> {
  final _externalIdCtrl = TextEditingController();
  final _subjectIdCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _subjectType = 'EMPLOYEE';
  QuickLinkCandidate? _selectedCandidate;
  String? _error;

  @override
  void dispose() {
    _externalIdCtrl.dispose();
    _subjectIdCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _save(HrAttendanceBloc bloc) {
    final extId = _externalIdCtrl.text.trim();
    final subjectId = _selectedCandidate?.effectiveMappingId ?? _subjectIdCtrl.text.trim();
    if (extId.isEmpty || subjectId.isEmpty) {
      setState(() => _error = 'Vui lòng nhập ID trên máy và chọn hồ sơ nhân sự/học sinh.');
      return;
    }
    setState(() => _error = null);
    bloc.add(
      HrDeviceMappingSaved(
        deviceId: widget.device.id,
        externalPersonId: extId,
        subjectType: _selectedCandidate?.subjectType ?? _subjectType,
        subjectId: subjectId,
        displayName: _selectedCandidate?.fullName ?? '',
        note: _noteCtrl.text.trim(),
      ),
    );
    _externalIdCtrl.clear();
    _noteCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HrAttendanceBloc>();
    final theme = Theme.of(context);
    final filteredCandidates = widget.candidates.where((c) => c.subjectType == _subjectType).toList(growable: false);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ánh xạ ID máy — ${widget.device.name}',
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (_error != null) ...[
            Text(_error!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
            const SizedBox(height: AppSpacing.xs),
          ],
          DropdownButtonFormField<String>(
            initialValue: _subjectType,
            decoration: const InputDecoration(labelText: 'Đối tượng ánh xạ'),
            items: const [
              DropdownMenuItem(value: 'EMPLOYEE', child: Text('Nhân sự (EMPLOYEE)')),
              DropdownMenuItem(value: 'STUDENT', child: Text('Học sinh (STUDENT)')),
            ],
            onChanged: (v) => setState(() {
              _subjectType = v ?? 'EMPLOYEE';
              _selectedCandidate = null;
            }),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Mã ID trên máy chấm công (externalPersonId) *', controller: _externalIdCtrl),
          const SizedBox(height: AppSpacing.xs),
          if (filteredCandidates.isNotEmpty)
            DropdownButtonFormField<QuickLinkCandidate?>(
              initialValue: _selectedCandidate,
              decoration: const InputDecoration(labelText: 'Chọn hồ sơ trên hệ thống *'),
              items: [
                for (final c in filteredCandidates)
                  DropdownMenuItem(
                    value: c,
                    child: Text('${c.fullName} (${c.personCode})', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _selectedCandidate = v),
            )
          else
            AppTextField(label: 'Mã đối tượng hệ thống (User/Student ObjectId) *', controller: _subjectIdCtrl),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(label: 'Ghi chú (tùy chọn)', controller: _noteCtrl),
          const SizedBox(height: AppSpacing.sm),
          AppButton(label: 'Lưu ánh xạ', icon: Icons.add_link_rounded, onPressed: () => _save(bloc)),
          const SizedBox(height: AppSpacing.md),
          Text('Danh sách ánh xạ hiện có', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.xs),
          BlocBuilder<HrAttendanceBloc, HrAttendanceState>(
            buildWhen: (p, c) => p.mappingsStatus != c.mappingsStatus || p.deviceMappings != c.deviceMappings,
            builder: (context, state) {
              if (state.mappingsStatus == LoadStatus.loading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state.deviceMappings.isEmpty) {
                return const AppEmptyState(title: 'Chưa có ánh xạ nào trên thiết bị này', icon: Icons.link_off_rounded);
              }
              return Column(
                children: [
                  for (final m in state.deviceMappings) ...[
                    AppCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ID ${m.externalPersonId} → ${m.displayName}',
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${HrStatusDisplay.biometricSubjectLabel(m.subjectType)}'
                                  '${m.personCode.isNotEmpty ? ' · ${m.personCode}' : ''}',
                                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          AppStatusChip(
                            label: m.subjectType == 'STUDENT' ? 'HS' : 'NV',
                            tone: StatusTone.info,
                            dense: true,
                          ),
                          IconButton(
                            tooltip: 'Xóa ánh xạ',
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              final ok = await showAppConfirmDialog(
                                context,
                                title: 'Xóa bản ghi ánh xạ',
                                message: 'Gỡ ánh xạ ID máy "${m.externalPersonId}" khỏi ${m.displayName}?',
                                confirmLabel: 'Xóa ánh xạ',
                                destructive: true,
                              );
                              if (ok && context.mounted) {
                                bloc.add(HrDeviceMappingDeleted(deviceId: widget.device.id, mappingId: m.id));
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
