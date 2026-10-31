import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/login/login_bloc.dart';
import '../bloc/login/login_event.dart';
import '../bloc/login/login_state.dart';

/// Ô nhập Tên đăng nhập trên `LoginForm`.
///
/// Sử dụng `BlocSelector` để chỉ dựng lại khi trạng thái `submitting` thay đổi,
/// và gửi `LoginUsernameChanged` vào `LoginBloc`.
class UsernameInputField extends StatelessWidget {
  const UsernameInputField({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<LoginBloc, LoginState, bool>(
      selector: (state) => state.status == LoginSubmissionStatus.submitting,
      builder: (context, isSubmitting) {
        return TextField(
          key: const Key('loginForm_usernameInput_textField'),
          enabled: !isSubmitting,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Tên đăng nhập',
            hintText: 'Nhập tên tài khoản nhà trường cấp',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
          onChanged: (value) {
            context.read<LoginBloc>().add(LoginUsernameChanged(value));
          },
        );
      },
    );
  }
}
