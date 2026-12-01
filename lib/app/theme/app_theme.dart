import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Ngữ cảnh vai trò quyết định cặp màu chủ đạo trong cùng hệ Sunny Garden.
enum RoleTheme { neutral, parent, teacher }

/// Xây dựng ThemeData Material 3 chuẩn Sunny Garden / Vườn Hoa Nắng (Manifesto §4, §5, §16.2).
///
/// NOTE: Định nghĩa tường minh mọi cặp ColorScheme (không để default ngẫu nhiên từ seed),
/// gắn font `Nunito` bundle nội bộ (offline-safe, SIL OFL 1.1) và hai ThemeExtension
/// (`SemanticColors`, `ActivityColors`).
abstract final class AppTheme {
  static const String brandFontFamily = 'Nunito';

  static ThemeData build(RoleTheme role, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final isTeacher = role == RoleTheme.teacher;
    final scheme = isDark ? _darkScheme(isTeacher: isTeacher) : _lightScheme(isTeacher: isTeacher);
    final background = isDark ? AppPalette.darkBackground : AppPalette.background;
    final focusRing = isDark ? AppPalette.darkFocusRing : AppPalette.focusRing;
    final disabledBg = isDark ? AppPalette.darkDisabledContainer : AppPalette.disabledContainer;
    final disabledFg = isDark ? AppPalette.darkDisabledText : AppPalette.disabledText;
    final text = _textTheme(scheme.onSurface);

    return ThemeData(
      useMaterial3: true,
      fontFamily: brandFontFamily,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [
        isDark ? SemanticColors.dark : SemanticColors.light,
        isDark ? ActivityColors.dark : ActivityColors.light,
      ],
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.card,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md - 2),
        // SECURITY/A11Y (§4.4): dùng outlineInteractive (contrast >= 3.1:1) thay vì outlineSubtle.
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          textStyle: text.labelLarge,
          disabledBackgroundColor: disabledBg,
          disabledForegroundColor: disabledFg,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.buttonMinHeight),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
          disabledForegroundColor: disabledFg,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch),
          textStyle: text.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant, size: 24);
        }),
        // NOTE: không khóa cứng height để font scaling 200% không cắt nhãn tab.
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return text.labelSmall?.copyWith(
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: scheme.outline),
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: text.labelMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.hero),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static ColorScheme _lightScheme({required bool isTeacher}) {
    final primary = isTeacher ? AppPalette.teacherPrimary : AppPalette.parentPrimary;
    final primaryContainer = isTeacher ? AppPalette.teacherContainer : AppPalette.parentContainer;
    final onPrimaryContainer = isTeacher ? AppPalette.teacherDeep : AppPalette.parentDeep;
    final secondary = isTeacher ? AppPalette.parentPrimary : AppPalette.teacherPrimary;
    final secondaryContainer = isTeacher ? AppPalette.parentContainer : AppPalette.teacherContainer;
    final onSecondaryContainer = isTeacher ? AppPalette.parentDeep : AppPalette.teacherDeep;

    return ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: Colors.white,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: AppPalette.focusRing,
      onTertiary: Colors.white,
      tertiaryContainer: SemanticColors.light.infoContainer,
      onTertiaryContainer: SemanticColors.light.info,
      error: SemanticColors.light.danger,
      onError: Colors.white,
      errorContainer: SemanticColors.light.dangerContainer,
      onErrorContainer: SemanticColors.light.danger,
      surface: AppPalette.surface,
      onSurface: AppPalette.textPrimary,
      onSurfaceVariant: AppPalette.textMuted,
      surfaceContainerLowest: AppPalette.surface,
      surfaceContainerLow: AppPalette.background,
      surfaceContainer: SemanticColors.light.neutralContainer,
      surfaceContainerHigh: AppPalette.surfaceSubtle,
      surfaceContainerHighest: SemanticColors.light.neutralContainer,
      outline: AppPalette.outlineInteractive,
      outlineVariant: AppPalette.border,
      scrim: AppPalette.scrimLight,
      shadow: AppPalette.cardShadow,
      surfaceTint: Colors.transparent,
    );
  }

  static ColorScheme _darkScheme({required bool isTeacher}) {
    final primary = isTeacher ? AppPalette.darkTeacherPrimary : AppPalette.darkParentPrimary;
    final onPrimary = isTeacher ? AppPalette.darkTeacherOnPrimary : AppPalette.darkParentOnPrimary;
    final primaryContainer = isTeacher ? AppPalette.darkTeacherContainer : AppPalette.darkParentContainer;
    final onPrimaryContainer = isTeacher ? AppPalette.darkTeacherOnContainer : AppPalette.darkParentOnContainer;
    final secondary = isTeacher ? AppPalette.darkParentPrimary : AppPalette.darkTeacherPrimary;
    final onSecondary = isTeacher ? AppPalette.darkParentOnPrimary : AppPalette.darkTeacherOnPrimary;
    final secondaryContainer = isTeacher ? AppPalette.darkParentContainer : AppPalette.darkTeacherContainer;
    final onSecondaryContainer = isTeacher ? AppPalette.darkParentOnContainer : AppPalette.darkTeacherOnContainer;

    return ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      secondary: secondary,
      onSecondary: onSecondary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: AppPalette.darkFocusRing,
      onTertiary: AppPalette.darkBackground,
      tertiaryContainer: SemanticColors.dark.infoContainer,
      onTertiaryContainer: SemanticColors.dark.info,
      error: SemanticColors.dark.danger,
      onError: SemanticColors.dark.dangerContainer,
      errorContainer: SemanticColors.dark.dangerContainer,
      onErrorContainer: SemanticColors.dark.danger,
      surface: AppPalette.darkSurface,
      onSurface: AppPalette.darkText,
      onSurfaceVariant: AppPalette.darkMuted,
      surfaceContainerLowest: AppPalette.darkBackground,
      surfaceContainerLow: const Color(0xFF1A2238),
      surfaceContainer: AppPalette.darkSurface,
      surfaceContainerHigh: AppPalette.darkSurfaceHigh,
      surfaceContainerHighest: SemanticColors.dark.neutralContainer,
      outline: AppPalette.darkOutlineInteractive,
      outlineVariant: AppPalette.darkBorder,
      scrim: AppPalette.scrimDark,
      shadow: Colors.black,
      surfaceTint: Colors.transparent,
    );
  }

  /// Thang chữ Sunny Garden §5.1 với font `Nunito` bundle nội bộ (hỗ trợ đầy đủ dấu tiếng Việt).
  static TextTheme _textTheme(Color color) {
    final base = Typography.material2021().black.apply(
      fontFamily: brandFontFamily,
      bodyColor: color,
      displayColor: color,
    );
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w800),
      headlineSmall: base.headlineSmall?.copyWith(
        fontSize: 26,
        height: 34 / 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.25,
      ),
      titleMedium: base.titleMedium?.copyWith(fontSize: 17, height: 24 / 17, fontWeight: FontWeight.w700),
      titleSmall: base.titleSmall?.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w700),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 24 / 16, fontWeight: FontWeight.w400),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500),
      bodySmall: base.bodySmall?.copyWith(fontSize: 12, height: 18 / 12, fontWeight: FontWeight.w500),
      labelLarge: base.labelLarge?.copyWith(fontSize: 15, height: 22 / 15, fontWeight: FontWeight.w700),
      labelMedium: base.labelMedium?.copyWith(fontSize: 13, height: 18 / 13, fontWeight: FontWeight.w600),
      labelSmall: base.labelSmall?.copyWith(fontSize: 12, height: 18 / 12, fontWeight: FontWeight.w600),
    );
  }
}
