import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện điều khiển thanh điều hướng dưới (`BottomNavigationBar`)
/// của giao diện Phụ huynh và Giáo viên.
sealed class NavigationTabEvent extends Equatable {
  const NavigationTabEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện phát ra khi người dùng chạm vào một mục trên thanh điều hướng dưới.
///
/// - **Dữ liệu**: [tabIndex] là chỉ mục tab được chọn (bắt đầu từ 0).
/// - **Kết quả**: Cập nhật [NavigationTabState.selectedIndex] để hiển thị tab tương ứng.
final class NavigationTabSelected extends NavigationTabEvent {
  const NavigationTabSelected(this.tabIndex);

  final int tabIndex;

  @override
  List<Object?> get props => [tabIndex];
}
