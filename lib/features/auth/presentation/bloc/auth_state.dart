part of 'auth_bloc.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

/// Lý do đang ở trạng thái chưa đăng nhập (để hiển thị đúng ngữ cảnh).
enum SignedOutReason { none, loggedOut, sessionExpired, passwordChanged }

final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.session,
    this.loginStatus = SubmitStatus.idle,
    this.loginFailure,
    this.requiresSchoolCode = false,
    this.signedOutReason = SignedOutReason.none,
    this.restoreFailure,
  });

  final AuthStatus status;
  final AuthSession? session;
  final SubmitStatus loginStatus;
  final Failure? loginFailure;

  /// true sau khi server trả `SCHOOL_CODE_REQUIRED` — hiện ô nhập mã trường.
  final bool requiresSchoolCode;
  final SignedOutReason signedOutReason;

  /// Lỗi khôi phục phiên không phải 401 (mất mạng lúc mở app).
  final Failure? restoreFailure;

  UserRole? get role => session?.user.role;

  AuthState copyWith({
    AuthStatus? status,
    AuthSession? session,
    bool clearSession = false,
    SubmitStatus? loginStatus,
    Failure? loginFailure,
    bool clearLoginFailure = false,
    bool? requiresSchoolCode,
    SignedOutReason? signedOutReason,
    Failure? restoreFailure,
    bool clearRestoreFailure = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      session: clearSession ? null : (session ?? this.session),
      loginStatus: loginStatus ?? this.loginStatus,
      loginFailure: clearLoginFailure ? null : (loginFailure ?? this.loginFailure),
      requiresSchoolCode: requiresSchoolCode ?? this.requiresSchoolCode,
      signedOutReason: signedOutReason ?? this.signedOutReason,
      restoreFailure: clearRestoreFailure ? null : (restoreFailure ?? this.restoreFailure),
    );
  }

  @override
  List<Object?> get props => [
    status,
    session,
    loginStatus,
    loginFailure,
    requiresSchoolCode,
    signedOutReason,
    restoreFailure,
  ];
}
