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
    String? initialSchoolCode,
  }) : _login = login,
       _restore = restoreSession,
       _logout = logout,
       _repository = repository,
       super(AuthState(lastSchoolCode: initialSchoolCode)) {
    on<AuthStarted>(_onStarted, transformer: droppable());
    on<AuthLoginRequested>(_onLogin, transformer: droppable());
    on<AuthSessionRevalidated>(_onRevalidated, transformer: droppable());
    on<AuthSessionEndEvent>(_onSessionEnd, transformer: sequential());
    on<AuthUserProfileSynced>(_onProfileSynced);
    on<AuthMaintenanceNotified>((e, emit) => emit(state.copyWith(maintenanceFailure: e.failure)));
    on<AuthMaintenanceDismissed>((_, emit) => emit(state.copyWith(clearMaintenanceFailure: true)));
    on<AuthMessageDismissed>(
      (_, emit) => emit(state.copyWith(clearLoginFailure: true, loginStatus: SubmitStatus.idle)),
    );
    _expirySub = sessionEvents.onExpired.listen((f) {
      if (!isClosed) add(AuthSessionExpired(f));
    });
    _moduleDesyncSub = sessionEvents.onModuleGateDesync.listen((_) {
      if (!isClosed && state.status == AuthStatus.authenticated) add(const AuthSessionRevalidated());
    });
    _maintenanceSub = sessionEvents.onMaintenance.listen((f) {
      if (!isClosed && state.status == AuthStatus.authenticated) add(AuthMaintenanceNotified(f));
    });
  }

  final LoginUseCase _login;
  final RestoreSessionUseCase _restore;
  final LogoutUseCase _logout;
  final AuthRepository _repository;
  late final StreamSubscription<Failure> _expirySub;
  late final StreamSubscription<void> _moduleDesyncSub;
  late final StreamSubscription<Failure> _maintenanceSub;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final result = await _restore();
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        failure.isSessionInvalidated
            ? AuthState(
                status: AuthStatus.unauthenticated,
                signedOutReason: SignedOutReason.sessionExpired,
                sessionExpiredFailure: failure,
                lastSchoolCode: state.lastSchoolCode,
              )
            : AuthState(
                status: AuthStatus.unauthenticated,
                restoreFailure: failure,
                lastSchoolCode: state.lastSchoolCode,
              ),
      ),
      (session) => emit(
        session == null
            ? AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: state.lastSchoolCode)
            : AuthState(
                status: AuthStatus.authenticated,
                session: session,
                lastSchoolCode: session.tenant.code.isEmpty ? state.lastSchoolCode : session.tenant.code,
              ),
      ),
    );
  }

  Future<void> _onLogin(AuthLoginRequested event, Emitter<AuthState> emit) async {
    emit(
      state.copyWith(
        loginStatus: SubmitStatus.submitting,
        clearLoginFailure: true,
        clearRestoreFailure: true,
        clearSessionExpiredFailure: true,
      ),
    );
    final result = await _login(
      LoginCredentials(username: event.username, password: event.password, schoolCode: event.schoolCode),
    );
    if (emit.isDone) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          loginStatus: SubmitStatus.failure,
          loginFailure: failure,
          requiresSchoolCode: state.requiresSchoolCode || failure.code == 'SCHOOL_CODE_REQUIRED',
        ),
      ),
      (session) => emit(
        AuthState(
          status: AuthStatus.authenticated,
          session: session,
          loginStatus: SubmitStatus.success,
          lastSchoolCode: session.tenant.code.isEmpty ? state.lastSchoolCode : session.tenant.code,
        ),
      ),
    );
  }

  /// SECURITY: xác thực lại phiên khi app quay lại từ nền.
  /// Cập nhật `tenant.enabledModules` mới nhất; chỉ đăng xuất khi server xác
  /// nhận thu hồi/khóa phiên, giữ nguyên phiên nếu mất mạng tạm thời.
  Future<void> _onRevalidated(AuthSessionRevalidated event, Emitter<AuthState> emit) async {
    if (state.status != AuthStatus.authenticated) return;
    final result = await _restore();
    if (emit.isDone || state.status != AuthStatus.authenticated) return;
    result.fold(
      (failure) {
        if (failure.isSessionInvalidated) {
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              signedOutReason: SignedOutReason.sessionExpired,
              sessionExpiredFailure: failure,
              lastSchoolCode: state.lastSchoolCode,
            ),
          );
        }
      },
      (session) {
        if (session == null) {
          emit(
            AuthState(
              status: AuthStatus.unauthenticated,
              signedOutReason: SignedOutReason.sessionExpired,
              lastSchoolCode: state.lastSchoolCode,
            ),
          );
        } else if (session != state.session || state.maintenanceFailure != null) {
          emit(state.copyWith(session: session, clearMaintenanceFailure: true));
        }
      },
    );
  }

  void _onProfileSynced(AuthUserProfileSynced event, Emitter<AuthState> emit) {
    final current = state.session;
    if (current == null || state.status != AuthStatus.authenticated) return;
    emit(
      state.copyWith(
        session: AuthSession(
          user: current.user.copyWith(fullName: event.fullName, phone: event.phone, email: event.email),
          tenant: current.tenant,
        ),
      ),
    );
  }

  Future<void> _onSessionEnd(AuthSessionEndEvent event, Emitter<AuthState> emit) async {
    switch (event) {
      case AuthSessionExpired(:final failure):
        if (state.status != AuthStatus.authenticated) return;
        await _repository.clearLocalSession();
        if (emit.isDone) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.sessionExpired,
            sessionExpiredFailure: failure,
            lastSchoolCode: state.lastSchoolCode,
          ),
        );
      case AuthLogoutRequested(:final allDevices):
        await _logout(allDevices: allDevices);
        if (emit.isDone) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.loggedOut,
            lastSchoolCode: state.lastSchoolCode,
          ),
        );
      case AuthPasswordChanged():
        await _repository.clearLocalSession();
        if (emit.isDone) return;
        emit(
          AuthState(
            status: AuthStatus.unauthenticated,
            signedOutReason: SignedOutReason.passwordChanged,
            lastSchoolCode: state.lastSchoolCode,
          ),
        );
      case AuthSwitchAccountRequested():
        await _repository.clearLocalSession();
        if (emit.isDone) return;
        emit(AuthState(status: AuthStatus.unauthenticated, lastSchoolCode: state.lastSchoolCode));
    }
  }

  @override
  Future<void> close() async {
    await _expirySub.cancel();
    await _moduleDesyncSub.cancel();
    await _maintenanceSub.cancel();
    return super.close();
  }
}
