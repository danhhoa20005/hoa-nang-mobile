import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/guard_gate_entities.dart';
import '../../domain/entities/guard_params.dart';
import '../bloc/guard_gate_pickup_bloc.dart';
import 'guard_otp_cards.dart';
import 'guard_pickup_sheets.dart';

/// Phân đoạn 3 của Tab 2: Kiểm tra mã QR đón trẻ (`POST /guard/qr/resolve`) và
/// tạo / xác thực mã OTP đón hộ (`POST /pickups/pickup-otp`, `.../verify`).
class GuardQrOtpTab extends StatefulWidget {
  const GuardQrOtpTab({super.key, required this.state});

  final GuardGatePickupState state;

  @override
  State<GuardQrOtpTab> createState() => _GuardQrOtpTabState();
}

class _GuardQrOtpTabState extends State<GuardQrOtpTab> {
  final _qrCtrl = TextEditingController();
  final _pickerNameCtrl = TextEditingController();
  final _pickerPhoneCtrl = TextEditingController();
  final _pickerRelationCtrl = TextEditingController();
  final _pickerIdLast4Ctrl = TextEditingController();
  final _pickerPlateCtrl = TextEditingController();
  final _otpCodeCtrl = TextEditingController();

  String _selectedStudentId = '';

  @override
  void dispose() {
    _qrCtrl.dispose();
    _pickerNameCtrl.dispose();
    _pickerPhoneCtrl.dispose();
    _pickerRelationCtrl.dispose();
    _pickerIdLast4Ctrl.dispose();
    _pickerPlateCtrl.dispose();
    _otpCodeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<GuardGatePickupBloc>();
    final state = widget.state;
    final theme = Theme.of(context);
    final students = state.students;
    if (_selectedStudentId.isEmpty && students.isNotEmpty) {
      _selectedStudentId = students.first.id;
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kiểm tra mã QR tại cổng', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                'Nhập hoặc dán mã QR lịch đón (PICKUP:...) hoặc mã thẻ học sinh (STUDENT:...).',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: 'Mã QR / Mã thẻ',
                controller: _qrCtrl,
                hint: 'VD: PICKUP:A1B2C3D4 hoặc HS001',
                prefixIcon: Icons.qr_code_scanner_rounded,
                textCapitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: 'Kiểm tra mã QR',
                icon: Icons.search_rounded,
                loading: state.isSubmitting,
                onPressed: state.isSubmitting ? null : () => bloc.add(GuardGateQrResolved(_qrCtrl.text)),
              ),
              if (state.qrResult != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _QrResultCard(result: state.qrResult!, bloc: bloc, busy: state.isSubmitting),
              ],
            ],
          ),
        ),
        const AppSectionHeader(title: 'OTP đón hộ cho người chưa ủy quyền'),
        if (state.verifiedOtpPickup != null)
          GuardVerifiedOtpPickupCard(record: state.verifiedOtpPickup!, bloc: bloc, busy: state.isSubmitting)
        else if (state.otpChallenge != null)
          GuardOtpVerifyCard(
            challenge: state.otpChallenge!,
            otpCtrl: _otpCodeCtrl,
            busy: state.isSubmitting,
            onVerify: () =>
                bloc.add(GuardGateOtpVerified(challengeId: state.otpChallenge!.challengeId, otp: _otpCodeCtrl.text)),
            onReset: () {
              _otpCodeCtrl.clear();
              bloc.add(const GuardGateOtpReset());
            },
          )
        else
          GuardOtpRequestCard(
            students: students,
            selectedStudentId: _selectedStudentId,
            onSelectStudent: (id) => setState(() => _selectedStudentId = id),
            nameCtrl: _pickerNameCtrl,
            phoneCtrl: _pickerPhoneCtrl,
            relationCtrl: _pickerRelationCtrl,
            idLast4Ctrl: _pickerIdLast4Ctrl,
            plateCtrl: _pickerPlateCtrl,
            busy: state.isSubmitting,
            onSubmit: () {
              if (_selectedStudentId.isEmpty ||
                  _pickerNameCtrl.text.trim().isEmpty ||
                  _pickerPhoneCtrl.text.trim().isEmpty) {
                return;
              }
              bloc.add(
                GuardGateOtpRequested(
                  GuardRequestOtpParams(
                    studentId: _selectedStudentId,
                    fullName: _pickerNameCtrl.text,
                    phone: _pickerPhoneCtrl.text,
                    relationship: _pickerRelationCtrl.text,
                    identityCardLast4: _pickerIdLast4Ctrl.text,
                    vehiclePlate: _pickerPlateCtrl.text,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _QrResultCard extends StatelessWidget {
  const _QrResultCard({required this.result, required this.bloc, required this.busy});

  final GuardQrResolveResult result;
  final GuardGatePickupBloc bloc;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (result.isPickup && result.pickup != null) {
      final rec = result.pickup!;
      return Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer, borderRadius: AppRadius.input),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppCardHeader(
              title: Text('Lịch đón: ${rec.studentName}', style: theme.textTheme.titleSmall),
              subtitle: Text('Người đón: ${rec.picker.fullName} · ${rec.className}', style: theme.textTheme.bodySmall),
              trailing: const AppStatusChip(label: 'Hợp lệ', tone: StatusTone.success, dense: true),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Đối chiếu & xác nhận giao trẻ',
              icon: Icons.verified_user_rounded,
              loading: busy,
              onPressed: busy ? null : () => showGuardConfirmPickupSheet(context, bloc: bloc, record: rec),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: theme.colorScheme.surfaceContainer, borderRadius: AppRadius.input),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppCardHeader(
            title: Text(result.studentName, style: theme.textTheme.titleSmall),
            subtitle: Text('${result.studentCode} · ${result.className}', style: theme.textTheme.bodySmall),
            trailing: AppStatusChip(
              label: result.gateStatus == 'arrival'
                  ? 'Đã vào trường'
                  : result.gateStatus == 'departure'
                  ? 'Đã bàn giao'
                  : 'Chưa qua cổng',
              tone: result.gateStatus == 'arrival' ? StatusTone.info : StatusTone.neutral,
              dense: true,
            ),
          ),
          if (result.gateStatus == 'not_recorded') ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: 'Ghi nhận bé đến cổng',
              icon: Icons.login_rounded,
              loading: busy,
              onPressed: busy
                  ? null
                  : () => bloc.add(
                      GuardGateArrivalRecorded(
                        studentId: result.studentId,
                        studentName: result.studentName,
                        method: 'qr',
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
