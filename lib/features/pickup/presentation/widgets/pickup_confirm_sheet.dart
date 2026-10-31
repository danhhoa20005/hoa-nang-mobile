import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/pickup_record.dart';

/// Khung xác nhận bàn giao trẻ dành cho Giáo viên (`PATCH /api/pickups/:id/confirm`).
class PickupConfirmSheet extends StatefulWidget {
  const PickupConfirmSheet({
    super.key,
    required this.record,
    required this.onConfirm,
  });

  final PickupRecord record;
  final void Function(
    String confirmationNote,
    bool photoCompared,
    bool vehicleCompared,
  )
  onConfirm;

  /// Mở bảng xác nhận bàn giao trẻ dưới dạng ModalBottomSheet.
  static Future<void> show(
    BuildContext context, {
    required PickupRecord record,
    required void Function(
      String confirmationNote,
      bool photoCompared,
      bool vehicleCompared,
    )
    onConfirm,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      builder: (_) => PickupConfirmSheet(record: record, onConfirm: onConfirm),
    );
  }

  @override
  State<PickupConfirmSheet> createState() => _PickupConfirmSheetState();
}

class _PickupConfirmSheetState extends State<PickupConfirmSheet> {
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        bottomInset + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Xác nhận bàn giao học sinh',
            style: AppTextStyles.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Học sinh: ${widget.record.studentName}\nNgười đón: ${widget.record.pickerFullName} (${widget.record.pickerRelationship})',
            style: AppTextStyles.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Ghi chú bàn giao (tùy chọn)',
              hintText: 'Đã kiểm tra thông tin người đón và biển số xe...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            onPressed: () {
              final note = _noteController.text.trim();
              Navigator.of(context).pop();
              widget.onConfirm(note, true, true);
            },
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Đã đối chiếu ảnh & xe — Xác nhận bàn giao'),
          ),
        ],
      ),
    );
  }
}
