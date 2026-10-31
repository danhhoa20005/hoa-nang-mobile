import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/app_exception.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/usecases/change_password_usecase.dart';
import 'change_password_event.dart';
import 'change_password_state.dart';

/// Bloc quản lý biểu mẫu và nghiệp vụ Đổi mật khẩu tài khoản.
class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  ChangePasswordBloc({required this._changePasswordUseCase})
    : super(const ChangePasswordState()) {
    on<CurrentPasswordChanged>(_onCurrentPasswordChanged);
    on<NewPasswordChanged>(_onNewPasswordChanged);
    on<ConfirmPasswordChanged>(_onConfirmPasswordChanged);
    on<ChangePasswordSubmitted>(_onSubmitted);
  }

  final ChangePasswordUseCase _changePasswordUseCase;

  /// Cập nhật mật khẩu hiện tại trong state.
  void _onCurrentPasswordChanged(
    CurrentPasswordChanged event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(
      state.copyWith(
        currentPassword: event.currentPassword,
        status: ChangePasswordStatus.initial,
        clearMessage: true,
      ),
    );
  }

  /// Cập nhật mật khẩu mới trong state.
  void _onNewPasswordChanged(
    NewPasswordChanged event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(
      state.copyWith(
        newPassword: event.newPassword,
        status: ChangePasswordStatus.initial,
        clearMessage: true,
      ),
    );
  }

  /// Cập nhật mật khẩu xác nhận trong state.
  void _onConfirmPasswordChanged(
    ConfirmPasswordChanged event,
    Emitter<ChangePasswordState> emit,
  ) {
    emit(
      state.copyWith(
        confirmPassword: event.confirmPassword,
        status: ChangePasswordStatus.initial,
        clearMessage: true,
      ),
    );
  }

  /// Kiểm tra hợp lệ theo quy tắc của `authController.changeMyPassword` và gửi yêu cầu.
  Future<void> _onSubmitted(
    ChangePasswordSubmitted event,
    Emitter<ChangePasswordState> emit,
  ) async {
    if (state.isSubmitting) return;

    if (state.currentPassword.isEmpty) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          message: 'Vui lòng nhập mật khẩu hiện tại.',
        ),
      );
      return;
    }

    final newPasswordError = Validators.validatePassword(state.newPassword);
    if (newPasswordError != null) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          message: newPasswordError,
        ),
      );
      return;
    }

    if (state.currentPassword == state.newPassword) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          message: 'Mật khẩu mới phải khác mật khẩu hiện tại.',
        ),
      );
      return;
    }

    if (state.newPassword != state.confirmPassword) {
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          message: 'Mật khẩu xác nhận không khớp với mật khẩu mới.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ChangePasswordStatus.submitting,
        clearMessage: true,
      ),
    );

    try {
      final serverMessage = await _changePasswordUseCase(
        ChangePasswordParams(
          currentPassword: state.currentPassword,
          newPassword: state.newPassword,
        ),
      );
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: ChangePasswordStatus.submitted,
          message: serverMessage,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: ChangePasswordStatus.failure,
          message: error.userMessage,
        ),
      );
    }
  }
}
