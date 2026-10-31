import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../students/domain/entities/student_summary.dart';
import '../../../students/domain/usecases/get_students_usecase.dart';
import '../../domain/usecases/get_class_attendance_usecase.dart';
import '../../domain/usecases/submit_bulk_attendance_usecase.dart';
import '../../domain/usecases/update_attendance_record_usecase.dart';
import '../bloc/class_attendance/class_attendance_bloc.dart';
import '../bloc/class_attendance/class_attendance_event.dart';
import '../forms/class_attendance_form.dart';

/// Trang Điểm danh lớp hằng ngày dành cho Giáo viên (`Page` — chỉ khởi tạo [ClassAttendanceBloc] và bọc [ClassAttendanceForm]).
///
/// Tuân thủ nghiêm ngặt quy tắc `R03` và `R04` (≤ 90 dòng).
class ClassAttendancePage extends StatelessWidget {
  const ClassAttendancePage({
    super.key,
    required this.classroomId,
    required this.className,
    this.students = const [],
  });

  /// Mã định danh của lớp học.
  final String classroomId;

  /// Tên hiển thị của lớp học.
  final String className;

  /// Danh sách học sinh của lớp để khởi tạo bảng điểm danh.
  final List<StudentSummary> students;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ClassAttendanceBloc>(
      create: (context) =>
          ClassAttendanceBloc(
            getClassAttendanceUseCase: context
                .read<GetClassAttendanceUseCase>(),
            submitBulkAttendanceUseCase: context
                .read<SubmitBulkAttendanceUseCase>(),
            updateAttendanceRecordUseCase: context
                .read<UpdateAttendanceRecordUseCase>(),
            getStudentsUseCase: context.read<GetStudentsUseCase>(),
          )..add(
            ClassAttendanceStarted(classroomId: classroomId, roster: students),
          ),
      child: Scaffold(
        appBar: AppBar(title: Text('Điểm danh lớp $className')),
        body: const SafeArea(child: ClassAttendanceForm()),
      ),
    );
  }
}
