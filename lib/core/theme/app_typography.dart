import 'package:flutter/material.dart';

/// Thang kiểu chữ ngữ nghĩa chuẩn **Hoa Nắng Micro Design Standard v1.0** (`design-system/tokens.json` v7.1.0).
///
/// Nguồn sự thật duy nhất cho toàn bộ 16 semantic text style và ánh xạ tường minh toàn bộ 15 slot
/// của Flutter [TextTheme] (tránh kế thừa ngầm định của Material 2021).
/// - Mọi cỡ chữ là logical size ở mức scaling mặc định; không clamp hay tắt `TextScaler`.
/// - Weight dùng đúng 5 file Nunito đã bundle (`400`, `500`, `600`, `700`, `800`).
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.display,
    required this.pageTitle,
    required this.section,
    required this.subpageTitle,
    required this.appBarTitle,
    required this.cardTitle,
    required this.bodyEmphasis,
    required this.body,
    required this.rowTitle,
    required this.formLabel,
    required this.button,
    required this.supporting,
    required this.smallLabel,
    required this.caption,
    required this.tab,
    required this.financial,
  });

  static const String fontFamily = 'Nunito';

  /// Cỡ chữ tối thiểu cho nội dung đọc thông thường của Hoa Nắng (`12sp`).
  static const double minRoutineTextSize = 12;

  /// Cỡ chữ tối thiểu cho nội dung thân bài nghiệp vụ dài (`16sp`).
  static const double minBodySize = 16;

  factory AppTypography.forColor(Color color) {
    TextStyle style(double size, double lineHeight, FontWeight weight, {double letterSpacing = 0}) => TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );

    return AppTypography(
      display: style(32, 40, FontWeight.w800),
      pageTitle: style(28, 36, FontWeight.w800, letterSpacing: -0.3),
      section: style(22, 30, FontWeight.w800),
      subpageTitle: style(21, 28, FontWeight.w800, letterSpacing: -0.15),
      appBarTitle: style(19, 26, FontWeight.w800, letterSpacing: -0.2),
      cardTitle: style(18, 25, FontWeight.w800),
      bodyEmphasis: style(17, 25, FontWeight.w700),
      body: style(16, 24, FontWeight.w400),
      rowTitle: style(16, 24, FontWeight.w700),
      formLabel: style(16, 24, FontWeight.w600),
      button: style(16, 22, FontWeight.w800, letterSpacing: 0.2),
      supporting: style(14, 20, FontWeight.w500),
      smallLabel: style(14, 20, FontWeight.w600),
      caption: style(12, 18, FontWeight.w600),
      tab: style(12, 16, FontWeight.w700),
      financial: style(26, 34, FontWeight.w800),
    );
  }

  /// Welcome / Splash / Hero (`32/40`, w800).
  final TextStyle display;

  /// Tiêu đề trang chính (`28/36`, w800, tracking `-0.3`).
  final TextStyle pageTitle;

  /// Tiêu đề nhóm nội dung lớn (`22/30`, w800).
  final TextStyle section;

  /// Tiêu đề trang con (`21/28`, w800, tracking `-0.15`).
  final TextStyle subpageTitle;

  /// Tiêu đề AppBar chuẩn (`19/26`, w800, tracking `-0.2`).
  final TextStyle appBarTitle;

  /// Tiêu đề thẻ chính (`18/25`, w800).
  final TextStyle cardTitle;

  /// Thông tin chính cần nhấn (`17/25`, w700).
  final TextStyle bodyEmphasis;

  /// Nội dung chính, chat, mô tả (`16/24`, w400).
  final TextStyle body;

  /// Tên học sinh / tiêu đề hàng danh sách (`16/24`, w700).
  final TextStyle rowTitle;

  /// Nhãn trường nhập liệu (`16/24`, w600).
  final TextStyle formLabel;

  /// Nhãn nút CTA / hành động (`16/22`, w800, tracking `0.2`).
  final TextStyle button;

  /// Mô tả phụ, metadata rõ ràng (`14/20`, w500).
  final TextStyle supporting;

  /// Chip lọc, bảng, nhãn phụ (`14/20`, w600).
  final TextStyle smallLabel;

  /// Thời gian, chú thích phụ (`12/18`, w600).
  final TextStyle caption;

  /// Nhãn thanh điều hướng dưới (`12/16`, w700).
  final TextStyle tab;

  /// Tổng tiền, KPI quan trọng (`26/34`, w800).
  final TextStyle financial;

  /// Ánh xạ tường minh đủ 15 slot của [TextTheme] trên nền `Typography.material2021().black`
  /// (giữ tương thích metric/baseline hiện hữu với bộ golden v7.0.0 và không bỏ sót slot mặc định nào).
  TextTheme toTextTheme() {
    final color = body.color;
    final base = Typography.material2021().black.apply(fontFamily: fontFamily, bodyColor: color, displayColor: color);
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: display.fontSize,
        height: display.height,
        fontWeight: display.fontWeight,
      ),
      displayMedium: base.displayMedium?.copyWith(
        fontSize: display.fontSize,
        height: display.height,
        fontWeight: display.fontWeight,
      ),
      displaySmall: base.displaySmall?.copyWith(
        fontSize: display.fontSize,
        height: display.height,
        fontWeight: display.fontWeight,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: pageTitle.fontSize,
        height: pageTitle.height,
        fontWeight: pageTitle.fontWeight,
        letterSpacing: pageTitle.letterSpacing,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: pageTitle.fontSize,
        height: pageTitle.height,
        fontWeight: pageTitle.fontWeight,
        letterSpacing: pageTitle.letterSpacing,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: subpageTitle.fontSize,
        height: subpageTitle.height,
        fontWeight: subpageTitle.fontWeight,
        letterSpacing: subpageTitle.letterSpacing,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: section.fontSize,
        height: section.height,
        fontWeight: section.fontWeight,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: cardTitle.fontSize,
        height: cardTitle.height,
        fontWeight: cardTitle.fontWeight,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: rowTitle.fontSize,
        height: rowTitle.height,
        fontWeight: rowTitle.fontWeight,
      ),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: body.fontSize, height: body.height, fontWeight: body.fontWeight),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: supporting.fontSize,
        height: supporting.height,
        fontWeight: supporting.fontWeight,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: caption.fontSize,
        height: caption.height,
        fontWeight: caption.fontWeight,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: button.fontSize,
        height: button.height,
        fontWeight: button.fontWeight,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: smallLabel.fontSize,
        height: smallLabel.height,
        fontWeight: smallLabel.fontWeight,
      ),
      labelSmall: base.labelSmall?.copyWith(fontSize: tab.fontSize, height: tab.height, fontWeight: tab.fontWeight),
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? display,
    TextStyle? pageTitle,
    TextStyle? section,
    TextStyle? subpageTitle,
    TextStyle? appBarTitle,
    TextStyle? cardTitle,
    TextStyle? bodyEmphasis,
    TextStyle? body,
    TextStyle? rowTitle,
    TextStyle? formLabel,
    TextStyle? button,
    TextStyle? supporting,
    TextStyle? smallLabel,
    TextStyle? caption,
    TextStyle? tab,
    TextStyle? financial,
  }) => AppTypography(
    display: display ?? this.display,
    pageTitle: pageTitle ?? this.pageTitle,
    section: section ?? this.section,
    subpageTitle: subpageTitle ?? this.subpageTitle,
    appBarTitle: appBarTitle ?? this.appBarTitle,
    cardTitle: cardTitle ?? this.cardTitle,
    bodyEmphasis: bodyEmphasis ?? this.bodyEmphasis,
    body: body ?? this.body,
    rowTitle: rowTitle ?? this.rowTitle,
    formLabel: formLabel ?? this.formLabel,
    button: button ?? this.button,
    supporting: supporting ?? this.supporting,
    smallLabel: smallLabel ?? this.smallLabel,
    caption: caption ?? this.caption,
    tab: tab ?? this.tab,
    financial: financial ?? this.financial,
  );

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      display: TextStyle.lerp(display, other.display, t) ?? display,
      pageTitle: TextStyle.lerp(pageTitle, other.pageTitle, t) ?? pageTitle,
      section: TextStyle.lerp(section, other.section, t) ?? section,
      subpageTitle: TextStyle.lerp(subpageTitle, other.subpageTitle, t) ?? subpageTitle,
      appBarTitle: TextStyle.lerp(appBarTitle, other.appBarTitle, t) ?? appBarTitle,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t) ?? cardTitle,
      bodyEmphasis: TextStyle.lerp(bodyEmphasis, other.bodyEmphasis, t) ?? bodyEmphasis,
      body: TextStyle.lerp(body, other.body, t) ?? body,
      rowTitle: TextStyle.lerp(rowTitle, other.rowTitle, t) ?? rowTitle,
      formLabel: TextStyle.lerp(formLabel, other.formLabel, t) ?? formLabel,
      button: TextStyle.lerp(button, other.button, t) ?? button,
      supporting: TextStyle.lerp(supporting, other.supporting, t) ?? supporting,
      smallLabel: TextStyle.lerp(smallLabel, other.smallLabel, t) ?? smallLabel,
      caption: TextStyle.lerp(caption, other.caption, t) ?? caption,
      tab: TextStyle.lerp(tab, other.tab, t) ?? tab,
      financial: TextStyle.lerp(financial, other.financial, t) ?? financial,
    );
  }
}

/// Truy cập nhanh thang chữ ngữ nghĩa [AppTypography] từ [BuildContext].
extension AppTypographyContext on BuildContext {
  AppTypography get appText =>
      Theme.of(this).extension<AppTypography>() ?? AppTypography.forColor(Theme.of(this).colorScheme.onSurface);
}
