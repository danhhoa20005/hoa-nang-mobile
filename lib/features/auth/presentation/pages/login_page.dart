import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../bloc/login/login_bloc.dart';
import '../forms/login_form.dart';

/// Trang Đăng nhập (`Page` — chỉ khởi tạo [LoginBloc] và bọc [LoginForm]).
///
/// Tuân thủ nghiêm ngặt quy tắc `R03` và `R04` (≤ 90 dòng).
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LoginBloc>(
      create: (context) =>
          LoginBloc(loginUseCase: context.read<LoginUseCase>()),
      child: const Scaffold(body: SafeArea(child: LoginForm())),
    );
  }
}
