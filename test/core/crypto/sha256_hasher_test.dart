import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/crypto/sha256_hasher.dart';

List<int> _patternBytes(int length) => List<int>.generate(length, (i) => (i * 31 + 7) & 0xff, growable: false);

Stream<List<int>> _chunkedStream(List<int> bytes, int chunkSize) async* {
  if (bytes.isEmpty) {
    yield const <int>[];
    return;
  }
  for (var offset = 0; offset < bytes.length; offset += chunkSize) {
    final end = (offset + chunkSize) < bytes.length ? (offset + chunkSize) : bytes.length;
    yield bytes.sublist(offset, end);
  }
}

void main() {
  group('Sha256Hasher FIPS 180-4 & Block-Boundary Vectors (REL-01)', () {
    const vectors = <int, String>{
      0: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      55: '8aa994584139d128848eeebc4e815639ba5ab6e6e39574195a63ac4f14f7c43b',
      56: 'ad574708f75c044c9b85de64cb568ee7711ff4f36448c6242f053ba8f6cc2b63',
      57: '5b46e502092be01b1100193e089fdda95638c12e19a1d24f308eb2c3d3ae849d',
      63: '280ed3e8ff1df845b2e7dfe6ac6cee817bef20e783cc65abc41b818b4d2fe076',
      64: 'c6ab9724ade5b6a7a1edfffb12f3aa9181351355af8fd08c919952ad211339dd',
      65: '788367c73c7ddf4c53f65e68cc0d943e6227ab55b0e78ba63ace822b1c6301c0',
      119: '3d610547d68216dedf7435a4fb6260353911f6b3fd3f18805ddb8be285d726fe',
      120: '1f80156a804cb7862ad113e8200e9d74499723e7c7854d5f48776d3148e09656',
      128: 'cc548ca2dec1f6fe4f58b2e27aa9c7521607df1130d140b55a4dad0665302356',
    };

    test('REL-01-T01: khớp chuẩn FIPS 180-4 cho rỗng, "abc", biên padding 55/56/57/63/64/65/119/120/128 byte', () {
      expect(
        Sha256Hasher.hexOfBytes(utf8.encode('abc')),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );

      vectors.forEach((len, expectedHex) {
        final data = _patternBytes(len);
        expect(Sha256Hasher.hexOfBytes(data), expectedHex, reason: 'Sai digest SHA-256 ở độ dài biên $len byte');
      });
    });

    test('REL-01-T02: hexOfStream cho kết quả đồng nhất trên mọi kích thước chunk lẻ/biên và tải lớn 1MB', () async {
      for (final chunkSize in const [1, 7, 55, 56, 63, 64, 65, 127]) {
        for (final entry in vectors.entries) {
          final data = _patternBytes(entry.key);
          final actual = await Sha256Hasher.hexOfStream(_chunkedStream(data, chunkSize));
          expect(actual, entry.value, reason: 'Sai stream digest với len=${entry.key}, chunkSize=$chunkSize');
        }
      }

      // FIPS 180-4 vector: 1.000.000 ký tự 'a' chia chunk 4096 byte
      final oneMillionA = Stream<List<int>>.fromIterable(
        List<List<int>>.generate(250, (_) => List<int>.filled(4000, 0x61)),
      );
      expect(
        await Sha256Hasher.hexOfStream(oneMillionA),
        'cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0',
      );
    });

    test('REL-01-T03: chặn gọi add/close sau khi đã đóng và cho phép tái sử dụng an toàn sau reset()', () {
      final hasher = Sha256Hasher()..add(utf8.encode('abc'));
      final first = hasher.closeHex();
      expect(first, 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');

      expect(() => hasher.add(const [1]), throwsStateError);
      expect(hasher.closeBytes, throwsStateError);

      hasher.reset();
      expect(hasher.closeHex(), 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855');
    });
  });
}
