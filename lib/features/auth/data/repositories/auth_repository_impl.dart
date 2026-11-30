import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/result/guard.dart';
import '../../../../core/result/result.dart';
import '../../../../core/session/session_events.dart';
import '../../../../core/storage/preferences_storage.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/auth_entities.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../mappers/auth_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required TokenStorage tokenStorage,
    required PreferencesStorage preferences,
    required ApiClient apiClient,
    required SessionEvents sessionEvents,
  }) : _remote = remote,
       _tokens = tokenStorage,
       _prefs = preferences,
       _client = apiClient,
       _events = sessionEvents;

  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;
  final PreferencesStorage _prefs;
  final ApiClient _client;
  final SessionEvents _events;

  @override
  Future<Result<AuthSession>> login(LoginCredentials credentials) {
    return guardResult(() async {
      // SECURITY: xóa phiên cũ trước khi đăng nhập tài khoản khác.
      await _resetLocal();
      final json = await _remote.login(
        username: credentials.username,
        password: credentials.password,
        schoolCode: credentials.schoolCode,
      );
      final token = json.str('token');
      final user = json.obj('user');
      final tenant = json.obj('tenant');
      if (token == null || token.isEmpty || user == null || tenant == null) {
        throw const AppException(MalformedResponseFailure(message: 'Thiếu token hoặc thông tin người dùng'));
      }
      await _tokens.writeToken(token);
      final session = AuthSession(user: AuthMapper.user(user), tenant: AuthMapper.tenant(tenant));
      await _prefs.setLastSchoolCode(session.tenant.code);
      _events.resetExpiry();
      return session;
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    final token = await _tokens.readToken();
    if (token == null || token.isEmpty) return const Result.success(null);
    final result = await guardResult(() async {
      final json = await _remote.me();
      final tenant = json.obj('tenant');
      return AuthSession(
        user: AuthMapper.user(requireDataMap(json)),
        tenant: tenant == null ? const Tenant(id: '', code: '', name: '', status: 'active') : AuthMapper.tenant(tenant),
      );
    });
    // NOTE: chỉ xóa token khi server khẳng định phiên không hợp lệ; lỗi mạng
    // thì giữ token để thử lại (không đăng xuất người dùng vì mất sóng).
    if (result.failureOrNull is UnauthorizedFailure) await _resetLocal();
    if (result.isSuccess) _events.resetExpiry();
    return result;
  }

  @override
  Future<Result<void>> changePassword({required String currentPassword, required String newPassword}) {
    return guardResult(() => _remote.changePassword(currentPassword: currentPassword, newPassword: newPassword));
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } on AppException {
      // NOTE: best-effort; mất mạng vẫn xóa phiên cục bộ (không khẳng định đã thu hồi).
    } finally {
      await _resetLocal();
    }
  }

  @override
  Future<void> clearLocalSession() => _resetLocal();

  Future<void> _resetLocal() async {
    _client.cancelAll();
    _events.clearSessionCaches();
    await _tokens.clear();
  }
}
