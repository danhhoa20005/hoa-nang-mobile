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
