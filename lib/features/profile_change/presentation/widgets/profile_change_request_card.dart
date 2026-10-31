import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/school_date_utils.dart';
import '../../../../shared/widgets/app_key_value_row.dart';
import '../../../../shared/widgets/app_section_card.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../domain/entities/profile_change_request.dart';

/// Thẻ hiển thị một yêu cầu chỉnh sửa hồ sơ học sinh trong [ProfileChangeListForm].
///
/// Tái sử dụng [AppSectionCard], [AppStatusBadge] và [AppKeyValueRow] từ `lib/shared/widgets/`.
class ProfileChangeRequestCard extends StatelessWidget {
  const ProfileChangeRequestCard({super.key, required this.request});

  final ProfileChangeRequest request;

  String _fieldLabel(String key) {
    return switch (key) {
      'address' => 'Địa chỉ cư trú',
      'allergies' => 'Dị ứng',
      'disease' => 'Bệnh lý / tiền sử',
      'emergencyContact' => 'Liên hệ khẩn cấp',
      'fullName' => 'Họ và tên',
      _ => key,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppSectionCard(
      title:
          'Yêu cầu ngày ${SchoolDateUtils.formatVietnameseDateTime(request.createdAt)}',
      icon: Icons.edit_note_rounded,
      iconColor: AppColors.primary,
      trailing: AppStatusBadge.fromStatus(
        status: request.status,
        label: request.statusLabel,
      ),
      children: [
        for (final entry in request.changes.entries)
          AppKeyValueRow(label: _fieldLabel(entry.key), value: entry.value),
        if (request.reviewNote.trim().isNotEmpty)
          AppKeyValueRow(
            label: 'Phản hồi nhà trường',
            value: request.reviewNote,
          ),
      ],
    );
  }
}
