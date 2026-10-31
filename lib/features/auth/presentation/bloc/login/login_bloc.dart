import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/usecases/login_usecase.dart';
import 'login_event.dart';
import 'login_state.dart';

/// Bloc quản lý toàn bộ trạng thái và nghiệp vụ của màn hình Đăng nhập.
///
/// Nhận các sự kiện từ `LoginForm` và ủy quyền gọi API xác thực thông qua [LoginUseCase].
class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc({required this._loginUseCase}) : super(const LoginState()) {
    on<LoginUsernameChanged>(_onUsernameChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginPasswordVisibilityToggled>(_onPasswordVisibilityToggled);
    on<LoginSubmitted>(_onSubmitted);
  }

  final LoginUseCase _loginUseCase;

  /// Cập nhật tên đăng nhập và xóa thông báo lỗi cũ khi người dùng gõ phím.
  void _onUsernameChanged(
    LoginUsernameChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        username: event.username,
        status: LoginSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Cập nhật mật khẩu và xóa thông báo lỗi cũ khi người dùng gõ phím.
  void _onPasswordChanged(
    LoginPasswordChanged event,
    Emitter<LoginState> emit,
  ) {
    emit(
      state.copyWith(
        password: event.password,
        status: LoginSubmissionStatus.initial,
        clearError: true,
      ),
    );
  }

  /// Đảo trạng thái ẩn/hiện mật khẩu trên ô nhập.
  void _onPasswordVisibilityToggled(
    LoginPasswordVisibilityToggled event,
    Emitter<LoginState> emit,
  ) {
    emit(state.copyWith(isPasswordObscured: !state.isPasswordObscured));
  }

  /// Xử lý gửi yêu cầu đăng nhập:
  /// 1. Chặn gửi lặp nếu đang ở trạng thái [LoginSubmissionStatus.submitting].
  /// 2. Kiểm tra điều kiện đầu vào cơ bản.
  /// 3. Gọi [_loginUseCase] và phát trạng thái thành công hoặc lỗi tương ứng.
  Future<void> _onSubmitted(
    LoginSubmitted event,
    Emitter<LoginState> emit,
  ) async {
    if (state.status == LoginSubmissionStatus.submitting) return;

    final usernameError = Validators.validateUsername(state.username);
    if (usernameError != null) {
      emit(
        state.copyWith(
          status: LoginSubmissionStatus.failure,
          errorMessage: usernameError,
        ),
      );
      return;
    }

    if (state.password.isEmpty) {
      emit(
        state.copyWith(
          status: LoginSubmissionStatus.failure,
          errorMessage: 'Vui lòng nhập mật khẩu.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: LoginSubmissionStatus.submitting,
        clearError: true,
      ),
    );

    try {
      final user = await _loginUseCase(
        LoginParams(username: state.username.trim(), password: state.password),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: LoginSubmissionStatus.success,
          authenticatedUser: user,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: LoginSubmissionStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }
}
