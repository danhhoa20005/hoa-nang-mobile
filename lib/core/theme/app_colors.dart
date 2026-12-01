import 'package:flutter/material.dart';

import 'activity_colors.dart';

export 'activity_colors.dart';

/// Tông pastel cho các ô truy cập nhanh theo bảng màu hoạt động Hoa Nắng × Web Khoa.
enum QuickTileTone { mint, peach, lavender, rose, sky, aqua, pink, periwinkle }

/// Bộ ba màu (nền ô pastel, nền huy hiệu biểu tượng, màu biểu tượng) theo sáng/tối.
typedef PastelTileStyle = ({Color tileBg, Color iconBg, Color iconFg});

/// Bảng màu Hoa Nắng School đồng bộ trực tiếp với Web Frontend nhánh Khoa (`frontend/src/index.css`)
/// kết hợp sắc pastel 3D Clay Cartoon thân thiện mầm non (`design-system/tokens.json`).
///
/// NOTE: Phụ huynh dùng điểm nhấn Xanh Hoàng Gia Web Khoa (`#3F59D1` / `#9BB3FF`);
/// Giáo viên dùng Xanh Ngọc Mầm Non (`#1E6F54` / `#7FDDB4`). Toàn bộ 39 cặp màu được
/// kiểm chứng độ tương phản WCAG 2.2 AA trong `sunny_garden_tokens_test.dart`.
abstract final class AppPalette {
  // Primary (Parent — xanh hoàng gia đồng bộ Web Khoa) & Secondary (Teacher — xanh ngọc mầm non)
  static const parentPrimary = Color(0xFF3F59D1);
  static const parentContainer = Color(0xFFE8EDFF);
  static const parentDeep = Color(0xFF2A41AC);
  static const teacherPrimary = Color(0xFF1E6F54);
  static const teacherContainer = Color(0xFFE5F7EE);
  static const teacherDeep = Color(0xFF165942);

  // Dark role primaries (đêm chàm sâu dịu mắt — đồng bộ Web Khoa)
  static const darkParentPrimary = Color(0xFF9BB3FF);
  static const darkParentOnPrimary = Color(0xFF131B3E);
  static const darkParentContainer = Color(0xFF2A3768);
  static const darkParentOnContainer = Color(0xFFE5ECFF);
  static const darkTeacherPrimary = Color(0xFF7FDDB4);
  static const darkTeacherOnPrimary = Color(0xFF0E2B1F);
  static const darkTeacherContainer = Color(0xFF1C4436);
  static const darkTeacherOnContainer = Color(0xFFD7F7E8);

  // Light surfaces & ink (nền mây xanh nhẹ Web Khoa `#F6F8FF`, chữ chàm `#1F2A48`)
  static const background = Color(0xFFF6F8FF);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFEDF1FF);
  static const textPrimary = Color(0xFF1F2A48);
  static const textMuted = Color(0xFF52607D);
  static const border = Color(0xFFE4EBF8);
  static const outlineInteractive = Color(0xFF7C8AA8);
  static const focusRing = Color(0xFF3F59D1);
  static const disabledContainer = Color(0xFFEAEEF7);
  static const disabledText = Color(0xFF52607D);
  static const scrimLight = Color(0x66000000);
  static const cardShadow = Color(0x12304A85);
  static const dockShadow = Color(0x18304A85);

  // Semantic status (Light — WCAG 2.2 AA)
  static const success = Color(0xFF1D6E4C);
  static const warning = Color(0xFF8A530D);
  static const error = Color(0xFFB83242);
  static const info = Color(0xFF2B4DB8);

  // Dark surfaces & ink (twilight indigo)
  static const darkBackground = Color(0xFF151B2E);
  static const darkSurface = Color(0xFF1F2740);
  static const darkSurfaceHigh = Color(0xFF283354);
  static const darkText = Color(0xFFF4F7FF);
  static const darkMuted = Color(0xFFBAC6E4);
  static const darkBorder = Color(0xFF344064);
  static const darkOutlineInteractive = Color(0xFF8A99BF);
  static const darkFocusRing = Color(0xFF9BB3FF);
  static const darkDisabledContainer = Color(0xFF29324E);
  static const darkDisabledText = Color(0xFFAEBBD9);
  static const scrimDark = Color(0x99000000);

  /// Màu nhấn trang trí Hoa Nắng (chỉ trang trí, không đặt chữ trắng trực tiếp lên `#F7B93E`).
  static const brandSun = Color(0xFFF7B93E);
  static const badgeRed = Color(0xFFDC3B4C);
  static const heartRose = Color(0xFFE0577B);
  static const linkBlue = Color(0xFF3F59D1);

  // Hero gradients bầu trời nhẹ chuyển mềm vào nền mây `#F6F8FF`
  static const parentHeroGradientLight = [Color(0xFFEAF1FF), Color(0xFFF3F6FF), Color(0xFFF6F8FF)];
  static const parentHeroGradientDark = [Color(0xFF1D2747), Color(0xFF19213B), Color(0xFF151B2E)];
  static const teacherHeroGradientLight = [Color(0xFFE5F6EF), Color(0xFFF1FBF6), Color(0xFFF6F8FF)];
  static const teacherHeroGradientDark = [Color(0xFF18302B), Color(0xFF17272B), Color(0xFF151B2E)];

  static const todayRibbonLight = [Color(0xFFFFFFFF), Color(0xFFF3F6FF)];
  static const todayRibbonDark = [Color(0xFF232C48), Color(0xFF1E263F)];
  static const todayRibbonBorderLight = Color(0xFFE4EBF8);
  static const todayRibbonBorderDark = Color(0xFF344064);

  static const exploreBannerTextLight = Color(0xFF1F2A48);
  static const exploreBannerTextDark = Color(0xFFF4F7FF);
  static const exploreBannerScrimLight = Color(0xEBF6F8FF);
  static const exploreBannerScrimDark = Color(0xE6151B2E);

  static const calendarCoral = Color(0xFFB83242);
  static const calendarGreen = Color(0xFF1E6F54);
  static const calendarBlue = Color(0xFF3F59D1);
  static const calendarAmber = Color(0xFF8A530D);

  static const avatarLightTones = [
    (Color(0xFFE8EDFF), Color(0xFF2A41AC)),
    (Color(0xFFE5F7EE), Color(0xFF1D6E4C)),
    (Color(0xFFF1ECFE), Color(0xFF5C3DA8)),
    (Color(0xFFFFF1E3), Color(0xFF9A460E)),
    (Color(0xFFFDEBF0), Color(0xFFA33155)),
  ];

  static const avatarDarkTones = [
    (Color(0xFF2A3768), Color(0xFFE5ECFF)),
    (Color(0xFF1D4235), Color(0xFFD6F6E7)),
    (Color(0xFF392F59), Color(0xFFEAE1FF)),
    (Color(0xFF4D3122), Color(0xFFFFE1C9)),
    (Color(0xFF4D2939), Color(0xFFFFD9E6)),
  ];

  /// Trả về bộ màu pastel đồng nhất sáng/tối ánh xạ trực tiếp từ bảng hoạt động Web Khoa.
  static PastelTileStyle quickTile(QuickTileTone tone, {required bool isDark}) {
    final activities = isDark ? ActivityColors.dark : ActivityColors.light;
    final status = isDark ? SemanticColors.dark : SemanticColors.light;
    final pair = switch (tone) {
      QuickTileTone.mint => activities.care,
      QuickTileTone.peach => activities.meal,
      QuickTileTone.lavender => activities.sleep,
      QuickTileTone.rose => activities.emotion,
      QuickTileTone.sky => activities.learning,
      QuickTileTone.aqua => ActivityTone(container: status.successContainer, foreground: status.success),
      QuickTileTone.pink => activities.emotion,
      QuickTileTone.periwinkle => activities.attendance,
    };
    return (tileBg: pair.container, iconBg: isDark ? darkSurface : surface, iconFg: pair.foreground);
  }
}

/// Màu ngữ nghĩa (success/warning/error/info/neutral) đạt chuẩn WCAG 2.2 AA trên Light/Dark.
///
/// NOTE: Trạng thái không bao giờ chỉ biểu diễn bằng màu — luôn kèm icon và
/// nhãn chữ (`AppStatusChip`).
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
    success: Color(0xFF1D6E4C),
    successContainer: Color(0xFFE5F7EE),
    warning: Color(0xFF8A530D),
    warningContainer: Color(0xFFFFF5D6),
    danger: Color(0xFFB83242),
    dangerContainer: Color(0xFFFDECEF),
    info: Color(0xFF2B4DB8),
    infoContainer: Color(0xFFE8F0FF),
    neutral: Color(0xFF52607D),
    neutralContainer: Color(0xFFEDF1FA),
    muted: AppPalette.textMuted,
    border: AppPalette.border,
  );

  static const dark = SemanticColors(
    success: Color(0xFFC2F2DC),
    successContainer: Color(0xFF1E4436),
    warning: Color(0xFFFFF0C2),
    warningContainer: Color(0xFF4A3C1E),
    danger: Color(0xFFFFD6DC),
    dangerContainer: Color(0xFF522731),
    info: Color(0xFFDCE8FF),
    infoContainer: Color(0xFF253761),
    neutral: Color(0xFFCED8F2),
    neutralContainer: Color(0xFF2B3554),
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
}
