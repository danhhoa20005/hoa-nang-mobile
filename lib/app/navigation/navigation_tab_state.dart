import 'package:equatable/equatable.dart';

/// Trạng thái bất biến lưu tab đang được chọn trên thanh điều hướng chính.
final class NavigationTabState extends Equatable {
  const NavigationTabState({this.selectedIndex = 0});

  /// Chỉ mục tab hiện tại (0 = Trang chủ).
  final int selectedIndex;

  NavigationTabState copyWith({int? selectedIndex}) {
    return NavigationTabState(
      selectedIndex: selectedIndex ?? this.selectedIndex,
    );
  }

  @override
  List<Object?> get props => [selectedIndex];
}
