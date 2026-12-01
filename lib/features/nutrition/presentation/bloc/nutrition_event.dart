part of 'nutrition_bloc.dart';

/// Sự kiện tải thực đơn tuần và cảnh báo dị ứng lớp (với giáo viên).
sealed class NutritionEvent extends Equatable {
  const NutritionEvent();

  @override
  List<Object?> get props => [];
}

final class NutritionRequested extends NutritionEvent {
  const NutritionRequested({this.classroomId, required this.isTeacher});

  final String? classroomId;
  final bool isTeacher;

  @override
  List<Object?> get props => [classroomId, isTeacher];
}

final class NutritionRefreshed extends NutritionEvent {
  const NutritionRefreshed({this.classroomId, required this.isTeacher});

  final String? classroomId;
  final bool isTeacher;

  @override
  List<Object?> get props => [classroomId, isTeacher];
}

final class NutritionMenuSelected extends NutritionEvent {
  const NutritionMenuSelected(this.menuId);

  final String menuId;

  @override
  List<Object?> get props => [menuId];
}

/// Tải lại riêng trạng thái nhận suất ăn hôm nay của lớp (giáo viên).
final class NutritionMealServingRefreshed extends NutritionEvent {
  const NutritionMealServingRefreshed();
}

/// Giáo viên xác nhận nhận suất ăn hôm nay của lớp (server-confirmed, `droppable()`).
final class NutritionMealReceiptSubmitted extends NutritionEvent {
  const NutritionMealReceiptSubmitted({required this.count, this.note = ''});

  final int count;
  final String note;

  @override
  List<Object?> get props => [count, note];
}

/// Đặt lại trạng thái gửi xác nhận suất ăn khi mở mới hoặc đóng sheet.
final class NutritionMealReceiptStatusCleared extends NutritionEvent {
  const NutritionMealReceiptStatusCleared();
}
