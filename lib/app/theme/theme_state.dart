import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Trạng thái cấu hình hiển thị toàn cục của ứng dụng (`ThemeMode` và cỡ chữ trợ năng).
final class ThemeState extends Equatable {
  const ThemeState({
    this.themeMode = ThemeMode.system,
    this.largeTextEnabled = false,
  });

  /// Chế độ giao diện hiện hành (`system`, `light`, `dark`).
  final ThemeMode themeMode;

  /// Bật chế độ phóng chữ lớn (`1.12x`) hỗ trợ phụ huynh lớn tuổi hoặc đọc ban đêm.
  final bool largeTextEnabled;

  /// Hệ số tỷ lệ văn bản áp dụng cho `MediaQuery.textScaler`.
  double get textScaleFactor => largeTextEnabled ? 1.12 : 1.0;

  /// Sao chép trạng thái với các thuộc tính thay đổi.
  ThemeState copyWith({ThemeMode? themeMode, bool? largeTextEnabled}) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      largeTextEnabled: largeTextEnabled ?? this.largeTextEnabled,
    );
  }

  @override
  List<Object?> get props => [themeMode, largeTextEnabled];
}
