import 'package:flutter/material.dart';

/// Cặp màu nền – chữ/icon cho 6 nhóm hoạt động mầm non **Duolingo × Hoa Nắng v7.0**.
///
/// NOTE: Màu hoạt động không đồng nhất với trạng thái nghiệp vụ; mọi cảnh báo an toàn
/// (dị ứng, bàn giao, mất quyền) BẮT BUỘC dùng `SemanticColors` từ `app_colors.dart`.
@immutable
class ActivityTone {
  const ActivityTone({required this.container, required this.foreground});

  final Color container;
  final Color foreground;

  static ActivityTone lerp(ActivityTone a, ActivityTone b, double t) => ActivityTone(
    container: Color.lerp(a.container, b.container, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
  );
}

/// ThemeExtension chứa 6 cặp màu hoạt động mầm non đạt chuẩn WCAG 2.2 AA trên Light/Dark
/// (đối soát 1:1 với `design-system/tokens.json` v7.0.0).
@immutable
class ActivityColors extends ThemeExtension<ActivityColors> {
  const ActivityColors({
    required this.meal,
    required this.sleep,
    required this.care,
    required this.learning,
    required this.attendance,
    required this.emotion,
  });

  static const light = ActivityColors(
    meal: ActivityTone(container: Color(0xFFFFECD2), foreground: Color(0xFF9C4100)),
    sleep: ActivityTone(container: Color(0xFFF3E4FF), foreground: Color(0xFF6B21A8)),
    care: ActivityTone(container: Color(0xFFD7FFB8), foreground: Color(0xFF225200)),
    learning: ActivityTone(container: Color(0xFFDDF4FF), foreground: Color(0xFF005F91)),
    attendance: ActivityTone(container: Color(0xFFFFF3B8), foreground: Color(0xFF7A4D00)),
    emotion: ActivityTone(container: Color(0xFFFFE3EA), foreground: Color(0xFFA81C48)),
  );

  static const dark = ActivityColors(
    meal: ActivityTone(container: Color(0xFF3F2612), foreground: Color(0xFFFFB86B)),
    sleep: ActivityTone(container: Color(0xFF2F1D45), foreground: Color(0xFFE0B8FF)),
    care: ActivityTone(container: Color(0xFF1C3A16), foreground: Color(0xFFA5ED6E)),
    learning: ActivityTone(container: Color(0xFF122F42), foreground: Color(0xFF7CE0FF)),
    attendance: ActivityTone(container: Color(0xFF3B2D0E), foreground: Color(0xFFFFD94A)),
    emotion: ActivityTone(container: Color(0xFF421928), foreground: Color(0xFFFFA3BE)),
  );

  final ActivityTone meal;
  final ActivityTone sleep;
  final ActivityTone care;
  final ActivityTone learning;
  final ActivityTone attendance;
  final ActivityTone emotion;

  @override
  ActivityColors copyWith({
    ActivityTone? meal,
    ActivityTone? sleep,
    ActivityTone? care,
    ActivityTone? learning,
    ActivityTone? attendance,
    ActivityTone? emotion,
  }) {
    return ActivityColors(
      meal: meal ?? this.meal,
      sleep: sleep ?? this.sleep,
      care: care ?? this.care,
      learning: learning ?? this.learning,
      attendance: attendance ?? this.attendance,
      emotion: emotion ?? this.emotion,
    );
  }

  @override
  ActivityColors lerp(ThemeExtension<ActivityColors>? other, double t) {
    if (other is! ActivityColors) return this;
    return ActivityColors(
      meal: ActivityTone.lerp(meal, other.meal, t),
      sleep: ActivityTone.lerp(sleep, other.sleep, t),
      care: ActivityTone.lerp(care, other.care, t),
      learning: ActivityTone.lerp(learning, other.learning, t),
      attendance: ActivityTone.lerp(attendance, other.attendance, t),
      emotion: ActivityTone.lerp(emotion, other.emotion, t),
    );
  }
}

extension ActivityColorsX on BuildContext {
  ActivityColors get activityColors => Theme.of(this).extension<ActivityColors>() ?? ActivityColors.light;
}
