import 'package:flutter/material.dart';

import 'tactile_theme.dart';

export 'activity_colors.dart';
export 'tactile_theme.dart';

/// Bảng màu chuẩn **Duolingo × Hoa Nắng v7.0** (đồng bộ 1:1 với `design-system/tokens.json`):
/// - Nền **Snow (`#FFFFFF`)** / **Polar (`#F7F7F7`)** tinh khiết, viền **Swan (`#E5E5E5`)** dày `2dp`
///   cùng đáy nổi tactile cứng không bóng mờ; Dark Mode dùng nền **Duolingo Night (`#131F24`)**
///   và thẻ **Slate (`#1B2A32`)** viền `#37464F`.
/// - Mực chữ **Eel (`#3C3C3C`, `11.03:1` AAA)** + phụ **Wolf (`#636363`, `5.61:1` AA+)**.
/// - Bộ 6 sắc màu đặc trưng Duolingo: **Feather Green (`#58CC02`)** / **Mask Green (`#89E219`)**
///   (nút Light Mode đạt `5.14:1` AA+ với `#357D00` + chữ trắng; Dark Mode dùng trực tiếp `#58CC02`
///   với chữ `#131F24` đạt `8.05:1` AAA), **Macaw Blue (`#1CB0F6` / `#0073B1`)**, **Bee Gold (`#FFC800`)**,
///   **Fox Orange (`#FF9600`)**, **Beetle Purple (`#CE82FF`)** và **Cardinal Red (`#FF4B4B` / `#CC2222`)**.
abstract final class AppPalette {
  // Primitives Duolingo × Hoa Nắng (1:1 với design-system/tokens.json v7.0.0)
  static const sproutLime = Color(0xFF89E219);
  static const sproutGreen = Color(0xFF58CC02);
  static const sproutVivid = Color(0xFF58CC02);
  static const green = Color(0xFF357D00);
  static const greenHighlight = Color(0xFF89E219);
  static const greenDepth = Color(0xFF255900);
  static const sun = Color(0xFFFFC800);
  static const sunFace = Color(0xFFFFDF59);
  static const sunGlow = Color(0xFFFFF8D6);
  static const blush = Color(0xFFFFA5B4);
  static const orange = Color(0xFFFF9600);
  static const sky = Color(0xFF1CB0F6);
  static const red = Color(0xFFFF4B4B);
  static const purple = Color(0xFFCE82FF);
  static const ink = Color(0xFF3C3C3C);

  // Tông viền & đáy nổi 3D chuẩn Duolingo (Feather, Macaw, Bee, Cardinal)
  static const featherGreen = Color(0xFF58CC02);
  static const featherDepth = Color(0xFF46A302);
  static const macawBlue = Color(0xFF1CB0F6);
  static const macawDepth = Color(0xFF1899D6);
  static const beeGold = Color(0xFFFFC800);
  static const beeDepth = Color(0xFFE5A800);
  static const cardinalRed = Color(0xFFFF4B4B);
  static const cardinalDepth = Color(0xFFEA2B2B);

  // Light semantic tokens — Snow & Swan (1:1 với design-system/tokens.json v7.0.0)
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF7F7F7);
  static const textPrimary = Color(0xFF3C3C3C);
  static const textSecondary = Color(0xFF636363);
  static const brandGreen = Color(0xFF357D00);
  static const onBrand = Color(0xFFFFFFFF);
  static const brandContainer = Color(0xFFD7FFB8);
  static const onBrandContainer = Color(0xFF225200);
  static const buttonDepth = Color(0xFF255900);
  static const actionStrong = Color(0xFF0073B1);
  static const onActionStrong = Color(0xFFFFFFFF);
  static const actionContainer = Color(0xFFDDF4FF);
  static const onActionContainer = Color(0xFF005F91);
  static const outlineSubtle = Color(0xFFE5E5E5);
  static const outlineInteractive = Color(0xFF777777);
  static const focusRing = Color(0xFF1291CE);
  static const linkText = Color(0xFF0073B1);
  static const danger = Color(0xFFC62020);
  static const dangerAction = Color(0xFFCC2222);
  static const dangerDepth = Color(0xFF9E1616);
  static const onDangerAction = Color(0xFFFFFFFF);
  static const disabledContainer = Color(0xFFE5E5E5);
  static const disabledText = Color(0xFF636363);
  static const scrimLight = Color(0x66131F24);

  // Dark semantic tokens — Duolingo Night #131F24 (1:1 với design-system/tokens.json v7.0.0)
  static const darkBackground = Color(0xFF131F24);
  static const darkSurface = Color(0xFF1B2A32);
  static const darkSurfaceSubtle = Color(0xFF202F36);
  static const darkText = Color(0xFFFFFFFF);
  static const darkTextSecondary = Color(0xFFB4C5CE);
  static const darkBrandGreen = Color(0xFF58CC02);
  static const darkOnBrand = Color(0xFF131F24);
  static const darkBrandContainer = Color(0xFF1C3A16);
  static const darkOnBrandContainer = Color(0xFFD7FFB8);
  static const darkButtonDepth = Color(0xFF46A302);
  static const darkActionStrong = Color(0xFF49C0F8);
  static const darkOnActionStrong = Color(0xFF131F24);
  static const darkActionContainer = Color(0xFF122F42);
  static const darkOnActionContainer = Color(0xFF7CE0FF);
  static const darkOutlineSubtle = Color(0xFF37464F);
  static const darkOutlineInteractive = Color(0xFF7C929E);
  static const darkFocusRing = Color(0xFFFFC800);
  static const darkLinkText = Color(0xFF49C0F8);
  static const darkDanger = Color(0xFFFF7B7B);
  static const darkDangerAction = Color(0xFFFF6B6B);
  static const darkDangerDepth = Color(0xFFD93636);
  static const darkOnDangerAction = Color(0xFF2B0606);
  static const darkDisabledContainer = Color(0xFF263740);
  static const darkDisabledText = Color(0xFF9EB3BF);
  static const scrimDark = Color(0xA6000000);

  static const badgeRed = Color(0xFFFF4B4B);

  // Tông chuyển sắc nền đầu trang minh họa bầu trời tán lá (`HnSunlitBackdrop`)
  static const backdropDawnStart = Color(0xFFE7F9C8);
  static const backdropDawnEnd = Color(0xFFFFF7D9);
  static const darkBackdropDawnStart = Color(0xFF193048);
  static const darkBackdropDawnEnd = Color(0xFF183635);
  static const backdropParentStart = Color(0xFFEAFAD0);
  static const backdropParentEnd = Color(0xFFFFF8DC);
  static const darkBackdropParentStart = Color(0xFF182E45);
  static const darkBackdropParentEnd = Color(0xFF183534);
  static const backdropTeacherStart = Color(0xFFE4F4FF);
  static const backdropTeacherEnd = Color(0xFFEBFAD2);
  static const darkBackdropTeacherStart = Color(0xFF172D46);
  static const darkBackdropTeacherEnd = Color(0xFF19353B);

  // Tông nghệ thuật màn khởi động chính thức (`SplashPage`)
  static const splashBackground = Color(0xFFEEFDE7);
  static const splashStickerGreen = Color(0xFF1C8E3A);
  static const splashStickerGreenTop = Color(0xFF39C152);
  static const splashStickerAmber = Color(0xFFF37000);
  static const splashStickerAmberTop = Color(0xFFFFB41F);
  static const splashTaglineInk = Color(0xFF1B522D);
  static const splashTaglineShadowDark = Color(0x88000000);
  static const splashTaglineShadowLight = Color(0xE6FFFFFF);

  // Bảng tông avatar 5 sắc Duolingo (đạt >= 5.7:1 trên cả Light và Dark)
  static const avatarLightTones = [
    (Color(0xFFD7FFB8), Color(0xFF225200)),
    (Color(0xFFDDF4FF), Color(0xFF005F91)),
    (Color(0xFFFFECD2), Color(0xFF9C4100)),
    (Color(0xFFF3E4FF), Color(0xFF6B21A8)),
    (Color(0xFFFFE3EA), Color(0xFFA81C48)),
  ];

  static const avatarDarkTones = [
    (Color(0xFF1C3A16), Color(0xFFA5ED6E)),
    (Color(0xFF122F42), Color(0xFF7CE0FF)),
    (Color(0xFF3F2612), Color(0xFFFFB86B)),
    (Color(0xFF2F1D45), Color(0xFFE0B8FF)),
    (Color(0xFF421928), Color(0xFFFFA3BE)),
  ];
}

/// Màu ngữ nghĩa (success/info/warning/danger/neutral) chuẩn Duolingo đạt WCAG 2.2 AA/AAA Light & Dark.
///
/// NOTE: Trạng thái không bao giờ chỉ biểu diễn bằng màu — luôn kèm icon và nhãn chữ (`AppStatusChip`).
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
    success: Color(0xFF225200),
    successContainer: Color(0xFFD7FFB8),
    warning: Color(0xFF7A4D00),
    warningContainer: Color(0xFFFFF3B8),
    danger: Color(0xFFA61C1C),
    dangerContainer: Color(0xFFFFDFE0),
    info: Color(0xFF005F91),
    infoContainer: Color(0xFFDDF4FF),
    neutral: Color(0xFF3C3C3C),
    neutralContainer: Color(0xFFF7F7F7),
    muted: AppPalette.textSecondary,
    border: AppPalette.outlineSubtle,
  );

  static const dark = SemanticColors(
    success: Color(0xFFA5ED6E),
    successContainer: Color(0xFF1C3A16),
    warning: Color(0xFFFFD94A),
    warningContainer: Color(0xFF3B2D0E),
    danger: Color(0xFFFFA3A6),
    dangerContainer: Color(0xFF42191D),
    info: Color(0xFF7CE0FF),
    infoContainer: Color(0xFF122F42),
    neutral: Color(0xFFFFFFFF),
    neutralContainer: Color(0xFF202F36),
    muted: AppPalette.darkTextSecondary,
    border: AppPalette.darkOutlineSubtle,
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
  SemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
    Color? neutral,
    Color? neutralContainer,
    Color? muted,
    Color? border,
  }) => SemanticColors(
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    danger: danger ?? this.danger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    info: info ?? this.info,
    infoContainer: infoContainer ?? this.infoContainer,
    neutral: neutral ?? this.neutral,
    neutralContainer: neutralContainer ?? this.neutralContainer,
    muted: muted ?? this.muted,
    border: border ?? this.border,
  );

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
  TactileTheme get tactile => Theme.of(this).extension<TactileTheme>() ?? TactileTheme.light;
}
