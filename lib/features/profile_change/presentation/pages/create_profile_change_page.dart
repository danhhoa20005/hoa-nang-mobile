import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/create_profile_change_request_usecase.dart';
import '../bloc/profile_change_bloc.dart';
import '../forms/create_profile_change_form.dart';

/// Trang tạo mới yêu cầu chỉnh sửa hồ sơ học sinh (`CreateProfileChangePage`).
///
/// Tuân thủ `R07`: chỉ cấp [BlocProvider] cho [ProfileChangeBloc] và bọc [CreateProfileChangeForm].
class CreateProfileChangePage extends StatelessWidget {
  const CreateProfileChangePage({
    super.key,
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileChangeBloc>(
      create: (ctx) => ProfileChangeBloc(
        createRequestUseCase: ctx.read<CreateProfileChangeRequestUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: Text('Đề xuất sửa hồ sơ — $studentName')),
        body: SafeArea(
          child: CreateProfileChangeForm(
            studentId: studentId,
            studentName: studentName,
          ),
        ),
      ),
    );
  }
}
