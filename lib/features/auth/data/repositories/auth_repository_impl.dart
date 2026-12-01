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
      final userMap = json.obj('user');
      final tenantMap = json.obj('tenant');
      if (token == null || token.isEmpty || userMap == null) {
        throw const AppException(MalformedResponseFailure(message: 'Thiếu token hoặc thông tin người dùng'));
      }
      final parsedUser = AuthMapper.user(userMap);
      // NOTE: superadmin không gắn tenant (tenant == null) → vẫn cho vào
      // UnsupportedRolePage thay vì báo lỗi phân tích dữ liệu.
      if (tenantMap == null && parsedUser.role != UserRole.unsupported) {
        throw const AppException(MalformedResponseFailure(message: 'Thiếu thông tin trường học'));
      }
      final parsedTenant = tenantMap == null
          ? const Tenant(id: '', code: '', name: '', status: 'active')
          : AuthMapper.tenant(tenantMap);
      await _tokens.writeToken(token);
      final session = AuthSession(user: parsedUser, tenant: parsedTenant);
      if (session.tenant.code.isNotEmpty) {
        await _prefs.setLastSchoolCode(session.tenant.code);
      }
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
    // SECURITY: xóa token khi server báo 401 hết hạn/thu hồi HOẶC 403 khóa trường/
    // thu hồi phiên toàn trường; lỗi mạng tạm thời thì giữ token để thử lại.
    if (result.failureOrNull?.isSessionInvalidated ?? false) await _resetLocal();
    if (result.isSuccess) _events.resetExpiry();
    return result;
  }

  @override
  Future<Result<void>> changePassword({required String currentPassword, required String newPassword}) {
    return guardResult(() => _remote.changePassword(currentPassword: currentPassword, newPassword: newPassword));
  }

  @override
  Future<void> logout({bool allDevices = false}) async {
    // SECURITY: hủy ngay mọi request đọc/ghi đang chạy trước khi gọi /auth/logout
    // để response cũ không còn kịp ghi đè state sau khi người dùng bấm đăng xuất.
    _client.cancelAll();
    try {
      await _remote.logout(allDevices: allDevices);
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
