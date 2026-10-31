import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_my_timekeeping_usecase.dart';
import '../../domain/usecases/manual_check_in_usecase.dart';
import '../bloc/timekeeping_bloc.dart';
import '../bloc/timekeeping_event.dart';
import '../forms/staff_timekeeping_form.dart';

/// Trang chấm công cá nhân dành cho Giáo viên và Bảo vệ (`StaffTimekeepingPage` — `P2-02`).
///
/// Tuân thủ `R07`: chỉ cấp [BlocProvider] cho [TimekeepingBloc] và bọc [StaffTimekeepingForm].
class StaffTimekeepingPage extends StatelessWidget {
  const StaffTimekeepingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TimekeepingBloc>(
      create: (ctx) => TimekeepingBloc(
        getMyTimekeepingUseCase: ctx.read<GetMyTimekeepingUseCase>(),
        manualCheckInUseCase: ctx.read<ManualCheckInUseCase>(),
      )..add(const MyTimekeepingRequested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Chấm công nhân sự')),
        body: const SafeArea(child: StaffTimekeepingForm()),
      ),
    );
  }
}
