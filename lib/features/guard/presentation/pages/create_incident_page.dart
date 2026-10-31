import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_security_incident_usecase.dart';
import '../bloc/guard_bloc.dart';
import '../forms/create_incident_form.dart';

/// Trang tạo báo cáo sự cố an ninh cổng trường (`CreateIncidentPage`).
///
/// Tuân thủ `R07`: chỉ cấp [BlocProvider] cho [GuardBloc] và bọc [CreateIncidentForm].
class CreateIncidentPage extends StatelessWidget {
  const CreateIncidentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GuardBloc>(
      create: (ctx) => GuardBloc(
        createIncidentUseCase: ctx.read<CreateSecurityIncidentUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Báo cáo sự cố an ninh')),
        body: const SafeArea(child: CreateIncidentForm()),
      ),
    );
  }
}
