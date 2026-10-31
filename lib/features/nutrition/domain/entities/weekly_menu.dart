import 'package:equatable/equatable.dart';

/// Thực đơn chi tiết của một ngày trong tuần (`DayMealSchema` — `Menu.js`).
class DailyMealPlan extends Equatable {
  const DailyMealPlan({
    required this.dayOfWeek,
    this.breakfastSummary = '',
    this.morningSnackSummary = '',
    this.lunchSummary = '',
    this.afternoonSnackSummary = '',
    this.totalCalories = 0,
  });

  /// Thứ trong tuần (`monday`..`saturday`).
  final String dayOfWeek;

  /// Món ăn sáng.
  final String breakfastSummary;

  /// Bữa phụ sáng.
  final String morningSnackSummary;

  /// Bữa trưa (món chính, món xào, canh, tráng miệng).
  final String lunchSummary;

  /// Bữa phụ chiều.
  final String afternoonSnackSummary;

  /// Tổng năng lượng trong ngày (`kcal`).
  final int totalCalories;

  /// Nhãn tiếng Việt của thứ trong tuần.
  String get dayLabel => switch (dayOfWeek) {
    'monday' => 'Thứ Hai',
    'tuesday' => 'Thứ Ba',
    'wednesday' => 'Thứ Tư',
    'thursday' => 'Thứ Năm',
    'friday' => 'Thứ Sáu',
    'saturday' => 'Thứ Bảy',
    _ => dayOfWeek,
  };

  @override
  List<Object?> get props => [
    dayOfWeek,
    breakfastSummary,
    morningSnackSummary,
    lunchSummary,
    afternoonSnackSummary,
    totalCalories,
  ];
}

/// Thực thể Thực đơn tuần theo lớp học (`Menu` — `GET /api/nutrition/menus`).
class WeeklyMenu extends Equatable {
  const WeeklyMenu({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.schoolYear,
    required this.weekNumber,
    required this.status,
    this.dietaryType = 'standard',
    this.startDate,
    this.endDate,
    this.days = const [],
  });

  final String id;
  final String classroomId;
  final String className;
  final String schoolYear;
  final int weekNumber;
  final String status;
  final String dietaryType;
  final DateTime? startDate;
  final DateTime? endDate;
  final List<DailyMealPlan> days;

  /// Nhãn tiếng Việt cho loại chế độ ăn.
  String get dietaryTypeLabel => switch (dietaryType) {
    'allergy_adjusted' => 'Điều chỉnh dị ứng',
    'medical_diet' => 'Chế độ y tế',
    'custom' => 'Thực đơn riêng',
    _ => 'Thực đơn tiêu chuẩn',
  };

  /// Nhãn tiếng Việt cho trạng thái thực đơn.
  String get statusLabel => switch (status) {
    'published' => 'Đã công bố',
    'pending_approval' => 'Chờ duyệt',
    'archived' => 'Lưu trữ',
    _ => 'Bản nháp',
  };

  @override
  List<Object?> get props => [
    id,
    classroomId,
    className,
    schoolYear,
    weekNumber,
    status,
    dietaryType,
    startDate,
    endDate,
    days,
  ];
}
