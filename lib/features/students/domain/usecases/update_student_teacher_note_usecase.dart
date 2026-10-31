import 'package:equatable/equatable.dart';
import '../entities/student_detail.dart';
import '../repositories/student_repository.dart';

/// Tham số cập nhật ghi chú học sinh dành cho Giáo viên.
class UpdateStudentTeacherNoteParams extends Equatable {
  const UpdateStudentTeacherNoteParams({
    required this.studentId,
    required this.notes,
  });

  final String studentId;
  final String notes;

  @override
  List<Object?> get props => [studentId, notes];
}

/// Tác vụ nghiệp vụ: Giáo viên cập nhật ghi chú học sinh (`PUT /api/students/:id`).
class UpdateStudentTeacherNoteUseCase {
  const UpdateStudentTeacherNoteUseCase(this._repository);

  final StudentRepository _repository;

  Future<StudentDetail> call(UpdateStudentTeacherNoteParams params) {
    return _repository.updateStudentTeacherNote(
      studentId: params.studentId,
      notes: params.notes,
    );
  }
}
