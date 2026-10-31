import '../../domain/entities/student_summary.dart';

/// Mô hình dữ liệu ánh xạ JSON chế độ danh sách (`mode = 'list'`) sang [StudentSummary].
class StudentSummaryModel {
  const StudentSummaryModel({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.birthDate,
    required this.gender,
    required this.classroomId,
    required this.className,
    required this.status,
    this.admissionDate,
    this.exitDate,
    this.avatar = '',
  });

  final String id;
  final String studentCode;
  final String fullName;
  final String birthDate;
  final String gender;
  final String classroomId;
  final String className;
  final String status;
  final String? admissionDate;
  final String? exitDate;
  final String avatar;

  factory StudentSummaryModel.fromJson(Map<String, dynamic> json) {
    return StudentSummaryModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      studentCode: (json['studentCode'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString().trim(),
      birthDate: (json['birthDate'] ?? '').toString(),
      gender: (json['gender'] ?? 'male').toString(),
      classroomId: (json['currentClassroomId'] ?? json['classroomId'] ?? '')
          .toString(),
      className: (json['currentClassName'] ?? json['className'] ?? '')
          .toString(),
      status: (json['status'] ?? 'enrolled').toString(),
      admissionDate: json['admissionDate']?.toString(),
      exitDate: json['exitDate']?.toString(),
      avatar: (json['avatar'] ?? '').toString(),
    );
  }

  StudentSummary toEntity() {
    return StudentSummary(
      id: id,
      studentCode: studentCode,
      fullName: fullName,
      birthDate: birthDate,
      gender: gender,
      classroomId: classroomId,
      className: className,
      status: status,
      admissionDate: admissionDate,
      exitDate: exitDate,
      avatar: avatar,
    );
  }
}
