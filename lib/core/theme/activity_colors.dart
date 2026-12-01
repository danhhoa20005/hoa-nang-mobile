import 'package:flutter/material.dart';

/// Cặp màu nền – chữ/icon cho từng nhóm hoạt động mầm non đồng bộ bảng màu pastel Web Khoa.
///
/// NOTE: Màu pastel chỉ hỗ trợ nhận diện nhóm hoạt động; mọi cảnh báo an toàn
/// (dị ứng, bàn giao, mất quyền) BẮT BUỘC dùng [SemanticColors] từ `app_colors.dart`.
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

/// ThemeExtension chứa 6 cặp màu hoạt động mầm non đạt chuẩn WCAG 2.2 AA trên Light/Dark.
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
    meal: ActivityTone(container: Color(0xFFFFF1E3), foreground: Color(0xFF9A460E)),
    sleep: ActivityTone(container: Color(0xFFF1ECFE), foreground: Color(0xFF5C3DA8)),
    care: ActivityTone(container: Color(0xFFE5F7EE), foreground: Color(0xFF1D6E4C)),
    learning: ActivityTone(container: Color(0xFFE8F0FF), foreground: Color(0xFF2B4DB8)),
    attendance: ActivityTone(container: Color(0xFFFFF6DC), foreground: Color(0xFF85500A)),
    emotion: ActivityTone(container: Color(0xFFFDEBF0), foreground: Color(0xFFA33155)),
  );

  static const dark = ActivityColors(
    meal: ActivityTone(container: Color(0xFF4D3122), foreground: Color(0xFFFFE1C9)),
    sleep: ActivityTone(container: Color(0xFF392F59), foreground: Color(0xFFEAE1FF)),
    care: ActivityTone(container: Color(0xFF1D4235), foreground: Color(0xFFD6F6E7)),
    learning: ActivityTone(container: Color(0xFF253761), foreground: Color(0xFFDCE8FF)),
    attendance: ActivityTone(container: Color(0xFF4A3C1E), foreground: Color(0xFFFFF0C2)),
    emotion: ActivityTone(container: Color(0xFF4D2939), foreground: Color(0xFFFFD9E6)),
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
