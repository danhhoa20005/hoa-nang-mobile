import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/session/session_events.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

part 'auth_event.dart';
part 'auth_state.dart';

/// Nguồn sự thật duy nhất về phiên đăng nhập ở tầng presentation.
///
/// SECURITY: Router chuyển hướng dựa trên [AuthState.role] lấy từ server.
/// Không có cơ chế chuyển vai trò trên UI.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required LoginUseCase login,
    required RestoreSessionUseCase restoreSession,
    required LogoutUseCase logout,
    required AuthRepository repository,
    required SessionEvents sessionEvents,
  }) : _login = login,
       _restore = restoreSession,
       _logout = logout,
       _repository = repository,
       super(const AuthState()) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<AuthLoginRequested>(_onLogin, transformer: droppable());
    on<AuthSessionExpired>(_onExpired, transformer: sequential());
    on<AuthLogoutRequested>(_onLogout, transformer: droppable());
    on<AuthPasswordChanged>(_onPasswordChanged, transformer: droppable());
    on<AuthMessageDismissed>(
      (_, emit) => emit(state.copyWith(clearLoginFailure: true, loginStatus: SubmitStatus.idle)),
    );
    _expirySub = sessionEvents.onExpired.listen((f) => add(AuthSessionExpired(f)));
  }

  final LoginUseCase _login;
  final RestoreSessionUseCase _restore;
  final LogoutUseCase _logout;
  final AuthRepository _repository;
  late final StreamSubscription<UnauthorizedFailure> _expirySub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final result = await _restore();
    result.fold(
      (failure) => emit(
        failure is UnauthorizedFailure
            ? const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.sessionExpired)
            : AuthState(status: AuthStatus.unauthenticated, restoreFailure: failure),
      ),
      (session) => emit(
        session == null
            ? const AuthState(status: AuthStatus.unauthenticated)
            : AuthState(status: AuthStatus.authenticated, session: session),
      ),
    );
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(loginStatus: SubmitStatus.submitting, clearLoginFailure: true, clearRestoreFailure: true));
    final result = await _login(
      LoginCredentials(username: event.username, password: event.password, schoolCode: event.schoolCode),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          loginStatus: SubmitStatus.failure,
          loginFailure: failure,
          requiresSchoolCode: state.requiresSchoolCode || failure.code == 'SCHOOL_CODE_REQUIRED',
        ),
      ),
      (session) =>
          emit(AuthState(status: AuthStatus.authenticated, session: session, loginStatus: SubmitStatus.success)),
    );
  }

  Future<void> _onExpired(AuthSessionExpired event, Emitter<AuthState> emit) async {
    if (state.status != AuthStatus.authenticated) return;
    await _repository.clearLocalSession();
    emit(const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.sessionExpired));
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    await _logout();
    emit(const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.loggedOut));
  }

  Future<void> _onPasswordChanged(AuthPasswordChanged event, Emitter<AuthState> emit) async {
    await _repository.clearLocalSession();
    emit(const AuthState(status: AuthStatus.unauthenticated, signedOutReason: SignedOutReason.passwordChanged));
  }

  @override
  Future<void> close() async {
    await _expirySub.cancel();
    return super.close();
  }
}
