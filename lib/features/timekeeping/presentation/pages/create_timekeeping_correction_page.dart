import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_timekeeping_correction_usecase.dart';
import '../bloc/timekeeping_bloc.dart';
import '../forms/create_timekeeping_correction_form.dart';

/// Trang tạo mới đơn chấm công bù / điều chỉnh giờ công (`CreateTimekeepingCorrectionPage`).
///
/// Tuân thủ `R07`: chỉ cấp [BlocProvider] cho [TimekeepingBloc] và bọc [CreateTimekeepingCorrectionForm].
class CreateTimekeepingCorrectionPage extends StatelessWidget {
  const CreateTimekeepingCorrectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimekeepingBloc>(
      create: (ctx) => TimekeepingBloc(
        createCorrectionUseCase: ctx.read<CreateTimekeepingCorrectionUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Đơn chấm công bù')),
        body: const SafeArea(child: CreateTimekeepingCorrectionForm()),
      ),
    );
  }
}
