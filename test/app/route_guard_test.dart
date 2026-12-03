import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/router/app_paths.dart';
import 'package:school_mobile/app/router/route_guard.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/utils/idempotency.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';

const _tenant = Tenant(id: 't', code: 'A', name: 'A', status: 'active');

AuthState _auth(UserRole role, {String raw = '', String position = ''}) => AuthState(
  status: AuthStatus.authenticated,
  session: AuthSession(
    user: AuthUser(
      id: 'u',
      username: 'u',
      role: role,
      rawRole: raw.isEmpty ? role.name : raw,
      fullName: 'X',
      position: position,
    ),
    tenant: _tenant,
  ),
);

void main() {
  group('UserRole & AuthUser phân quyền 7 vai trò (trừ admin)', () {
    test('fromApi ánh xạ đúng 7 vai trò và chặn tuyệt đối admin / superadmin', () {
      expect(UserRole.fromApi('parent'), UserRole.parent);
      expect(UserRole.fromApi('teacher'), UserRole.teacher);
      expect(UserRole.fromApi('principal'), UserRole.principal);
      expect(UserRole.fromApi('chef'), UserRole.chef);
      expect(UserRole.fromApi('accountant'), UserRole.accountant);
      expect(UserRole.fromApi('hr'), UserRole.hr);
      expect(UserRole.fromApi('guard'), UserRole.guard);

      expect(UserRole.fromApi('admin'), UserRole.unsupported);
      expect(UserRole.fromApi('superadmin'), UserRole.unsupported);
      expect(UserRole.fromApi(''), UserRole.unsupported);
      expect(UserRole.fromApi(null), UserRole.unsupported);
    });

    test('cờ năng lực theo vai trò khớp quy tắc backend', () {
      expect(UserRole.parent.canUseChat, isTrue);
      expect(UserRole.teacher.canUseChat, isTrue);
      for (final r in [UserRole.principal, UserRole.chef, UserRole.accountant, UserRole.hr, UserRole.guard]) {
        expect(r.canUseChat, isFalse, reason: '${r.name} không có Chat');
        expect(r.isInternalStaff, isTrue);
      }

      expect(UserRole.teacher.canReadAllClassrooms, isTrue);
      expect(UserRole.principal.canReadAllClassrooms, isTrue);
      expect(UserRole.hr.canReadAllClassrooms, isTrue);
      expect(UserRole.chef.canReadAllClassrooms, isFalse);
      expect(UserRole.accountant.canReadAllClassrooms, isFalse);
      expect(UserRole.guard.canReadAllClassrooms, isFalse);

      expect(UserRole.guard.canSubmitTimekeepingCorrection, isFalse);
      expect(UserRole.chef.canSubmitTimekeepingCorrection, isTrue);

      expect(UserRole.principal.canSubmitStaffLeave, isFalse);
      expect(UserRole.accountant.canSubmitStaffLeave, isTrue);
    });

    test('AuthUser phân tách chức danh vice_principal, kitchen_helper và nhân viên hỗ trợ', () {
      expect(_auth(UserRole.principal, position: 'vice_principal').session!.user.isVicePrincipal, isTrue);
      expect(_auth(UserRole.principal, position: 'principal').session!.user.isVicePrincipal, isFalse);
      expect(_auth(UserRole.chef, position: 'kitchen_helper').session!.user.isKitchenHelper, isTrue);
      expect(_auth(UserRole.chef, position: 'head_chef').session!.user.isKitchenHelper, isFalse);
      for (final pos in ['nurse', 'cleaner', 'maintenance', 'driver']) {
        expect(_auth(UserRole.guard, position: pos).session!.user.isNonSecuritySupportStaff, isTrue);
      }
      expect(_auth(UserRole.guard, position: 'security').session!.user.isNonSecuritySupportStaff, isFalse);
    });

    test('generateIdempotencyKey sinh khóa UUID v4 hợp lệ (36 ký tự, không trùng lặp)', () {
      final k1 = generateIdempotencyKey();
      final k2 = generateIdempotencyKey();
      final uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
      expect(uuidV4.hasMatch(k1), isTrue);
      expect(uuidV4.hasMatch(k2), isTrue);
      expect(k1, isNot(k2));
    });
  });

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

    test('lần mở đầu chưa xem onboarding: chưa đăng nhập → /onboarding; đã đăng nhập → trang chủ vai trò', () {
      const signedOut = AuthState(status: AuthStatus.unauthenticated);
      expect(resolveRedirect(signedOut, AppPaths.splash, needsOnboarding: true), AppPaths.onboarding);
      expect(resolveRedirect(signedOut, AppPaths.login, needsOnboarding: true), AppPaths.onboarding);
      expect(resolveRedirect(signedOut, AppPaths.onboarding, needsOnboarding: true), isNull);
      expect(resolveRedirect(_auth(UserRole.parent), AppPaths.splash, needsOnboarding: true), AppPaths.parentHome);
    });

    test('cô lập hoàn toàn prefix giữa tất cả 7 vai trò', () {
      for (final role in AppPaths.supportedRoles) {
        final state = _auth(role);
        expect(resolveRedirect(state, AppPaths.login), AppPaths.homeFor(role));
        expect(resolveRedirect(state, AppPaths.homeFor(role)), isNull);
        expect(resolveRedirect(state, AppPaths.changePassword), isNull);
        expect(resolveRedirect(state, AppPaths.personalProfile), isNull);
        for (final other in AppPaths.supportedRoles) {
          if (other == role) continue;
          expect(
            resolveRedirect(state, AppPaths.homeFor(other)),
            AppPaths.homeFor(role),
            reason: '${role.name} không được mở route của ${other.name}',
          );
        }
      }
      expect(resolveRedirect(_auth(UserRole.parent), '/parentx/evil'), AppPaths.parentHome);
    });

    test('vai trò không hỗ trợ (admin, superadmin) luôn chuyển về /unsupported', () {
      final admin = _auth(UserRole.unsupported, raw: 'admin');
      expect(resolveRedirect(admin, AppPaths.principalHome), AppPaths.unsupportedRole);
      expect(resolveRedirect(admin, AppPaths.unsupportedRole), isNull);
      final superAdmin = _auth(UserRole.unsupported, raw: 'superadmin');
      expect(resolveRedirect(superAdmin, AppPaths.login), AppPaths.unsupportedRole);
    });
  });
}
