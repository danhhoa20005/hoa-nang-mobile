import 'package:equatable/equatable.dart';
import '../../domain/entities/classroom.dart';

/// Trạng thái tải danh sách lớp được phân công.
enum ClassroomStatus { initial, loading, success, empty, failure }

/// Trạng thái bất biến của `ClassroomBloc`.
final class ClassroomState extends Equatable {
  const ClassroomState({
    this.status = ClassroomStatus.initial,
    this.classrooms = const [],
    this.selectedClassroom,
    this.errorMessage,
  });

  /// Trạng thái tải danh sách lớp học.
  final ClassroomStatus status;

  /// Danh sách các lớp được nhà trường phân công cho Giáo viên.
  final List<Classroom> classrooms;

  /// Lớp học đang được Giáo viên chọn thao tác.
  final Classroom? selectedClassroom;

  /// Thông báo lỗi tiếng Việt (nếu có).
  final String? errorMessage;

  ClassroomState copyWith({
    ClassroomStatus? status,
    List<Classroom>? classrooms,
    Classroom? selectedClassroom,
    String? errorMessage,
    bool clearSelectedClassroom = false,
    bool clearError = false,
  }) {
    return ClassroomState(
      status: status ?? this.status,
      classrooms: classrooms ?? this.classrooms,
      selectedClassroom: clearSelectedClassroom
          ? null
          : (selectedClassroom ?? this.selectedClassroom),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    classrooms,
    selectedClassroom,
    errorMessage,
  ];
}
