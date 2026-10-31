import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_student_attendance_usecase.dart';
import '../bloc/student_attendance/student_attendance_bloc.dart';
import '../bloc/student_attendance/student_attendance_event.dart';
import '../forms/student_attendance_form.dart';

/// Trang Lịch sử điểm danh của học sinh (`Page` — chỉ khởi tạo [StudentAttendanceBloc] và bọc [StudentAttendanceForm]).
///
/// Tuân thủ nghiêm ngặt quy tắc `R03` và `R04` (≤ 90 dòng).
class StudentAttendancePage extends StatelessWidget {
  const StudentAttendancePage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  /// Mã định danh của học sinh cần xem điểm danh.
  final String studentId;

  /// Họ và tên của học sinh hiển thị trên thanh tiêu đề.
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StudentAttendanceBloc>(
      create: (context) => StudentAttendanceBloc(
        getStudentAttendanceUseCase: context
            .read<GetStudentAttendanceUseCase>(),
      )..add(StudentAttendanceStarted(studentId: studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text('Điểm danh: $studentName')),
        body: const SafeArea(child: StudentAttendanceForm()),
      ),
    );
  }
}
