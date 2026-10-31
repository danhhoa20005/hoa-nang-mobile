import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/checkout_guard_visitor_usecase.dart';
import '../../domain/usecases/get_guard_dashboard_usecase.dart';
import '../bloc/guard_bloc.dart';
import '../bloc/guard_event.dart';
import '../forms/guard_dashboard_form.dart';

/// Trang tổng quan trực cổng dành cho Bảo vệ (`GuardDashboardPage` — `P2-01`).
///
/// Tuân thủ `R07`: chỉ khởi tạo [BlocProvider] cho [GuardBloc] và bọc [GuardDashboardForm].
class GuardDashboardPage extends StatelessWidget {
  const GuardDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GuardBloc>(
      create: (ctx) => GuardBloc(
        getDashboardUseCase: ctx.read<GetGuardDashboardUseCase>(),
        checkoutVisitorUseCase: ctx.read<CheckoutGuardVisitorUseCase>(),
      )..add(const GuardDashboardRequested()),
      child: Scaffold(
        appBar: AppBar(title: const Text('Trực cổng an ninh')),
        body: const SafeArea(child: GuardDashboardForm()),
      ),
    );
  }
}
