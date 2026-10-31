import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';

/// Ô nhập Mật khẩu có nút ẩn/hiện trên `LoginForm`.
class PasswordInputField extends StatelessWidget {
  const PasswordInputField({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<LoginBloc, LoginState, (bool, bool)>(
      selector: (state) => (
        state.isPasswordObscured,
        state.status == LoginSubmissionStatus.submitting,
      ),
      builder: (context, tuple) {
        final (isObscured, isSubmitting) = tuple;
        return TextField(
          key: const Key('loginForm_passwordInput_textField'),
          enabled: !isSubmitting,
          obscureText: isObscured,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Mật khẩu',
            hintText: 'Nhập mật khẩu',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: isObscured ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              onPressed: () {
                context.read<LoginBloc>().add(
                  const LoginPasswordVisibilityToggled(),
                );
              },
              icon: Icon(
                isObscured
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          onChanged: (value) {
            context.read<LoginBloc>().add(LoginPasswordChanged(value));
          },
          onSubmitted: (_) {
            context.read<LoginBloc>().add(const LoginSubmitted());
          },
        );
      },
    );
  }
}
