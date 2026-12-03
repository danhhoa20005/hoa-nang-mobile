import 'package:equatable/equatable.dart';

/// Báo cáo chất lượng lớp học (`GET /reports/class-quality`).
class ClassQualityReport extends Equatable {
  const ClassQualityReport({required this.startDate, required this.endDate, required this.classes});

  final String startDate;
  final String endDate;
  final List<ClassQualityItem> classes;

  @override
  List<Object?> get props => [startDate, endDate, classes];
}

/// Chất lượng của một lớp trong khoảng ngày báo cáo.
class ClassQualityItem extends Equatable {
  const ClassQualityItem({
    required this.classroomId,
    required this.className,
    required this.totalEnrolled,
    required this.attendanceRateLabel,
    required this.schoolDaysCount,
    required this.presentCount,
    required this.lateCount,
    required this.totalAbsent,
    required this.totalCareReports,
    required this.flaggedNotesCount,
    required this.feedbackTotal,
    required this.feedbackPending,
  });

  final String classroomId;
  final String className;
  final int totalEnrolled;
  final String attendanceRateLabel;
  final int schoolDaysCount;
  final int presentCount;
  final int lateCount;
  final int totalAbsent;
  final int totalCareReports;
  final int flaggedNotesCount;
  final int feedbackTotal;
  final int feedbackPending;

  @override
  List<Object?> get props => [
    classroomId,
    className,
    totalEnrolled,
    attendanceRateLabel,
    schoolDaysCount,
    presentCount,
    lateCount,
    totalAbsent,
    totalCareReports,
    flaggedNotesCount,
    feedbackTotal,
    feedbackPending,
  ];
}

/// Báo cáo vắng mặt học sinh (`GET /attendance/reports/absence`).
class AbsenceReport extends Equatable {
  const AbsenceReport({
    required this.startDate,
    required this.endDate,
    required this.totalAbsent,
    required this.totalPermitted,
    required this.totalLate,
    this.students = const [],
  });

  final String startDate;
  final String endDate;
  final int totalAbsent;
  final int totalPermitted;
  final int totalLate;
  final List<StudentAbsenceStat> students;

  @override
  List<Object?> get props => [startDate, endDate, totalAbsent, totalPermitted, totalLate, students];
}

/// Thống kê vắng/muộn theo từng học sinh.
class StudentAbsenceStat extends Equatable {
  const StudentAbsenceStat({
    required this.studentName,
    required this.className,
    required this.absent,
    required this.permitted,
    required this.late,
    required this.total,
  });

  final String studentName;
  final String className;
  final int absent;
  final int permitted;
  final int late;
  final int total;

  @override
  List<Object?> get props => [studentName, className, absent, permitted, late, total];
}

/// Kế hoạch suất ăn trong ngày (`GET /nutrition/servings/daily`).
class DailyServingsReport extends Equatable {
  const DailyServingsReport({
    required this.dateKey,
    required this.totalEnrolled,
    required this.totalPresent,
    required this.totalAbsent,
    required this.totalUnmarked,
    required this.totalRecommendedServings,
    this.classBreakdown = const [],
  });

  final String dateKey;
  final int totalEnrolled;
  final int totalPresent;
  final int totalAbsent;
  final int totalUnmarked;
  final int totalRecommendedServings;
  final List<ClassServingPlan> classBreakdown;

  @override
  List<Object?> get props => [
    dateKey,
    totalEnrolled,
    totalPresent,
    totalAbsent,
    totalUnmarked,
    totalRecommendedServings,
    classBreakdown,
  ];
}

/// Suất ăn kế hoạch theo từng lớp.
class ClassServingPlan extends Equatable {
  const ClassServingPlan({
    required this.className,
    required this.enrolled,
    required this.present,
    required this.recommendedServings,
    required this.attendanceComplete,
  });

  final String className;
  final int enrolled;
  final int present;
  final int recommendedServings;
  final bool attendanceComplete;

  @override
  List<Object?> get props => [className, enrolled, present, recommendedServings, attendanceComplete];
}
