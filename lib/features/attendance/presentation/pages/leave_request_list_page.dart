import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_leave_requests_usecase.dart';
import '../bloc/leave_request/leave_request_bloc.dart';
import '../bloc/leave_request/leave_request_event.dart';
import '../forms/leave_request_list_form.dart';

/// Trang Danh sách đơn xin nghỉ học (`Page` — chỉ khởi tạo [LeaveRequestBloc] và bọc [LeaveRequestListForm]).
///
/// Tuân thủ nghiêm ngặt quy tắc `R03` và `R04` (≤ 90 dòng).
class LeaveRequestListPage extends StatelessWidget {
  const LeaveRequestListPage({super.key, this.studentId, this.studentName});

  /// Mã định danh học sinh (nếu xem đơn nghỉ của một con cụ thể).
  final String? studentId;

  /// Họ và tên học sinh.
  final String? studentName;

  @override
  Widget build(BuildContext context) {
    final titleText = (studentName != null && studentName!.isNotEmpty)
        ? 'Đơn xin nghỉ: $studentName'
        : 'Danh sách đơn xin nghỉ';

    return BlocProvider<LeaveRequestBloc>(
      create: (context) => LeaveRequestBloc(
        getLeaveRequestsUseCase: context.read<GetLeaveRequestsUseCase>(),
      )..add(LeaveRequestsLoaded(studentId: studentId)),
      child: Scaffold(
        appBar: AppBar(title: Text(titleText)),
        body: SafeArea(
          child: LeaveRequestListForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
