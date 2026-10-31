import '../../domain/entities/class_care_report.dart';

/// Mô hình dữ liệu JSON cho Sổ chăm sóc chung của cả lớp.
///
/// Chuyển đổi dữ liệu từ `/api/class-communication/care-reports` sang
/// thực thể miền [ClassCareReport] và [StudentPrivateNote].
class ClassCareReportModel {
  const ClassCareReportModel({
    required this.id,
    required this.classroomId,
    required this.className,
    required this.reportDate,
    required this.dateKey,
    required this.activities,
    required this.meals,
    required this.sleep,
    required this.health,
    this.studentNotes = const [],
    this.recordedByName = '',
  });

  final String id;
  final String classroomId;
  final String className;
  final String reportDate;
  final String dateKey;
  final String activities;
  final String meals;
  final String sleep;
  final String health;
  final List<StudentPrivateNote> studentNotes;
  final String recordedByName;

  /// Giải mã từ cấu trúc JSON của máy chủ Node.js.
  factory ClassCareReportModel.fromJson(Map<String, dynamic> json) {
    final rawClassroom = json['classroomId'] ?? json['classroom'];
    var resolvedClassroomId = '';
    var resolvedClassName = (json['className'] ?? '').toString().trim();

    if (rawClassroom is Map<String, dynamic>) {
      resolvedClassroomId = (rawClassroom['_id'] ?? rawClassroom['id'] ?? '')
          .toString();
      if (resolvedClassName.isEmpty) {
        resolvedClassName =
            (rawClassroom['name'] ?? rawClassroom['className'] ?? '')
                .toString();
      }
    } else if (rawClassroom != null) {
      resolvedClassroomId = rawClassroom.toString();
    }

    final recordedBy = json['recordedBy'] ?? json['createdBy'];
    var resolvedRecorder = (json['recordedByName'] ?? '').toString().trim();
    if (resolvedRecorder.isEmpty && recordedBy is Map<String, dynamic>) {
      resolvedRecorder = (recordedBy['fullName'] ?? recordedBy['name'] ?? '')
          .toString();
    } else if (resolvedRecorder.isEmpty && recordedBy is String) {
      resolvedRecorder = recordedBy;
    }

    final rawNotes = json['studentNotes'];
    final parsedNotes = <StudentPrivateNote>[];
    if (rawNotes is List) {
      for (final item in rawNotes) {
        if (item is Map<String, dynamic>) {
          final rawStudent = item['studentId'] ?? item['student'];
          var studentId = '';
          var studentName = (item['studentName'] ?? item['fullName'] ?? '')
              .toString();
          if (rawStudent is Map<String, dynamic>) {
            studentId = (rawStudent['_id'] ?? rawStudent['id'] ?? '')
                .toString();
            if (studentName.isEmpty) {
              studentName = (rawStudent['fullName'] ?? rawStudent['name'] ?? '')
                  .toString();
            }
          } else if (rawStudent != null) {
            studentId = rawStudent.toString();
          }
          parsedNotes.add(
            StudentPrivateNote(
              studentId: studentId,
              studentName: studentName,
              note: (item['note'] ?? '').toString(),
            ),
          );
        }
      }
    }

    final reportDate = (json['reportDate'] ?? json['dateKey'] ?? '').toString();
    final dateKey = (json['dateKey'] ?? reportDate).toString();

    return ClassCareReportModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      classroomId: resolvedClassroomId,
      className: resolvedClassName,
      reportDate: reportDate,
      dateKey: dateKey,
      activities: (json['activities'] ?? '').toString(),
      meals: (json['meals'] ?? '').toString(),
      sleep: (json['sleep'] ?? '').toString(),
      health: (json['health'] ?? '').toString(),
      studentNotes: parsedNotes,
      recordedByName: resolvedRecorder,
    );
  }

  /// Ánh xạ sang thực thể bất biến ở tầng `domain`.
  ClassCareReport toEntity() {
    return ClassCareReport(
      id: id,
      classroomId: classroomId,
      className: className,
      reportDate: reportDate,
      dateKey: dateKey,
      activities: activities,
      meals: meals,
      sleep: sleep,
      health: health,
      studentNotes: studentNotes,
      recordedByName: recordedByName,
    );
  }
}
