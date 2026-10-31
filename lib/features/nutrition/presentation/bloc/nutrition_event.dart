import 'package:equatable/equatable.dart';
import '../../domain/entities/weekly_menu.dart';

/// Lớp cơ sở cho mọi sự kiện của `NutritionBloc` (`P3-01`).
sealed class NutritionEvent extends Equatable {
  const NutritionEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện: Yêu cầu tải danh sách thực đơn tuần và cảnh báo dị ứng (nếu là Giáo viên).
/// - Nguồn kích hoạt: `WeeklyMenuPage` khởi tạo hoặc người dùng kéo làm mới trên `WeeklyMenuForm`.
/// - Dữ liệu truyền vào: [classroomId] (lớp cần xem) và [includeDietaryAlerts] (`true` với Giáo viên).
/// - Hệ quả: Gọi `GetWeeklyMenusUseCase` và `GetClassroomDietaryAlertsUseCase`, cập nhật `NutritionState`.
final class WeeklyMenusRequested extends NutritionEvent {
  const WeeklyMenusRequested({
    this.classroomId,
    this.includeDietaryAlerts = false,
  });

  final String? classroomId;
  final bool includeDietaryAlerts;

  @override
  List<Object?> get props => [classroomId, includeDietaryAlerts];
}

/// Sự kiện: Người dùng chọn một tuần thực đơn khác trong danh sách thực đơn đã công bố.
/// - Nguồn kích hoạt: Thanh chip chọn tuần trên `WeeklyMenuForm`.
/// - Dữ liệu truyền vào: [menu] được chọn.
/// - Hệ quả: Cập nhật `selectedMenu` trong `NutritionState`.
final class ActiveWeeklyMenuSelected extends NutritionEvent {
  const ActiveWeeklyMenuSelected(this.menu);

  final WeeklyMenu menu;

  @override
  List<Object?> get props => [menu];
}
