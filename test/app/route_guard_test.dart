import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';

const _tenant = Tenant(id: 't', code: 'A', name: 'A', status: 'active');

AuthState _auth(UserRole role, [String raw = '']) => AuthState(
      status: AuthStatus.authenticated,
      session: AuthSession(
        user: AuthUser(id: 'u', username: 'u', role: role, rawRole: raw.isEmpty ? role.name : raw, fullName: 'X'),
        tenant: _tenant,
      ),
    );

void main() {
  group('resolveRedirect', () {
    test('chưa biết phiên → splash', () {
      expect(resolveRedirect(const AuthState(), AppPaths.parentHome), AppPaths.splash);
      expect(resolveRedirect(const AuthState(), AppPaths.splash), isNull);
    });

    test('chưa đăng nhập → login; mất mạng khi khôi phục → ở splash', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, '/parent/tuition'), AppPaths.login);
      expect(resolveRedirect(signedOut, AppPaths.login), isNull);
      const offline = AuthState(status: AuthStatus.unauthenticated, restoreFailure: NetworkFailure());
      expect(resolveRedirect(offline, AppPaths.login), AppPaths.splash);
    });

    test('phụ huynh không thể mở deep link /teacher (và ngược lại)', () {
      expect(resolveRedirect(_auth(UserRole.parent), '/teacher/attendance'), AppPaths.parentHome);
      expect(resolveRedirect(_auth(UserRole.teacher), '/parent/tuition/abc'), AppPaths.teacherHome);
      expect(resolveRedirect(_auth(UserRole.parent), '/parentx/evil'), AppPaths.parentHome);
    });

    test('đúng vai trò thì cho phép; login/splash chuyển về trang chủ vai trò', () {
      expect(resolveRedirect(_auth(UserRole.parent), '/parent/tuition'), isNull);
      expect(resolveRedirect(_auth(UserRole.teacher), AppPaths.login), AppPaths.teacherHome);
      expect(resolveRedirect(_auth(UserRole.teacher), AppPaths.changePassword), isNull);
    });

    test('vai trò không hỗ trợ (admin, accountant...) → trang unsupported', () {
      final admin = _auth(UserRole.unsupported, 'admin');
      expect(resolveRedirect(admin, AppPaths.parentHome), AppPaths.unsupportedRole);
      expect(resolveRedirect(admin, AppPaths.unsupportedRole), isNull);
    });
  });
}
