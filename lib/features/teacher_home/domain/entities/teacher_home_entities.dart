import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';

/// Trạng thái độc lập của từng khối trên màn hình tổng quan giáo viên.
final class SectionSlice<T> extends Equatable {
  const SectionSlice({this.status = LoadStatus.initial, this.data, this.failure, this.updatedAt});

  final LoadStatus status;
  final T? data;
  final Failure? failure;
  final DateTime? updatedAt;

  bool get isBusy => status.isBusy;
  bool get hasData => data != null;

  SectionSlice<T> copyWith({
    LoadStatus? status,
    T? data,
    Failure? failure,
    bool clearFailure = false,
    DateTime? updatedAt,
  }) {
    return SectionSlice<T>(
      status: status ?? this.status,
      data: data ?? this.data,
      failure: clearFailure ? null : (failure ?? this.failure),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [status, data, failure, updatedAt];
}

/// (a) Tổng quan chuyên cần hôm nay của lớp đang chọn (`/reports/class/:classroomId`).
class ClassOverview extends Equatable {
  const ClassOverview({
    required this.className,
    required this.totalStudents,
    required this.present,
    required this.late,
    required this.absent,
    required this.absentPermission,
  });

  final String className;
  final int totalStudents;
  final int present;
  final int late;
  final int absent;
  final int absentPermission;

  int get recordedCount => present + late + absent + absentPermission;
  int get notRecordedCount => totalStudents > recordedCount ? totalStudents - recordedCount : 0;

  @override
  List<Object?> get props => [className, totalStudents, present, late, absent, absentPermission];
}

/// (b) Tóm tắt đón trả hôm nay của lớp (`/pickups/class-roster/:classroomId`).
class PickupOverview extends Equatable {
  const PickupOverview({
    required this.totalStudents,
    required this.presentCount,
    required this.departedCount,
    required this.waitingCount,
  });

  final int totalStudents;
  final int presentCount;
  final int departedCount;
  final int waitingCount;

  @override
  List<Object?> get props => [totalStudents, presentCount, departedCount, waitingCount];
}

/// (c) Một đơn xin nghỉ phép đang chờ duyệt thuộc lớp đang chọn (chỉ xem).
class PendingLeaveItem extends Equatable {
  const PendingLeaveItem({
    required this.id,
    required this.studentName,
    required this.classroomId,
    required this.startDate,
    required this.endDate,
    required this.reason,
  });

  final String id;
  final String studentName;
  final String classroomId;
  final String startDate;
  final String endDate;
  final String reason;

  @override
  List<Object?> get props => [id, studentName, classroomId, startDate, endDate, reason];
}

/// (d) Một học sinh có cảnh báo dị ứng / bệnh nền trong lớp.
class StudentDietaryAlert extends Equatable {
  const StudentDietaryAlert({
    required this.studentId,
    required this.studentName,
    this.allergens = const [],
    this.medicalNote = '',
  });

  final String studentId;
  final String studentName;
  final List<String> allergens;
  final String medicalNote;

  @override
  List<Object?> get props => [studentId, studentName, allergens, medicalNote];
}

/// (d) Tổng hợp cảnh báo dị ứng của lớp (`/nutrition/classrooms/:id/dietary-alerts`).
class DietaryAlertsOverview extends Equatable {
  const DietaryAlertsOverview({
    required this.classroomName,
    required this.count,
    this.blockedAllergens = const [],
    this.alerts = const [],
  });

  final String classroomName;
  final int count;
  final List<String> blockedAllergens;
  final List<StudentDietaryAlert> alerts;

  @override
  List<Object?> get props => [classroomName, count, blockedAllergens, alerts];
}

/// (e) Một nhắc việc vận hành từ `/reports/dashboard` → `operationalAlerts`.
class OperationalAlert extends Equatable {
  const OperationalAlert({
    required this.key,
    required this.title,
    required this.message,
    this.severity = 'info',
    this.type = '',
    this.link = '',
  });

  final String key;
  final String title;
  final String message;
  final String severity;
  final String type;
  final String link;

  @override
  List<Object?> get props => [key, title, message, severity, type, link];
}
