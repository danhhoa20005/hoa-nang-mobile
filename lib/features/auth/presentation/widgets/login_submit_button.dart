import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';

/// Nút gửi biểu mẫu Đăng nhập, tự động vô hiệu hóa khi đang gửi (`submitting`).
class LoginSubmitButton extends StatelessWidget {
  const LoginSubmitButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<LoginBloc, LoginState, (bool, bool)>(
      selector: (state) =>
          (state.canSubmit, state.status == LoginSubmissionStatus.submitting),
      builder: (context, tuple) {
        final (canSubmit, isSubmitting) = tuple;
        return ElevatedButton(
          key: const Key('loginForm_submit_elevatedButton'),
          onPressed: canSubmit
              ? () => context.read<LoginBloc>().add(const LoginSubmitted())
              : null,
          child: isSubmitting
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : const Text('Đăng nhập'),
        );
      },
    );
  }
}
