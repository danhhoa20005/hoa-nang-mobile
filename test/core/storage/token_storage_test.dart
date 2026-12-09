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
    when(() => raw.read(key: 'auth.session_state')).thenAnswer((_) async => null);
    when(
      () => raw.write(
        key: 'auth.session_state',
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(() => raw.delete(key: any(named: 'key'))).thenAnswer((_) async {});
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

  test('SEC-02-T01: lỗi TypeError khi đọc auth.session_state phải fail-closed StorageFailure, không lộ JWT', () async {
    when(() => raw.read(key: 'auth.session_state')).thenThrow(TypeError());
    when(() => raw.read(key: 'auth.jwt')).thenAnswer((_) async => 'jwt-should-never-leak');

    await expectLater(
      storage.readToken(),
      throwsA(
        isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'STORAGE_READ_FAILED')),
      ),
    );
    verifyNever(() => raw.read(key: 'auth.jwt'));
  });

  test('SEC-02-T02: lỗi TypeError khi ghi auth.session_state ở writeToken và clear phải fail-closed', () async {
    when(() => raw.write(key: 'auth.jwt', value: 'jwt-new')).thenAnswer((_) async {});
    when(() => raw.write(key: 'auth.session_state', value: 'active')).thenThrow(TypeError());

    await expectLater(
      storage.writeToken('jwt-new'),
      throwsA(
        isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'STORAGE_WRITE_FAILED')),
      ),
    );

    when(() => raw.write(key: 'auth.session_state', value: 'revoked')).thenThrow(TypeError());
    await expectLater(
      storage.clear(),
      throwsA(
        isA<AppException>().having((e) => e.failure, 'failure', const StorageFailure(code: 'STORAGE_CLEAR_FAILED')),
      ),
    );
  });

  test('SEC-02-T03: writeToken(tokenB) thất bại khi đang có tokenA phải xóa ngay cache RAM & thu hồi đĩa', () async {
    final disk = <String, String>{};
    var failJwtWriteAndDelete = false;
    final diskMock = _MockSecureStorage();
    when(() => diskMock.read(key: any(named: 'key'))).thenAnswer((inv) async => disk[inv.namedArguments[#key]]);
    when(
      () => diskMock.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((inv) async {
      final k = inv.namedArguments[#key] as String;
      final v = inv.namedArguments[#value] as String?;
      if (k == 'auth.jwt' && failJwtWriteAndDelete) {
        throw PlatformException(code: 'KEYSTORE_FULL', message: 'Write failed');
      }
      if (v == null) {
        disk.remove(k);
      } else {
        disk[k] = v;
      }
    });
    when(() => diskMock.delete(key: any(named: 'key'))).thenAnswer((inv) async {
      final k = inv.namedArguments[#key] as String;
      if (k == 'auth.jwt' && failJwtWriteAndDelete) {
        throw PlatformException(code: 'KEYSTORE_LOCKED', message: 'Delete failed');
      }
      disk.remove(k);
    });

    final s1 = SecureTokenStorage(diskMock);
    await s1.writeToken('jwt-user-A');
    expect(await s1.readToken(), 'jwt-user-A');

    failJwtWriteAndDelete = true;
    await expectLater(s1.writeToken('jwt-user-B'), throwsA(isA<AppException>()));

    // Tuyệt đối không được trả lại token cũ của user A từ RAM hoặc sau khi khởi động lại tiến trình.
    expect(await s1.readToken(), isNull);
    final s2AfterRestart = SecureTokenStorage(diskMock);
    expect(await s2AfterRestart.readToken(), isNull);
  });

  test('SEC-02-T04: crash giữa bước ghi auth.jwt và ghi marker active sau khi đã revoked vẫn fail-closed', () async {
    final disk = <String, String>{'auth.session_state': 'revoked'};
    final diskMock = _MockSecureStorage();
    when(() => diskMock.read(key: any(named: 'key'))).thenAnswer((inv) async => disk[inv.namedArguments[#key]]);
    when(
      () => diskMock.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((inv) async {
      final k = inv.namedArguments[#key] as String;
      final v = inv.namedArguments[#value] as String?;
      if (k == 'auth.session_state' && v == 'active') {
        // Giả lập crash/lỗi ngay trước khi cập nhật marker sang active
        throw PlatformException(code: 'CRASH_BEFORE_MARKER', message: 'Process interrupted');
      }
      if (v != null) disk[k] = v;
    });
    when(() => diskMock.delete(key: any(named: 'key'))).thenAnswer((inv) async {
      // Giả lập tiến trình chết trước cả khi rollback delete chạy xong
      throw PlatformException(code: 'PROCESS_KILLED', message: 'Killed');
    });

    final s1 = SecureTokenStorage(diskMock);
    await expectLater(s1.writeToken('jwt-half-written'), throwsA(isA<AppException>()));
    expect(disk['auth.jwt'], 'jwt-half-written');
    expect(disk['auth.session_state'], 'revoked');

    // Khởi động lại tiến trình mới: thấy marker 'revoked' phải từ chối token ghi dở.
    when(() => diskMock.delete(key: any(named: 'key'))).thenAnswer((inv) async {
      disk.remove(inv.namedArguments[#key]);
    });
    final s2 = SecureTokenStorage(diskMock);
    expect(await s2.readToken(), isNull);
    expect(disk.containsKey('auth.jwt'), isFalse);
  });
}
