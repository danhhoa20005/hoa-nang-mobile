import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/lucian_push_transition.dart';
import 'app_colors.dart';
import 'app_tokens.dart';

/// Ngữ cảnh vai trò người dùng. Hệ thống **Duolingo × Hoa Nắng v7.0** giữ thống nhất bảng màu
/// Snow/Night tương phản cao và tạo sắc thái nhận diện dịu giữa Phụ huynh và Nhân sự nhà trường.
enum RoleTheme { neutral, parent, teacher }

/// Xây dựng [ThemeData] Material 3 chuẩn **Duolingo × Hoa Nắng v7.0** (`design-system/tokens.json`).
///
/// Nền Snow (`#FFFFFF`) / Polar (`#F7F7F7`) tách lớp bằng viền Swan (`#E5E5E5`) dày `2dp`,
/// nút tactile xanh Feather Green (`#357D00` Light / `#58CC02` Dark) đạt chuẩn WCAG 2.2 AA/AAA,
/// Dark Mode Duolingo Night (`#131F24`) / Slate (`#1B2A32`) và bộ font `Nunito` (400–800).
abstract final class AppTheme {
  static const String brandFontFamily = 'Nunito';
  static final Map<(RoleTheme, Brightness), ThemeData> _themeCache = <(RoleTheme, Brightness), ThemeData>{};

  static ThemeData build(RoleTheme role, Brightness brightness) =>
      _themeCache.putIfAbsent((role, brightness), () => _buildUncached(role, brightness));

  static ThemeData _buildUncached(RoleTheme role, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = isDark ? _darkScheme(role) : _lightScheme(role);
    final tactile = isDark ? TactileTheme.dark : TactileTheme.light;
    final semantic = isDark ? SemanticColors.dark : SemanticColors.light;
    final activity = isDark ? ActivityColors.dark : ActivityColors.light;
    final background = isDark ? AppPalette.darkBackground : AppPalette.background;
    final focusRing = isDark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final text = _textTheme(scheme.onSurface);
    const duoBorderWidth = AppSizes.borderWidth;

    return ThemeData(
      useMaterial3: true,
      fontFamily: brandFontFamily,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [semantic, activity, tactile],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: AppSizes.headerMinHeight,
        centerTitle: false,
        titleSpacing: AppSpacing.md,
        titleTextStyle: text.titleMedium?.copyWith(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.35),
        foregroundColor: scheme.onSurface,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        shape: Border(bottom: BorderSide(color: tactile.outlineSubtle, width: 1.5)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppPalette.darkSurfaceSubtle : AppPalette.surfaceSubtle,
        constraints: const BoxConstraints(minHeight: AppSizes.inputMinHeight),
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 3),
        floatingLabelStyle: text.labelLarge?.copyWith(color: focusRing, fontWeight: FontWeight.w800),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        // Viền 2dp phong cách Duolingo: sắc nét trên nền Polar/Night và bật sáng Macaw/Bee khi focus.
        border: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: focusRing, width: duoBorderWidth),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: scheme.error, width: duoBorderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.buttonRadius,
          borderSide: BorderSide(color: scheme.error, width: duoBorderWidth),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonFaceMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          backgroundColor: tactile.brandFace,
          foregroundColor: tactile.onBrandFace,
          disabledBackgroundColor: tactile.disabledFace,
          disabledForegroundColor: tactile.onDisabledFace,
          elevation: 0,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.3),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonFaceMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.buttonRadius),
          foregroundColor: tactile.linkText,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 0.25),
          disabledForegroundColor: tactile.onDisabledFace,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
          foregroundColor: tactile.linkText,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: tactile.brandFace,
        foregroundColor: tactile.onBrandFace,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: BorderSide(color: tactile.brandDepth, width: duoBorderWidth),
        ),
        extendedTextStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.row),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: const StadiumBorder(),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            size: selected ? AppSizes.icon + 1 : AppSizes.icon,
          );
        }),
        // NOTE: Không khóa cứng height để font scaling 200% không cắt nhãn tab.
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
        side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        selectedColor: scheme.secondaryContainer,
        checkmarkColor: scheme.onSecondaryContainer,
        labelStyle: text.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        showDragHandle: true,
        dragHandleColor: tactile.outlineSubtle,
        dragHandleSize: const Size(44, 5),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.dialog,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.buttonRadius,
          side: BorderSide(color: tactile.outlineSubtle, width: duoBorderWidth),
        ),
      ),
      dividerTheme: DividerThemeData(color: tactile.outlineSubtle, thickness: 2, space: 2),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: LucianPushPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ColorScheme _lightScheme(RoleTheme role) {
    final isTeacher = role == RoleTheme.teacher;
    final primaryContainer = isTeacher ? const Color(0xFFDDF4FF) : AppPalette.brandContainer;
    final onPrimaryContainer = isTeacher ? const Color(0xFF005F91) : AppPalette.onBrandContainer;
    return ColorScheme.light(
      primary: AppPalette.brandGreen,
      onPrimary: AppPalette.onBrand,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppPalette.actionStrong,
      onSecondary: AppPalette.onActionStrong,
      secondaryContainer: const Color(0xFFDDF4FF),
      onSecondaryContainer: const Color(0xFF005F91),
      tertiary: AppPalette.focusRing,
      onTertiary: Colors.white,
      tertiaryContainer: SemanticColors.light.infoContainer,
      onTertiaryContainer: SemanticColors.light.info,
      error: AppPalette.danger,
      onError: Colors.white,
      errorContainer: SemanticColors.light.dangerContainer,
      onErrorContainer: AppPalette.danger,
      surface: AppPalette.surface,
      onSurface: AppPalette.textPrimary,
      onSurfaceVariant: AppPalette.textSecondary,
      surfaceContainerLowest: AppPalette.surface,
      surfaceContainerLow: AppPalette.background,
      surfaceContainer: AppPalette.surfaceSubtle,
      surfaceContainerHigh: AppPalette.surfaceSubtle,
      surfaceContainerHighest: AppPalette.outlineSubtle,
      outline: AppPalette.outlineInteractive,
      outlineVariant: AppPalette.outlineSubtle,
      scrim: AppPalette.scrimLight,
      shadow: TactileTheme.light.cardShadow,
      surfaceTint: Colors.transparent,
    );
  }

  static ColorScheme _darkScheme(RoleTheme role) {
    final isTeacher = role == RoleTheme.teacher;
    final primaryContainer = isTeacher ? const Color(0xFF122F42) : AppPalette.darkBrandContainer;
    final onPrimaryContainer = isTeacher ? const Color(0xFF7CE0FF) : AppPalette.darkOnBrandContainer;
    return ColorScheme.dark(
      primary: AppPalette.darkBrandGreen,
      onPrimary: AppPalette.darkOnBrand,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: AppPalette.darkActionStrong,
      onSecondary: AppPalette.darkOnActionStrong,
      secondaryContainer: const Color(0xFF122F42),
      onSecondaryContainer: const Color(0xFF7CE0FF),
      tertiary: AppPalette.darkFocusRing,
      onTertiary: AppPalette.darkBackground,
      tertiaryContainer: SemanticColors.dark.infoContainer,
      onTertiaryContainer: SemanticColors.dark.info,
      error: AppPalette.darkDanger,
      onError: AppPalette.darkOnDangerAction,
      errorContainer: SemanticColors.dark.dangerContainer,
      onErrorContainer: AppPalette.darkDanger,
      surface: AppPalette.darkSurface,
      onSurface: AppPalette.darkText,
      onSurfaceVariant: AppPalette.darkTextSecondary,
      surfaceContainerLowest: AppPalette.darkBackground,
      surfaceContainerLow: AppPalette.darkBackground,
      surfaceContainer: AppPalette.darkSurface,
      surfaceContainerHigh: AppPalette.darkSurfaceSubtle,
      surfaceContainerHighest: AppPalette.darkOutlineSubtle,
      outline: AppPalette.darkOutlineInteractive,
      outlineVariant: AppPalette.darkOutlineSubtle,
      scrim: AppPalette.scrimDark,
      shadow: TactileTheme.dark.cardShadow,
      surfaceTint: Colors.transparent,
    );
  }

  /// Thang chữ chuẩn Duolingo × Hoa Nắng v7.0 (`design-system/tokens.json`) với font `Nunito` (400–800).
  static TextTheme _textTheme(Color color) {
    final base = Typography.material2021().black.apply(
      fontFamily: brandFontFamily,
      bodyColor: color,
      displayColor: color,
    );
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w800),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 21,
        height: 28 / 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.15,
      ),
      titleLarge: base.titleLarge?.copyWith(fontSize: 22, height: 30 / 22, fontWeight: FontWeight.w800),
      titleMedium: base.titleMedium?.copyWith(fontSize: 18, height: 25 / 18, fontWeight: FontWeight.w800),
      titleSmall: base.titleSmall?.copyWith(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w700),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500),
      bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 18 / 12, fontWeight: FontWeight.w600),
      labelLarge: base.labelLarge?.copyWith(fontSize: 16, height: 22 / 16, fontWeight: FontWeight.w800),
      labelMedium: base.labelMedium?.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w600),
      labelSmall: base.labelSmall?.copyWith(fontSize: 12, height: 16 / 12, fontWeight: FontWeight.w700),
    );
  }
}
