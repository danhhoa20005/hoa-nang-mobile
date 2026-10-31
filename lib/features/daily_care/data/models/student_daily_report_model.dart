import '../../domain/entities/student_daily_report.dart';

/// Mô hình dữ liệu JSON cho Sổ chăm sóc hằng ngày của học sinh.
///
/// Chuyển đổi dữ liệu phản hồi từ `/api/students/:id/daily-reports` sang
/// thực thể miền [StudentDailyReport].
class StudentDailyReportModel {
  const StudentDailyReportModel({
    required this.id,
    required this.reportDate,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.recordedByName = '',
    this.sentAt,
  });

  final String id;
  final String reportDate;
  final String activities;
  final String meals;
  final String sleep;
  final String health;
  final String recordedByName;
  final DateTime? sentAt;

  /// Giải mã từ cấu trúc JSON của máy chủ Node.js.
  factory StudentDailyReportModel.fromJson(Map<String, dynamic> json) {
    final recordedBy = json['recordedBy'];
    var resolvedRecorder = (json['recordedByName'] ?? '').toString().trim();
    if (resolvedRecorder.isEmpty && recordedBy is Map<String, dynamic>) {
      resolvedRecorder = (recordedBy['fullName'] ?? recordedBy['name'] ?? '')
          .toString();
    } else if (resolvedRecorder.isEmpty && recordedBy is String) {
      resolvedRecorder = recordedBy;
    }

    final rawSentAt =
        (json['sentAt'] ?? json['updatedAt'] ?? json['createdAt'] ?? '')
            .toString()
            .trim();

    return StudentDailyReportModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      reportDate: (json['reportDate'] ?? json['dateKey'] ?? '').toString(),
      activities: (json['activities'] ?? '').toString(),
      meals: (json['meals'] ?? '').toString(),
      sleep: (json['sleep'] ?? '').toString(),
      health: (json['health'] ?? '').toString(),
      recordedByName: resolvedRecorder,
      sentAt: rawSentAt.isNotEmpty ? DateTime.tryParse(rawSentAt) : null,
    );
  }

  /// Ánh xạ sang thực thể bất biến ở tầng `domain`.
  StudentDailyReport toEntity() {
    return StudentDailyReport(
      id: id,
      reportDate: reportDate,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
      recordedByName: recordedByName,
      sentAt: sentAt,
    );
  }
}
