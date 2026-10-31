import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../students/domain/usecases/get_student_detail_usecase.dart';
import '../../domain/entities/pickup_record.dart';
import '../../domain/usecases/cancel_pickup_record_usecase.dart';
import '../../domain/usecases/confirm_pickup_record_usecase.dart';
import '../../domain/usecases/create_pickup_record_usecase.dart';
import '../../domain/usecases/get_pickup_records_usecase.dart';
import '../bloc/pickup_bloc.dart';
import '../bloc/pickup_event.dart';
import '../forms/pickup_list_form.dart';

/// Trang danh sách lịch đón trẻ (`Page` — khởi tạo [PickupBloc] và bọc [PickupListForm]).
class PickupListPage extends StatelessWidget {
  const PickupListPage({
    super.key,
    this.studentId,
    this.studentName,
    this.classroomId,
    this.className,
    this.canConfirm = false,
    this.pickers = const [],
  });

  final String? studentId;
  final String? studentName;
  final String? classroomId;
  final String? className;
  final bool canConfirm;
  final List<PickupPickerCandidate> pickers;

  @override
  Widget build(BuildContext context) {
    final title = className != null && className!.isNotEmpty
        ? 'Đón trẻ — $className'
        : (studentName != null && studentName!.isNotEmpty
              ? 'Lịch đón — $studentName'
              : 'Lịch đón trẻ');

    return BlocProvider<PickupBloc>(
      create: (context) =>
          PickupBloc(
            getPickupRecordsUseCase: context.read<GetPickupRecordsUseCase>(),
            createPickupRecordUseCase: context
                .read<CreatePickupRecordUseCase>(),
            cancelPickupRecordUseCase: context
                .read<CancelPickupRecordUseCase>(),
            confirmPickupRecordUseCase: context
                .read<ConfirmPickupRecordUseCase>(),
            getStudentDetailUseCase: context.read<GetStudentDetailUseCase>(),
          )..add(
            PickupRecordsRequested(
              studentId: studentId,
              classroomId: classroomId,
            ),
          ),
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: PickupListForm(
            studentId: studentId,
            studentName: studentName,
            classroomId: classroomId,
            className: className,
            canConfirm: canConfirm,
            pickers: pickers,
          ),
        ),
      ),
    );
  }
}
