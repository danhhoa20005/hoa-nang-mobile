import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/auth_interceptor.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/storage/token_storage.dart';

/// Adapter giả: trả response theo hàm cấu hình, ghi lại request đã gửi.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final work = handler(options);
    if (cancelFuture == null) return work;
    return Future.any([
      work,
      cancelFuture.then<ResponseBody>((_) => throw DioException.requestCancelled(requestOptions: options, reason: 'x')),
    ]);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, String body) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  late InMemoryTokenStorage tokens;

  Dio buildDio(_FakeAdapter adapter) {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))..httpClientAdapter = adapter;
    dio.interceptors.add(AuthInterceptor(tokenStorage: tokens, apiUri: Uri.parse('https://api.school.test/api/v1')));
    return dio;
  }

  setUp(() async {
    tokens = InMemoryTokenStorage();
    await tokens.writeToken('jwt-abc');
  });

  test('gắn Bearer token cho đúng host API', () async {
    final adapter = _FakeAdapter((_) async => _json(200, '{"data":[]}'));
    await ApiClient(buildDio(adapter)).get('/students');
    expect(adapter.requests.single.headers['Authorization'], 'Bearer jwt-abc');
  });

  test('SECURITY: không gửi token tới host khác', () async {
    final adapter = _FakeAdapter((_) async => _json(200, '{}'));
    await ApiClient(buildDio(adapter)).get('https://evil.example.com/steal');
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('login dùng skipAuth → không gắn token cũ', () async {
    final adapter = _FakeAdapter((_) async => _json(200, '{}'));
    await ApiClient(buildDio(adapter)).post('/auth/login', body: {'username': 'a'}, skipAuth: true);
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('lỗi HTTP ném AppException chứa Failure đúng loại', () async {
    final adapter = _FakeAdapter((_) async => _json(403, '{"message":"Không có quyền"}'));
    final client = ApiClient(buildDio(adapter));
    await expectLater(
      client.get('/classrooms'),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<ForbiddenFailure>())),
    );
  });

  test('401 phiên hết hạn gọi onUnauthorized; 401 sai mật khẩu khi login thì không', () async {
    var calls = 0;
    final adapter = _FakeAdapter(
      (o) async => o.path.contains('login') ? _json(401, '{"message":"Sai"}') : _json(401, '{"code":"TOKEN_INVALID"}'),
    );
    final client = ApiClient(buildDio(adapter))..onUnauthorized = (_) => calls++;
    await expectLater(client.get('/students'), throwsA(isA<AppException>()));
    await expectLater(client.post('/auth/login', skipAuth: true), throwsA(isA<AppException>()));
    expect(calls, 1);
  });

  test('Cancellation hủy request đang chạy → CancelledFailure', () async {
    final adapter = _FakeAdapter((_) => Future.delayed(const Duration(milliseconds: 200), () => _json(200, '{}')));
    final client = ApiClient(buildDio(adapter));
    final cancellation = Cancellation();
    final future = client.get('/students', cancellation: cancellation);
    cancellation.cancel();
    await expectLater(future, throwsA(isA<AppException>().having((e) => e.failure, 'f', isA<CancelledFailure>())));
  });

  test('cancelAll (đăng xuất) hủy mọi request đang chạy', () async {
    final adapter = _FakeAdapter((_) => Future.delayed(const Duration(milliseconds: 200), () => _json(200, '{}')));
    final client = ApiClient(buildDio(adapter));
    final a = client.get('/a');
    final b = client.get('/b');
    await Future<void>.delayed(const Duration(milliseconds: 10));
    client.cancelAll();
    await expectLater(a, throwsA(isA<AppException>()));
    await expectLater(b, throwsA(isA<AppException>()));
  });

  test('SECURITY (HN-008): 401 trễ từ phiên cũ sau cancelAll không kích hoạt onUnauthorized', () async {
    var unauthorizedCalls = 0;
    final adapter = _FakeAdapter((options) async {
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return _json(401, '{"code":"TOKEN_INVALID"}');
    });
    // Adapter cố tình bỏ qua cancelFuture để mô phỏng 401 trễ trả về sau khi đổi phiên.
    final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))
      ..httpClientAdapter = _Unstoppable401Adapter(adapter);
    dio.interceptors.add(AuthInterceptor(tokenStorage: tokens, apiUri: Uri.parse('https://api.school.test/api/v1')));
    final client = ApiClient(dio)..onUnauthorized = (_) => unauthorizedCalls++;

    final staleFuture = client.get('/students');
    await Future<void>.delayed(const Duration(milliseconds: 5));
    client.cancelAll();
    expect(client.sessionGeneration, 1);

    await expectLater(
      staleFuture,
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<CancelledFailure>())),
    );
    expect(unauthorizedCalls, 0);
  });

  test('SECURITY (HN-R03): phản hồi login (skipAuth) đến trễ sau cancelAll bị hủy thay vì trả token cũ', () async {
    final adapter = _FakeAdapter((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return _json(200, '{"token":"jwt-late"}');
    });
    final dio = Dio(BaseOptions(baseUrl: 'https://api.school.test/api/v1'))
      ..httpClientAdapter = _Unstoppable401Adapter(adapter);
    final client = ApiClient(dio);

    final staleLogin = client.post('/auth/login', body: {'username': 'a'}, skipAuth: true);
    await Future<void>.delayed(const Duration(milliseconds: 5));
    client.cancelAll();

    await expectLater(
      staleLogin,
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<CancelledFailure>())),
    );
  });

  test('bỏ tham số query rỗng/null', () async {
    final adapter = _FakeAdapter((_) async => _json(200, '{}'));
    await ApiClient(buildDio(adapter)).get('/students', query: {'search': '', 'page': 1, 'x': null});
    expect(adapter.requests.single.queryParameters, {'page': 1});
  });
}

class _Unstoppable401Adapter implements HttpClientAdapter {
  _Unstoppable401Adapter(this._inner);

  final _FakeAdapter _inner;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<List<int>>? requestStream, Future<void>? cancelFuture) =>
      _inner.fetch(options, requestStream, null);

  @override
  void close({bool force = false}) => _inner.close(force: force);
}
