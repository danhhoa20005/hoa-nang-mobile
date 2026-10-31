import '../../../../core/error/app_exception.dart';
import '../../../../core/storage/token_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/login_request_model.dart';

/// Triển khai [AuthRepository] kết nối giữa [AuthRemoteDataSource] và [TokenStorage].
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this._remoteDataSource,
    required this._tokenStorage,
  });

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  @override
  Future<User> login({
    required String username,
    required String password,
  }) async {
    final response = await _remoteDataSource.login(
      LoginRequestModel(username: username, password: password),
    );
    await _tokenStorage.saveToken(response.token);
    return response.user.toEntity();
  }

  @override
  Future<User?> restoreSession() async {
    final token = await _tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final userModel = await _remoteDataSource.getMe();
      return userModel.toEntity();
    } on AppException catch (error) {
      if (error.code == AppErrorCode.unauthorized) {
        await _tokenStorage.clearToken();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<String> changeMyPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final message = await _remoteDataSource.changeMyPassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    // Máy chủ tăng authVersion nên token hiện tại hết hiệu lực -> xóa luôn.
    await _tokenStorage.clearToken();
    return message;
  }

  @override
  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}
