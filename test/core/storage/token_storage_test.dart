import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/storage/token_storage.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  late _MockSecureStorage raw;
  late SecureTokenStorage storage;

  setUp(() {
    raw = _MockSecureStorage();
    storage = SecureTokenStorage(raw);
  });

  test('T-R04-01: writeToken lỗi PlatformException không làm bẩn cache và trả AppException(StorageFailure)', () async {
    when(
      () => raw.write(key: 'auth.jwt', value: 'jwt-bad'),
    ).thenThrow(PlatformException(code: 'KEYSTORE_LOCKED', message: 'Keystore unavailable'));
    when(() => raw.read(key: 'auth.jwt')).thenAnswer((_) async => null);

    await expectLater(
      storage.writeToken('jwt-bad'),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'KEYSTORE_LOCKED'))),
    );
    expect(await storage.readToken(), isNull);
  });

  test('T-R04-01: readToken đang chờ đua với clear() không bao giờ hồi sinh token đã thu hồi', () async {
    final readCompleter = Completer<String?>();
    when(() => raw.read(key: 'auth.jwt')).thenAnswer((_) => readCompleter.future);
    when(() => raw.delete(key: 'auth.jwt')).thenAnswer((_) async {});

    final pendingRead = storage.readToken();
    final pendingClear = storage.clear();

    // Giả lập Keychain trả về token cũ SAU khi clear() đã được gọi.
    readCompleter.complete('jwt-stale');

    expect(await pendingRead, isNull);
    await pendingClear;
    expect(await storage.readToken(), isNull);
  });

  test('T-R04-02: clear() lỗi trên đĩa vẫn khóa fail-closed trong bộ nhớ và báo StorageFailure', () async {
    when(() => raw.write(key: 'auth.jwt', value: 'jwt-live')).thenAnswer((_) async {});
    when(() => raw.delete(key: 'auth.jwt')).thenThrow(PlatformException(code: 'DELETE_ERR', message: 'Keychain busy'));

    await storage.writeToken('jwt-live');
    expect(await storage.readToken(), 'jwt-live');

    await expectLater(
      storage.clear(),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'DELETE_ERR'))),
    );
    // Dù xóa đĩa thất bại, readToken() vẫn phải trả null (fail-closed) trong tiến trình này.
    expect(await storage.readToken(), isNull);
    verifyNever(() => raw.read(key: 'auth.jwt'));
  });

  test('T-R04-02: readToken lỗi PlatformException được bọc thành AppException(StorageFailure)', () async {
    when(
      () => raw.read(key: 'auth.jwt'),
    ).thenThrow(PlatformException(code: 'DECRYPT_ERR', message: 'BadPaddingException'));

    await expectLater(
      storage.readToken(),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'DECRYPT_ERR'))),
    );
  });
}
