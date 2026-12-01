import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_tokens.dart';

/// Ngữ cảnh vai trò quyết định màu chủ đạo.
enum RoleTheme { neutral, parent, teacher }

/// Xây dựng ThemeData Material 3 dùng chung design system cho hai vai trò.
abstract final class AppTheme {
  static ThemeData build(RoleTheme role, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final (primary, container, deep) = switch (role) {
      RoleTheme.teacher => (AppPalette.teacherPrimary, AppPalette.teacherContainer, AppPalette.teacherDeep),
      _ => (AppPalette.parentPrimary, AppPalette.parentContainer, AppPalette.parentDeep),
    };
    final seeded = ColorScheme.fromSeed(seedColor: primary, brightness: brightness);
    final scheme = isDark
        ? seeded.copyWith(
            surface: AppPalette.darkSurface,
            onSurface: AppPalette.darkText,
            onSurfaceVariant: AppPalette.darkMuted,
            surfaceContainerHighest: AppPalette.darkSurfaceHigh,
            outlineVariant: AppPalette.darkBorder,
            error: SemanticColors.dark.danger,
          )
        : seeded.copyWith(
            primary: primary,
            onPrimary: Colors.white,
            primaryContainer: container,
            onPrimaryContainer: deep,
            surface: AppPalette.surface,
            onSurface: AppPalette.textPrimary,
            onSurfaceVariant: AppPalette.textMuted,
            outlineVariant: AppPalette.border,
            error: AppPalette.error,
          );
    final background = isDark ? AppPalette.darkBackground : AppPalette.background;
    final text = _textTheme(isDark ? AppPalette.darkText : AppPalette.textPrimary);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      textTheme: text,
      extensions: [isDark ? SemanticColors.dark : SemanticColors.light],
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
        fillColor: isDark ? AppPalette.darkSurfaceHigh : AppPalette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        border: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.input,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch + 4),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch + 4),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.input),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(AppSizes.minTouch, AppSizes.minTouch)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: isDark ? scheme.primaryContainer : container.withValues(alpha: 0.72),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? scheme.primary : scheme.onSurfaceVariant, size: 24);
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
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        showDragHandle: true,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
      ),
      dialogTheme: const DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg))),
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

  /// Thang chữ: 28 title, 20 section, 16 body, 13 label (hỗ trợ tiếng Việt).
  static TextTheme _textTheme(Color color) {
    final base = Typography.material2021().black.apply(bodyColor: color, displayColor: color);
    return base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.6),
      titleLarge: base.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4),
      titleMedium: base.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: -0.2),
      titleSmall: base.titleSmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 1.45),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 1.45),
      bodySmall: base.bodySmall?.copyWith(fontSize: 12.5, height: 1.4),
      labelLarge: base.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      labelMedium: base.labelMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      labelSmall: base.labelSmall?.copyWith(fontSize: 12, fontWeight: FontWeight.w600),
    );
  }
}
