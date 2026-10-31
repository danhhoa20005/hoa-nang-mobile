import 'package:equatable/equatable.dart';

/// Thực thể Sổ chăm sóc hằng ngày cá nhân của một học sinh (`/api/students/:id/daily-reports`).
///
/// Phản ánh tình hình sinh hoạt, ăn uống, giấc ngủ và sức khỏe của trẻ trong một ngày học.
class StudentDailyReport extends Equatable {
  const StudentDailyReport({
    required this.id,
    required this.reportDate,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.recordedByName = '',
    this.sentAt,
  });

  /// Định danh bản ghi sổ chăm sóc cá nhân.
  final String id;

  /// Ngày báo cáo chuẩn `YYYY-MM-DD` hoặc chuỗi ISO từ máy chủ.
  final String reportDate;

  /// Nhận xét về hoạt động học tập và vui chơi trong ngày.
  final String activities;

  /// Nhận xét về tình hình ăn uống các bữa trong ngày.
  final String meals;

  /// Nhận xét về giấc ngủ trưa của trẻ.
  final String sleep;

  /// Nhận xét về tình trạng sức khỏe, thân nhiệt hoặc biểu hiện đặc biệt.
  final String health;

  /// Họ tên giáo viên ghi nhận báo cáo chăm sóc.
  final String recordedByName;

  /// Thời điểm báo cáo được gửi/cập nhật trên hệ thống.
  final DateTime? sentAt;

  @override
  List<Object?> get props => [
    id,
    reportDate,
    activities,
    meals,
    sleep,
    health,
    recordedByName,
    sentAt,
  ];
}
