import 'package:flutter/material.dart';

/// Tông pastel cho các ô truy cập nhanh theo phong cách mầm non Hoa Nắng.
enum QuickTileTone { mint, peach, lavender, rose, sky, aqua, pink, periwinkle }

/// Bộ ba màu (nền ô pastel, nền huy hiệu biểu tượng, màu biểu tượng) theo sáng/tối.
typedef PastelTileStyle = ({Color tileBg, Color iconBg, Color iconFg});

/// Bảng màu nguồn theo đặc tả thiết kế Hoa Nắng (parent emerald-teal, teacher indigo).
abstract final class AppPalette {
  static const parentPrimary = Color(0xFF0E9476);
  static const parentContainer = Color(0xFFDEF6EC);
  static const parentDeep = Color(0xFF075948);
  static const teacherPrimary = Color(0xFF355FD0);
  static const teacherContainer = Color(0xFFE6EEFF);
  static const teacherDeep = Color(0xFF214094);

  // Nền trời nhạt thoáng mắt (storybook airy sky-whisper).
  static const background = Color(0xFFF3F8FC);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF15284B);
  static const textMuted = Color(0xFF5A6B82);
  static const border = Color(0xFFE1ECF6);
  static const cardShadow = Color(0x162A5380);
  static const dockShadow = Color(0x1415284B);

  static const success = Color(0xFF188C57);
  static const warning = Color(0xFFA35F12);
  static const error = Color(0xFFC43442);
  static const info = Color(0xFF2B7CE9);

  // Dark mode
  static const darkBackground = Color(0xFF0F1622);
  static const darkSurface = Color(0xFF182232);
  static const darkSurfaceHigh = Color(0xFF222E42);
  static const darkText = Color(0xFFEAF0F7);
  static const darkMuted = Color(0xFFA0AFC4);
  static const darkBorder = Color(0xFF2B394D);

  /// Màu nhấn Hoa Nắng, hero sky-meadow và thẻ Hôm nay của bé.
  static const brandSun = Color(0xFFF5B841);
  static const badgeRed = Color(0xFFEF4444);
  static const heartRose = Color(0xFFE54D73);
  static const linkBlue = Color(0xFF2574E8);

  static const parentHeroGradientLight = [Color(0xFFBCE4FF), Color(0xFFDDF2FF), Color(0xFFF3F8FC)];
  static const parentHeroGradientDark = [Color(0xFF13263B), Color(0xFF172C42), Color(0xFF0F1622)];
  static const teacherHeroGradientLight = [Color(0xFFD2E1FF), Color(0xFFE8F0FF), Color(0xFFF3F8FC)];
  static const teacherHeroGradientDark = [Color(0xFF17213E), Color(0xFF1B2848), Color(0xFF0F1622)];

  static const todayRibbonLight = [Color(0xFFFFFBF2), Color(0xFFFFF5E5)];
  static const todayRibbonDark = [Color(0xFF24241E), Color(0xFF1D2230)];
  static const todayRibbonBorderLight = Color(0xFFF7E7CE);
  static const todayRibbonBorderDark = Color(0xFF39362A);

  static const exploreBannerTextLight = Color(0xFF8C254B);
  static const exploreBannerTextDark = Color(0xFFFFD6E4);
  static const exploreBannerScrimLight = Color(0xEBFFFFFF);
  static const exploreBannerScrimDark = Color(0xE6162233);

  static const calendarCoral = Color(0xFFEF5350);
  static const calendarGreen = Color(0xFF22B573);
  static const calendarBlue = Color(0xFF3B8CF6);
  static const calendarAmber = Color(0xFFF59A3D);

  static const avatarLightTones = [
    (Color(0xFFF6DDBD), Color(0xFF80532E)),
    (Color(0xFFD9E3FC), Color(0xFF345BC5)),
    (Color(0xFFF6DFE5), Color(0xFF93435E)),
    (Color(0xFFD9EFE4), Color(0xFF27775C)),
    (Color(0xFFEEE9FF), Color(0xFF7451A7)),
  ];

  static const avatarDarkTones = [
    (Color(0xFF473522), Color(0xFFF6D4A8)),
    (Color(0xFF233252), Color(0xFFBCD0FF)),
    (Color(0xFF4B2734), Color(0xFFF7C3D3)),
    (Color(0xFF1E3E33), Color(0xFFA7E7CA)),
    (Color(0xFF342950), Color(0xFFD7C8FF)),
  ];

  /// Trả về bộ màu pastel đồng nhất sáng/tối cho ô truy cập nhanh & huy hiệu tròn.
  static PastelTileStyle quickTile(QuickTileTone tone, {required bool isDark}) {
    if (isDark) {
      return switch (tone) {
        QuickTileTone.mint => (tileBg: const Color(0xFF153629), iconBg: const Color(0xFF22A06B), iconFg: Colors.white),
        QuickTileTone.peach => (tileBg: const Color(0xFF3A2A15), iconBg: const Color(0xFFD9832B), iconFg: Colors.white),
        QuickTileTone.lavender => (
          tileBg: const Color(0xFF2B2145),
          iconBg: const Color(0xFF7E57E6),
          iconFg: Colors.white,
        ),
        QuickTileTone.rose => (tileBg: const Color(0xFF3D1E2A), iconBg: const Color(0xFFD84E77), iconFg: Colors.white),
        QuickTileTone.sky => (tileBg: const Color(0xFF172C47), iconBg: const Color(0xFF3580E8), iconFg: Colors.white),
        QuickTileTone.aqua => (tileBg: const Color(0xFF133631), iconBg: const Color(0xFF189984), iconFg: Colors.white),
        QuickTileTone.pink => (tileBg: const Color(0xFF3B1E32), iconBg: const Color(0xFFCE4692), iconFg: Colors.white),
        QuickTileTone.periwinkle => (
          tileBg: const Color(0xFF1C284A),
          iconBg: const Color(0xFF4A6EE0),
          iconFg: Colors.white,
        ),
      };
    }
    return switch (tone) {
      QuickTileTone.mint => (tileBg: const Color(0xFFE4F8EE), iconBg: const Color(0xFF22BE77), iconFg: Colors.white),
      QuickTileTone.peach => (tileBg: const Color(0xFFFFF2DF), iconBg: const Color(0xFFF69A3D), iconFg: Colors.white),
      QuickTileTone.lavender => (
        tileBg: const Color(0xFFF1E9FF),
        iconBg: const Color(0xFF9364F7),
        iconFg: Colors.white,
      ),
      QuickTileTone.rose => (tileBg: const Color(0xFFFFEAF1), iconBg: const Color(0xFFF2638B), iconFg: Colors.white),
      QuickTileTone.sky => (tileBg: const Color(0xFFE7F3FF), iconBg: const Color(0xFF3C8EF7), iconFg: Colors.white),
      QuickTileTone.aqua => (tileBg: const Color(0xFFE3F7F1), iconBg: const Color(0xFF19AD92), iconFg: Colors.white),
      QuickTileTone.pink => (tileBg: const Color(0xFFFCEBF6), iconBg: const Color(0xFFE656A6), iconFg: Colors.white),
      QuickTileTone.periwinkle => (
        tileBg: const Color(0xFFEBF0FF),
        iconBg: const Color(0xFF5378F4),
        iconFg: Colors.white,
      ),
    };
  }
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
