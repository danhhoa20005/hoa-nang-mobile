import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/change_password_usecase.dart';
import '../bloc/change_password/change_password_bloc.dart';
import '../forms/change_password_form.dart';

/// Trang Đổi mật khẩu (`Page` — chỉ khởi tạo [ChangePasswordBloc] và bọc [ChangePasswordForm]).
class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChangePasswordBloc>(
      create: (context) => ChangePasswordBloc(
        changePasswordUseCase: context.read<ChangePasswordUseCase>(),
      ),
      child: Scaffold(
        appBar: AppBar(title: const Text('Đổi mật khẩu')),
        body: const SafeArea(child: ChangePasswordForm()),
      ),
    );
  }
}
