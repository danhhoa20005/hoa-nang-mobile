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
      final session = AuthMapper.session(userMap: userMap, tenantMap: tenantMap);
      await _tokens.writeToken(token);
      if (session.tenant.code.isNotEmpty) {
        // NOTE (HN-R04): Mã trường gần nhất chỉ là tiện ích UX; lỗi lưu SharedPreferences
        // không bao giờ được làm hỏng phiên đăng nhập đã xác thực.
        try {
          await _prefs.setLastSchoolCode(session.tenant.code);
        } on Object {
          // Bỏ qua có chủ đích.
        }
      }
      _events.resetExpiry();
      return session;
    });
  }

  @override
  Future<Result<AuthSession?>> restoreSession() async {
    // SECURITY (HN-R04): Bọc cả đọc Keychain/Keystore trong guardResult để
    // PlatformException không làm sập luồng khởi động ứng dụng.
    final tokenResult = await guardResult(_tokens.readToken);
    final tokenFailure = tokenResult.failureOrNull;
    if (tokenFailure != null) return Result.failure(tokenFailure);
    final token = tokenResult.valueOrNull;
    if (token == null || token.isEmpty) return const Result.success(null);

    final result = await guardResult(() async {
      final json = await _remote.me();
      return AuthMapper.session(userMap: requireDataMap(json), tenantMap: json.obj('tenant'));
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
  Future<LogoutOutcome> logout({bool allDevices = false}) async {
    // SECURITY: hủy ngay mọi request đọc/ghi đang chạy trước khi gọi /auth/logout
    // để response cũ không còn kịp ghi đè state sau khi người dùng bấm đăng xuất.
    _client.cancelAll();
    var remoteStatus = RemoteRevocationStatus.failed;
    Failure? remoteFailure;
    try {
      await _remote.logout(allDevices: allDevices);
      remoteStatus = RemoteRevocationStatus.confirmed;
    } on AppException catch (e) {
      remoteFailure = e.failure;
      remoteStatus = e.failure is NetworkFailure || e.failure is TimeoutFailure
          ? RemoteRevocationStatus.unconfirmed
          : RemoteRevocationStatus.failed;
    } on Object {
      remoteFailure = const UnknownFailure();
      remoteStatus = RemoteRevocationStatus.failed;
    }
    final localCleared = await _resetLocal();
    return LogoutOutcome(
      localSessionCleared: localCleared,
      remoteRevocation: remoteStatus,
      allDevices: allDevices,
      failure: localCleared ? remoteFailure : (remoteFailure ?? const StorageFailure(code: 'STORAGE_CLEAR_FAILED')),
    );
  }

  @override
  Future<bool> clearLocalSession() => _resetLocal();

  Future<bool> _resetLocal() async {
    _client.cancelAll();
    _events.clearSessionCaches();
    try {
      await _tokens.clear();
      return true;
    } on Object {
      // SECURITY (HN-R04): SecureTokenStorage đã hủy cache RAM đồng bộ và khóa
      // fail-closed; báo false để tầng UI cảnh báo nếu xóa trên đĩa thất bại.
      return false;
    }
  }
}
