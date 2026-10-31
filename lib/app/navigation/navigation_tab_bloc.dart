import 'package:flutter_bloc/flutter_bloc.dart';
import 'navigation_tab_event.dart';
import 'navigation_tab_state.dart';

/// Bloc quản lý tab đang chọn trên khung màn hình chính của Phụ huynh / Giáo viên.
///
/// Tuân thủ quy tắc `R02` và `R05`: dùng `Bloc<Event, State>` thuần, không dùng `setState`.
class NavigationTabBloc extends Bloc<NavigationTabEvent, NavigationTabState> {
  NavigationTabBloc() : super(const NavigationTabState()) {
    on<NavigationTabSelected>(_onTabSelected);
  }

  /// Chuyển sang tab có chỉ mục [event.tabIndex].
  void _onTabSelected(
    NavigationTabSelected event,
    Emitter<NavigationTabState> emit,
  ) {
    if (state.selectedIndex == event.tabIndex) return;
    emit(state.copyWith(selectedIndex: event.tabIndex));
  }
}
