import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/pickup_record.dart';
import '../../domain/usecases/cancel_pickup_record_usecase.dart';
import '../../domain/usecases/confirm_pickup_record_usecase.dart';
import '../../domain/usecases/create_pickup_record_usecase.dart';
import '../../domain/usecases/get_pickup_records_usecase.dart';
import '../bloc/pickup_bloc.dart';
import '../forms/create_pickup_form.dart';

/// Trang đăng ký lịch đón trẻ mới (`Page` — khởi tạo [PickupBloc] và bọc [CreatePickupForm]).
class CreatePickupPage extends StatelessWidget {
  const CreatePickupPage({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.pickers,
  });

  final String studentId;
  final String studentName;
  final List<PickupPickerCandidate> pickers;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PickupBloc>(
      create: (context) => PickupBloc(
        getPickupRecordsUseCase: context.read<GetPickupRecordsUseCase>(),
        createPickupRecordUseCase: context.read<CreatePickupRecordUseCase>(),
        cancelPickupRecordUseCase: context.read<CancelPickupRecordUseCase>(),
        confirmPickupRecordUseCase: context.read<ConfirmPickupRecordUseCase>(),
        initialPickerId: pickers.isNotEmpty ? pickers.first.id : '',
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Đăng ký đón trẻ')),
        body: SafeArea(
          child: CreatePickupForm(
            studentId: studentId,
            studentName: studentName,
            pickers: pickers,
          ),
        ),
      ),
    );
  }
}
