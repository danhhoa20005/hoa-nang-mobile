import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../l10n/gen/app_localizations.dart';
import '../../domain/entities/care_entities.dart';

/// Phạm vi gợi ý nhập nhanh: sổ chung cả lớp (`classroom`) tách biệt với nhật ký riêng từng bé (`personal`).
enum CareQuickScope { classroom, personal }

/// Định dạng nhãn thời gian gửi & người ghi cho sổ chăm sóc, không bao giờ để thừa dấu `· ` khi thiếu tên người ghi.
String formatCareSentBanner(AppLocalizations l10n, {required DateTime? sentAt, required String recordedByName}) {
  final author = recordedByName.trim();
  if (sentAt != null && author.isNotEmpty) {
    return l10n.dailyCareSentInfo(Formatters.time(sentAt), author);
  }
  if (sentAt != null) {
    return l10n.dailyCareSentAt(Formatters.time(sentAt));
  }
  if (author.isNotEmpty) {
    return l10n.dailyCareRecordedBy(author);
  }
  return l10n.ptUpChatSentConfirmed;
}

/// Danh sách gợi ý nhập nhanh song ngữ theo mục & phạm vi (`T-07`, `T-08`).
///
/// SAFETY: Tuyệt đối KHÔNG có giá trị mặc định `"Bình thường"` / `"Normal"`;
/// chỉ chèn vào ô văn bản khi giáo viên chủ động chạm chọn.
List<String> careQuickSuggestions(AppLocalizations l10n, CareField field, CareQuickScope scope) {
  return switch ((scope, field)) {
    (CareQuickScope.classroom, CareField.meals) => [
      l10n.ptUpCareQuickClassMeals1,
      l10n.ptUpCareQuickClassMeals2,
      l10n.ptUpCareQuickClassMeals3,
    ],
    (CareQuickScope.classroom, CareField.sleep) => [l10n.ptUpCareQuickClassSleep1, l10n.ptUpCareQuickClassSleep2],
    (CareQuickScope.classroom, CareField.activities) => [
      l10n.ptUpCareQuickClassAct1,
      l10n.ptUpCareQuickClassAct2,
      l10n.ptUpCareQuickClassAct3,
    ],
    (CareQuickScope.classroom, CareField.health) => [l10n.ptUpCareQuickClassHealth1, l10n.ptUpCareQuickClassHealth2],
    (CareQuickScope.personal, CareField.meals) => [
      l10n.ptUpCareQuickPersonalMeals1,
      l10n.ptUpCareQuickPersonalMeals2,
      l10n.ptUpCareQuickPersonalMeals3,
    ],
    (CareQuickScope.personal, CareField.sleep) => [
      l10n.ptUpCareQuickPersonalSleep1,
      l10n.ptUpCareQuickPersonalSleep2,
      l10n.ptUpCareQuickPersonalSleep3,
    ],
    (CareQuickScope.personal, CareField.activities) => [l10n.ptUpCareQuickPersonalAct1, l10n.ptUpCareQuickPersonalAct2],
    (CareQuickScope.personal, CareField.health) => [
      l10n.ptUpCareQuickPersonalHealth1,
      l10n.ptUpCareQuickPersonalHealth2,
    ],
  };
}

/// Nối cụm gợi ý vào [controller] trong giới hạn [kCareFieldMaxLength] (`1000` ký tự) và phát [onChanged].
void appendCareQuickSuggestion({
  required TextEditingController controller,
  required String suggestion,
  ValueChanged<String>? onChanged,
}) {
  final cleanSuggestion = suggestion.trim();
  if (cleanSuggestion.isEmpty) return;
  final current = controller.text.trimRight();
  if (current.length >= kCareFieldMaxLength) return;

  final String candidate;
  if (current.isEmpty) {
    candidate = cleanSuggestion;
  } else if (current.endsWith('.') || current.endsWith(';') || current.endsWith('\n')) {
    candidate = '$current $cleanSuggestion';
  } else {
    candidate = '$current; $cleanSuggestion';
  }

  final next = candidate.length <= kCareFieldMaxLength
      ? candidate
      : candidate.substring(0, kCareFieldMaxLength).trimRight();
  if (next == controller.text) return;

  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: next.length),
  );
  onChanged?.call(next);
}

/// Dải chip gợi ý nhập nhanh cho 1 mục chăm sóc (`T-07`, `T-08`).
class CareQuickChips extends StatelessWidget {
  const CareQuickChips({
    super.key,
    required this.field,
    required this.scope,
    required this.controller,
    this.enabled = true,
    this.onChanged,
  });

  final CareField field;
  final CareQuickScope scope;
  final TextEditingController controller;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = careQuickSuggestions(l10n, field, scope);
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        children: [
          for (final item in suggestions)
            ActionChip(
              materialTapTargetSize: MaterialTapTargetSize.padded,
              visualDensity: VisualDensity.standard,
              label: Text(item),
              onPressed: enabled
                  ? () => appendCareQuickSuggestion(controller: controller, suggestion: item, onChanged: onChanged)
                  : null,
            ),
        ],
      ),
    );
  }
}
