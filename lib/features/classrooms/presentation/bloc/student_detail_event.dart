part of 'student_detail_bloc.dart';

sealed class StudentDetailEvent extends Equatable {
  const StudentDetailEvent();

  @override
  List<Object?> get props => [];
}

sealed class StudentDetailLoadEvent extends StudentDetailEvent {
  const StudentDetailLoadEvent();
}

final class StudentDetailStarted extends StudentDetailLoadEvent {
  const StudentDetailStarted(this.studentId, {this.attendanceEnabled = true, this.nutritionEnabled = true});

  final String studentId;
  final bool attendanceEnabled;
  final bool nutritionEnabled;

  @override
  List<Object?> get props => [studentId, attendanceEnabled, nutritionEnabled];
}

final class StudentDetailRefreshed extends StudentDetailLoadEvent {
  const StudentDetailRefreshed({this.attendanceEnabled, this.nutritionEnabled});

  final bool? attendanceEnabled;
  final bool? nutritionEnabled;

  @override
  List<Object?> get props => [attendanceEnabled, nutritionEnabled];
}

final class StudentDetailAttendanceRetried extends StudentDetailEvent {
  const StudentDetailAttendanceRetried();
}

final class StudentDetailTransferHistoryRetried extends StudentDetailEvent {
  const StudentDetailTransferHistoryRetried();
}

/// Đồng bộ ngay hồ sơ vừa cập nhật từ biểu mẫu Sửa học sinh.
final class StudentDetailUpdated extends StudentDetailEvent {
  const StudentDetailUpdated(this.detail, {this.forbidden = false});

  final StudentDetail? detail;
  final bool forbidden;

  @override
  List<Object?> get props => [detail, forbidden];
}

/// Xóa trạng thái thông báo thao tác ghi (sau khi đóng sheet / hiện snackbar).
final class StudentDetailMutationCleared extends StudentDetailEvent {
  const StudentDetailMutationCleared();
}

/// Nhóm thao tác ghi chỉ số cân đo & sổ tiêm chủng dùng chung `droppable()`.
sealed class StudentHealthMutationEvent extends StudentDetailEvent {
  const StudentHealthMutationEvent();
}

final class StudentGrowthUpsertSubmitted extends StudentHealthMutationEvent {
  const StudentGrowthUpsertSubmitted(this.input);

  final UpsertGrowthRecordInput input;

  @override
  List<Object?> get props => [input];
}

final class StudentGrowthDeleteRequested extends StudentHealthMutationEvent {
  const StudentGrowthDeleteRequested(this.recordId);

  final String recordId;

  @override
  List<Object?> get props => [recordId];
}

final class StudentVaccinationAddSubmitted extends StudentHealthMutationEvent {
  const StudentVaccinationAddSubmitted(this.input);

  final CreateVaccinationInput input;

  @override
  List<Object?> get props => [input];
}

final class StudentVaccinationDeleteRequested extends StudentHealthMutationEvent {
  const StudentVaccinationDeleteRequested(this.vaxId);

  final String vaxId;

  @override
  List<Object?> get props => [vaxId];
}
