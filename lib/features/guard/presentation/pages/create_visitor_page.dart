import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_guard_visitor_usecase.dart';
import '../bloc/guard_bloc.dart';
import '../forms/create_visitor_form.dart';

/// Trang ghi nhận khách vào cổng trường (`CreateVisitorPage`).
///
/// Tuân thủ `R07`: chỉ cấp [BlocProvider] cho [GuardBloc] và bọc [CreateVisitorForm].
class CreateVisitorPage extends StatelessWidget {
  const CreateVisitorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GuardBloc>(
      create: (ctx) => GuardBloc(
        createVisitorUseCase: ctx.read<CreateGuardVisitorUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Ghi nhận khách vào trường')),
        body: const SafeArea(child: CreateVisitorForm()),
      ),
    );
  }
}
