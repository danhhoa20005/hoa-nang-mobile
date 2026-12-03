import 'package:flutter/material.dart';

/// ThemeExtension chuẩn **Duolingo × Hoa Nắng v7.0**:
/// cung cấp bảng màu nút nổi 3D đáy cứng, thanh tiến độ Feather/Mask Green, viền Swan/Slate và màu liên kết Macaw.
@immutable
class TactileTheme extends ThemeExtension<TactileTheme> {
  const TactileTheme({
    required this.brandFace,
    required this.brandFaceTop,
    required this.onBrandFace,
    required this.brandDepth,
    required this.actionStrong,
    required this.onActionStrong,
    required this.secondaryDepth,
    required this.dangerFace,
    required this.onDangerFace,
    required this.dangerDepth,
    required this.disabledFace,
    required this.onDisabledFace,
    required this.linkText,
    required this.outlineSubtle,
    required this.outlineInteractive,
    required this.progressTrack,
    required this.progressFill,
    required this.progressHighlight,
    required this.cardShadow,
    required this.heroStart,
    required this.heroEnd,
    required this.heroTeacherStart,
    required this.heroTeacherEnd,
    required this.sunGlow,
    required this.sunSurface,
  });

  static const light = TactileTheme(
    brandFace: Color(0xFF357D00),
    brandFaceTop: Color(0xFF46A302),
    onBrandFace: Color(0xFFFFFFFF),
    brandDepth: Color(0xFF255900),
    actionStrong: Color(0xFF0073B1),
    onActionStrong: Color(0xFFFFFFFF),
    secondaryDepth: Color(0xFFE5E5E5),
    dangerFace: Color(0xFFCC2222),
    onDangerFace: Color(0xFFFFFFFF),
    dangerDepth: Color(0xFF9E1616),
    disabledFace: Color(0xFFE5E5E5),
    onDisabledFace: Color(0xFF636363),
    linkText: Color(0xFF0073B1),
    outlineSubtle: Color(0xFFE5E5E5),
    outlineInteractive: Color(0xFF777777),
    progressTrack: Color(0xFFE5E5E5),
    progressFill: Color(0xFF58CC02),
    progressHighlight: Color(0xFF89E219),
    cardShadow: Color(0xFFE5E5E5),
    heroStart: Color(0xFF58CC02),
    heroEnd: Color(0xFF46A302),
    heroTeacherStart: Color(0xFF1CB0F6),
    heroTeacherEnd: Color(0xFF1899D6),
    sunGlow: Color(0xFFFFC800),
    sunSurface: Color(0xFFFFF8D6),
  );

  static const dark = TactileTheme(
    brandFace: Color(0xFF58CC02),
    brandFaceTop: Color(0xFF78D926),
    onBrandFace: Color(0xFF131F24),
    brandDepth: Color(0xFF46A302),
    actionStrong: Color(0xFF49C0F8),
    onActionStrong: Color(0xFF131F24),
    secondaryDepth: Color(0xFF37464F),
    dangerFace: Color(0xFFFF6B6B),
    onDangerFace: Color(0xFF2B0606),
    dangerDepth: Color(0xFFD93636),
    disabledFace: Color(0xFF263740),
    onDisabledFace: Color(0xFF9EB3BF),
    linkText: Color(0xFF49C0F8),
    outlineSubtle: Color(0xFF37464F),
    outlineInteractive: Color(0xFF7C929E),
    progressTrack: Color(0xFF37464F),
    progressFill: Color(0xFF58CC02),
    progressHighlight: Color(0xFF89E219),
    cardShadow: Color(0xFF0A1216),
    heroStart: Color(0xFF1C3A16),
    heroEnd: Color(0xFF244C1B),
    heroTeacherStart: Color(0xFF122F42),
    heroTeacherEnd: Color(0xFF19425B),
    sunGlow: Color(0xFFFFC800),
    sunSurface: Color(0xFF2B2412),
  );

  final Color brandFace;
  final Color brandFaceTop;
  final Color onBrandFace;
  final Color brandDepth;
  final Color actionStrong;
  final Color onActionStrong;
  final Color secondaryDepth;
  final Color dangerFace;
  final Color onDangerFace;
  final Color dangerDepth;
  final Color disabledFace;
  final Color onDisabledFace;
  final Color linkText;
  final Color outlineSubtle;
  final Color outlineInteractive;
  final Color progressTrack;
  final Color progressFill;
  final Color progressHighlight;
  final Color cardShadow;
  final Color heroStart;
  final Color heroEnd;
  final Color heroTeacherStart;
  final Color heroTeacherEnd;
  final Color sunGlow;
  final Color sunSurface;

  @override
  TactileTheme copyWith({
    Color? brandFace,
    Color? brandFaceTop,
    Color? onBrandFace,
    Color? brandDepth,
    Color? actionStrong,
    Color? onActionStrong,
    Color? secondaryDepth,
    Color? dangerFace,
    Color? onDangerFace,
    Color? dangerDepth,
    Color? disabledFace,
    Color? onDisabledFace,
    Color? linkText,
    Color? outlineSubtle,
    Color? outlineInteractive,
    Color? progressTrack,
    Color? progressFill,
    Color? progressHighlight,
    Color? cardShadow,
    Color? heroStart,
    Color? heroEnd,
    Color? heroTeacherStart,
    Color? heroTeacherEnd,
    Color? sunGlow,
    Color? sunSurface,
  }) => TactileTheme(
    brandFace: brandFace ?? this.brandFace,
    brandFaceTop: brandFaceTop ?? this.brandFaceTop,
    onBrandFace: onBrandFace ?? this.onBrandFace,
    brandDepth: brandDepth ?? this.brandDepth,
    actionStrong: actionStrong ?? this.actionStrong,
    onActionStrong: onActionStrong ?? this.onActionStrong,
    secondaryDepth: secondaryDepth ?? this.secondaryDepth,
    dangerFace: dangerFace ?? this.dangerFace,
    onDangerFace: onDangerFace ?? this.onDangerFace,
    dangerDepth: dangerDepth ?? this.dangerDepth,
    disabledFace: disabledFace ?? this.disabledFace,
    onDisabledFace: onDisabledFace ?? this.onDisabledFace,
    linkText: linkText ?? this.linkText,
    outlineSubtle: outlineSubtle ?? this.outlineSubtle,
    outlineInteractive: outlineInteractive ?? this.outlineInteractive,
    progressTrack: progressTrack ?? this.progressTrack,
    progressFill: progressFill ?? this.progressFill,
    progressHighlight: progressHighlight ?? this.progressHighlight,
    cardShadow: cardShadow ?? this.cardShadow,
    heroStart: heroStart ?? this.heroStart,
    heroEnd: heroEnd ?? this.heroEnd,
    heroTeacherStart: heroTeacherStart ?? this.heroTeacherStart,
    heroTeacherEnd: heroTeacherEnd ?? this.heroTeacherEnd,
    sunGlow: sunGlow ?? this.sunGlow,
    sunSurface: sunSurface ?? this.sunSurface,
  );

  @override
  TactileTheme lerp(ThemeExtension<TactileTheme>? other, double t) {
    if (other is! TactileTheme) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return TactileTheme(
      brandFace: l(brandFace, other.brandFace),
      brandFaceTop: l(brandFaceTop, other.brandFaceTop),
      onBrandFace: l(onBrandFace, other.onBrandFace),
      brandDepth: l(brandDepth, other.brandDepth),
      actionStrong: l(actionStrong, other.actionStrong),
      onActionStrong: l(onActionStrong, other.onActionStrong),
      secondaryDepth: l(secondaryDepth, other.secondaryDepth),
      dangerFace: l(dangerFace, other.dangerFace),
      onDangerFace: l(onDangerFace, other.onDangerFace),
      dangerDepth: l(dangerDepth, other.dangerDepth),
      disabledFace: l(disabledFace, other.disabledFace),
      onDisabledFace: l(onDisabledFace, other.onDisabledFace),
      linkText: l(linkText, other.linkText),
      outlineSubtle: l(outlineSubtle, other.outlineSubtle),
      outlineInteractive: l(outlineInteractive, other.outlineInteractive),
      progressTrack: l(progressTrack, other.progressTrack),
      progressFill: l(progressFill, other.progressFill),
      progressHighlight: l(progressHighlight, other.progressHighlight),
      cardShadow: l(cardShadow, other.cardShadow),
      heroStart: l(heroStart, other.heroStart),
      heroEnd: l(heroEnd, other.heroEnd),
      heroTeacherStart: l(heroTeacherStart, other.heroTeacherStart),
      heroTeacherEnd: l(heroTeacherEnd, other.heroTeacherEnd),
      sunGlow: l(sunGlow, other.sunGlow),
      sunSurface: l(sunSurface, other.sunSurface),
    );
  }
}
