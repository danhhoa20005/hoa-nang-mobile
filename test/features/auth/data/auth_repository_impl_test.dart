import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/session/session_events.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:school_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:school_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements PreferencesStorage {}

void main() {
  late _MockApiClient client;
  late InMemoryTokenStorage tokens;
  late _MockPrefs prefs;
  late SessionEvents events;
  late AuthRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    tokens = InMemoryTokenStorage();
    prefs = _MockPrefs();
    events = SessionEvents();
    when(() => prefs.setLastSchoolCode(any())).thenAnswer((_) async {});
    when(() => client.cancelAll()).thenReturn(null);
    repo = AuthRepositoryImpl(
      remote: AuthRemoteDataSource(client),
      tokenStorage: tokens,
      preferences: prefs,
      apiClient: client,
      sessionEvents: events,
    );
  });

  test('login giải mã top-level token/tenant/user và lưu JWT', () async {
    when(() => client.post('/auth/login', body: any(named: 'body'), skipAuth: true)).thenAnswer(
      (_) async => {
        'success': true,
        'token': 'jwt-123',
        'tenant': {
          '_id': 't1',
          'code': 'HOANANG-A',
          'name': 'Hoa Nắng A',
          'status': 'active',
          'enabledModules': ['students', 'attendance'],
          'moduleGateConfigured': true,
        },
        'user': {
          '_id': 'u1',
          'username': 'parent',
          'role': 'parent',
          'profile': {'fullName': 'Phụ huynh Giả', 'phone': '0900000001'},
        },
      },
    );

    final result = await repo.login(
      const LoginCredentials(username: 'parent', password: 'secret', schoolCode: 'HOANANG-A'),
    );
    expect(result.isSuccess, isTrue);
    final session = result.valueOrNull!;
    expect(session.user.role, UserRole.parent);
    expect(session.tenant.isModuleEnabled('students'), isTrue);
    expect(session.tenant.isModuleEnabled('finance'), isFalse);
    expect(await tokens.readToken(), 'jwt-123');
    verify(() => prefs.setLastSchoolCode('HOANANG-A')).called(1);
  });

  test('login thiếu token trả MalformedResponseFailure', () async {
    when(
      () => client.post('/auth/login', body: any(named: 'body'), skipAuth: true),
    ).thenAnswer((_) async => {'success': true});
    final result = await repo.login(const LoginCredentials(username: 'a', password: 'b'));
    expect(result.failureOrNull, isA<MalformedResponseFailure>());
    expect(await tokens.readToken(), isNull);
  });

  test('restoreSession giữ token khi mất mạng, xóa token khi 401', () async {
    await tokens.writeToken('jwt-old');
    when(() => client.get('/auth/me')).thenThrow(const AppException(NetworkFailure()));
    final offline = await repo.restoreSession();
    expect(offline.failureOrNull, isA<NetworkFailure>());
    expect(await tokens.readToken(), 'jwt-old');

    when(() => client.get('/auth/me')).thenThrow(const AppException(UnauthorizedFailure(code: 'SESSION_REVOKED')));
    final expired = await repo.restoreSession();
    expect(expired.failureOrNull, isA<UnauthorizedFailure>());
    expect(await tokens.readToken(), isNull);
  });

  test('logout luôn xóa token, hủy request và xóa cache kể cả khi mất mạng', () async {
    var cleared = false;
    events.registerCacheClearer(() => cleared = true);
    await tokens.writeToken('jwt-active');
    when(() => client.post('/auth/logout')).thenThrow(const AppException(NetworkFailure()));

    await repo.logout();
    expect(await tokens.readToken(), isNull);
    expect(cleared, isTrue);
    verify(() => client.cancelAll()).called(1);
  });
}
