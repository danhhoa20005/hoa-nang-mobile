import 'package:flutter/material.dart';

/// Bảng màu nguồn theo đặc tả thiết kế (parent teal, teacher indigo).
abstract final class AppPalette {
  static const parentPrimary = Color(0xFF087E71);
  static const parentContainer = Color(0xFFDDF4EA);
  static const parentDeep = Color(0xFF07584E);
  static const teacherPrimary = Color(0xFF345BC5);
  static const teacherContainer = Color(0xFFE8EEFF);
  static const teacherDeep = Color(0xFF24428F);

  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF182337);
  static const textMuted = Color(0xFF596779);
  static const border = Color(0xFFE3E8EF);

  static const success = Color(0xFF16794C);
  static const warning = Color(0xFFA35F12);
  static const error = Color(0xFFB52D3A);
  static const info = Color(0xFF2D6CB5);

  // Dark mode
  static const darkBackground = Color(0xFF0F1520);
  static const darkSurface = Color(0xFF182130);
  static const darkSurfaceHigh = Color(0xFF212C3D);
  static const darkText = Color(0xFFE7ECF3);
  static const darkMuted = Color(0xFFA2AEBF);
  static const darkBorder = Color(0xFF2C384A);
}

/// Màu ngữ nghĩa (success/warning/error/info) theo theme sáng/tối.
///
/// NOTE: Trạng thái không bao giờ chỉ biểu diễn bằng màu — luôn kèm icon và
/// nhãn chữ (AppStatusChip).
@immutable
class SemanticColors extends ThemeExtension<SemanticColors> {
  const SemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.muted,
    required this.border,
  });

  static const light = SemanticColors(
    success: AppPalette.success,
    successContainer: Color(0xFFE4F5E9),
    warning: Color(0xFF94540D),
    warningContainer: Color(0xFFFFF0D7),
    danger: AppPalette.error,
    dangerContainer: Color(0xFFFCE6E8),
    info: AppPalette.info,
    infoContainer: Color(0xFFE6EFFB),
    neutral: Color(0xFF5E6B7D),
    neutralContainer: Color(0xFFE8EDF4),
    muted: AppPalette.textMuted,
    border: AppPalette.border,
  );

  static const dark = SemanticColors(
    success: Color(0xFF7BD3A4),
    successContainer: Color(0xFF173A2A),
    warning: Color(0xFFF2BE73),
    warningContainer: Color(0xFF3D2C12),
    danger: Color(0xFFF2A0A8),
    dangerContainer: Color(0xFF45191F),
    info: Color(0xFF9CC2F2),
    infoContainer: Color(0xFF1B2D45),
    neutral: Color(0xFFB7C1CF),
    neutralContainer: Color(0xFF2A3546),
    muted: AppPalette.darkMuted,
    border: AppPalette.darkBorder,
  );

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color neutral;
  final Color neutralContainer;
  final Color muted;
  final Color border;

  @override
  SemanticColors copyWith() => this;

  @override
  SemanticColors lerp(ThemeExtension<SemanticColors>? other, double t) {
    if (other is! SemanticColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SemanticColors(
      success: l(success, other.success),
      successContainer: l(successContainer, other.successContainer),
      warning: l(warning, other.warning),
      warningContainer: l(warningContainer, other.warningContainer),
      danger: l(danger, other.danger),
      dangerContainer: l(dangerContainer, other.dangerContainer),
      info: l(info, other.info),
      infoContainer: l(infoContainer, other.infoContainer),
      neutral: l(neutral, other.neutral),
      neutralContainer: l(neutralContainer, other.neutralContainer),
      muted: l(muted, other.muted),
      border: l(border, other.border),
    );
  }
}

extension SemanticColorsX on BuildContext {
  SemanticColors get semantic => Theme.of(this).extension<SemanticColors>() ?? SemanticColors.light;
}
