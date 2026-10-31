import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Lớp sự kiện cơ sở của `ThemeBloc` điều khiển giao diện Sáng/Tối và cỡ chữ.
sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện khôi phục tùy chọn giao diện Sáng/Tối và cỡ chữ đã lưu từ thiết bị.
///
/// - **Nguồn kích hoạt**: Khởi tạo `AppDependencies` khi mở ứng dụng.
/// - **Dữ liệu truyền vào**: Không có tham số.
/// - **Hành vi xử lý**: Đọc `ThemeStorage` và cập nhật `ThemeState` tương ứng.
final class ThemePreferencesRestoreRequested extends ThemeEvent {
  const ThemePreferencesRestoreRequested();
}

/// Sự kiện đổi chế độ hiển thị Sáng / Tối / Theo hệ thống.
///
/// - **Nguồn kích hoạt**: Người dùng chọn phân đoạn giao diện trên `ThemePreferenceCard` tại `ProfileForm`.
/// - **Dữ liệu truyền vào**: [themeMode] (`ThemeMode.system`, `ThemeMode.light` hoặc `ThemeMode.dark`).
/// - **Hành vi xử lý**: `ThemeBloc` cập nhật `state.themeMode`, lưu vào `ThemeStorage` và áp dụng ngay.
final class ThemeModeChanged extends ThemeEvent {
  const ThemeModeChanged(this.themeMode);

  final ThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}

/// Sự kiện bật/tắt chế độ chữ lớn hỗ trợ khả năng tiếp cận (Accessibility Text Scaling).
///
/// - **Nguồn kích hoạt**: Công tắc "Chế độ chữ lớn dễ đọc" trên `ThemePreferenceCard` tại `ProfileForm`.
/// - **Dữ liệu truyền vào**: [enabled] (`true` tương ứng hệ số phóng chữ `1.12`, `false` tương ứng `1.0`).
/// - **Hành vi xử lý**: `ThemeBloc` cập nhật `state.largeTextEnabled`, lưu vào `ThemeStorage` và áp dụng toàn cục.
final class LargeTextToggled extends ThemeEvent {
  const LargeTextToggled({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}
