import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/constants/app_strings.dart';
import '../../core/error/app_exception.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import 'session_event.dart';
import 'session_state.dart';

/// Bloc quản lý phiên đăng nhập cấp toàn ứng dụng.
///
/// Tuân thủ quy tắc `R05` và `R10`: không tin vào việc "có token là đã đăng nhập",
/// bắt buộc gọi `GET /api/auth/me` để xác minh lại vai trò từ máy chủ khi mở app.
class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required this._getCurrentUserUseCase,
    required this._logoutUseCase,
  }) : super(const SessionState()) {
    on<SessionRestoreRequested>(_onRestoreRequested);
    on<SessionUserAuthenticated>(_onUserAuthenticated);
    on<SessionLogoutRequested>(_onLogoutRequested);
    on<SessionExpiredDetected>(_onExpiredDetected);
  }

  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LogoutUseCase _logoutUseCase;

  /// Khôi phục phiên làm việc từ token bảo mật và xác minh qua `/api/auth/me`.
  Future<void> _onRestoreRequested(
    SessionRestoreRequested event,
    Emitter<SessionState> emit,
  ) async {
    emit(state.copyWith(status: SessionStatus.checking, clearMessage: true));

    try {
      final user = await _getCurrentUserUseCase();
      if (emit.isDone) return;

      if (user == null) {
        emit(const SessionState(status: SessionStatus.unauthenticated));
        return;
      }

      emit(SessionState(status: SessionStatus.authenticated, user: user));
    } on AppException catch (error) {
      if (emit.isDone) return;
      if (error.code == AppErrorCode.unauthorized ||
          error.code == AppErrorCode.forbidden) {
        await _logoutUseCase();
        if (emit.isDone) return;
        emit(
          SessionState(
            status: SessionStatus.unauthenticated,
            message: error.userMessage,
          ),
        );
      } else {
        emit(
          SessionState(
            status: SessionStatus.restoreFailed,
            message: error.userMessage,
          ),
        );
      }
    }
  }

  /// Cập nhật phiên ngay sau khi đăng nhập thành công.
  void _onUserAuthenticated(
    SessionUserAuthenticated event,
    Emitter<SessionState> emit,
  ) {
    emit(SessionState(status: SessionStatus.authenticated, user: event.user));
  }

  /// Xử lý đăng xuất chủ động từ người dùng hoặc sau khi đổi mật khẩu.
  Future<void> _onLogoutRequested(
    SessionLogoutRequested event,
    Emitter<SessionState> emit,
  ) async {
    await _logoutUseCase();
    if (emit.isDone) return;
    emit(
      SessionState(
        status: SessionStatus.unauthenticated,
        message: event.reason,
      ),
    );
  }

  /// Xử lý khi `AuthInterceptor` phát hiện mã `401 Unauthorized` từ bất kỳ API nào.
  Future<void> _onExpiredDetected(
    SessionExpiredDetected event,
    Emitter<SessionState> emit,
  ) async {
    if (state.status == SessionStatus.unauthenticated) return;
    await _logoutUseCase();
    if (emit.isDone) return;
    emit(
      const SessionState(
        status: SessionStatus.unauthenticated,
        message: AppStrings.unauthorizedError,
      ),
    );
  }
}
