import 'package:equatable/equatable.dart';
import '../../domain/entities/classroom_dietary_alert.dart';
import '../../domain/entities/weekly_menu.dart';

/// Trạng thái tải dữ liệu Thực đơn tuần & Cảnh báo dị ứng (`P3-01`).
enum NutritionStatus { initial, loading, success, empty, failure }

/// Trạng thái của `NutritionBloc` quản lý danh sách thực đơn tuần và cảnh báo dị ứng lớp học.
final class NutritionState extends Equatable {
  const NutritionState({
    this.status = NutritionStatus.initial,
    this.activeClassroomId,
    this.menus = const [],
    this.selectedMenu,
    this.dietaryAlert,
    this.requestGeneration = 0,
    this.errorMessage,
  });

  /// Trạng thái tải hiện tại.
  final NutritionStatus status;

  /// Định danh lớp học đang xem thực đơn.
  final String? activeClassroomId;

  /// Danh sách thực đơn tuần của lớp.
  final List<WeeklyMenu> menus;

  /// Thực đơn tuần đang được chọn hiển thị chi tiết.
  final WeeklyMenu? selectedMenu;

  /// Cảnh báo dị ứng & chế độ ăn y tế của lớp (chỉ hiển thị cho Giáo viên/Nhà bếp).
  final ClassroomDietaryAlert? dietaryAlert;

  /// Bộ đếm thế hệ request chống rò rỉ dữ liệu khi đổi lớp/con.
  final int requestGeneration;

  /// Thông báo lỗi tiếng Việt (nếu có).
  final String? errorMessage;

  NutritionState copyWith({
    NutritionStatus? status,
    String? activeClassroomId,
    List<WeeklyMenu>? menus,
    WeeklyMenu? selectedMenu,
    ClassroomDietaryAlert? dietaryAlert,
    int? requestGeneration,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NutritionState(
      status: status ?? this.status,
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      menus: menus ?? this.menus,
      selectedMenu: selectedMenu ?? this.selectedMenu,
      dietaryAlert: dietaryAlert ?? this.dietaryAlert,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeClassroomId,
    menus,
    selectedMenu,
    dietaryAlert,
    requestGeneration,
    errorMessage,
  ];
}
