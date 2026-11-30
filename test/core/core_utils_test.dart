import 'package:bloc/bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/network/api_response.dart';
import 'package:school_mobile/core/result/guard.dart';

class _TestBloc extends Bloc<int, LoadStatus> {
  _TestBloc() : super(LoadStatus.refreshing) {
    on<int>((_, emit) => emit(LoadStatus.success));
  }
}

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  group('AppConfig', () {
    test('production bắt buộc HTTPS', () {
      expect(
        () => AppConfig.parse(env: 'prod', baseUrl: 'http://192.168.1.150:5001/api/v1'),
        throwsA(isA<AppConfigException>()),
      );
      expect(AppConfig.parse(env: 'prod', baseUrl: 'https://school.vn/api/v1/').apiBaseUrl, 'https://school.vn/api/v1');
    });

    test('development cho phép HTTP LAN; thiếu URL bị từ chối', () {
      expect(
        AppConfig.parse(env: 'dev', baseUrl: 'http://192.168.1.150:5001/api/v1').environment,
        AppEnvironment.development,
      );
      expect(() => AppConfig.parse(env: 'dev', baseUrl: ''), throwsA(isA<AppConfigException>()));
      expect(() => AppConfig.parse(env: 'staging', baseUrl: 'http://x.vn'), throwsA(isA<AppConfigException>()));
    });

    test('P1-12: isReleaseMode luôn ép production và từ chối HTTP kể cả env=dev', () {
      expect(
        () => AppConfig.parse(env: 'dev', baseUrl: 'http://192.168.1.150:5001/api/v1', isReleaseMode: true),
        throwsA(isA<AppConfigException>()),
      );
      final prod = AppConfig.parse(env: '', baseUrl: 'https://school.vn/api/v1', isReleaseMode: true);
      expect(prod.environment, AppEnvironment.production);
    });
  });

  group('SchoolTime', () {
    test('ngày nghiệp vụ theo giờ Việt Nam (UTC+7), không lệch trước 7h sáng', () {
      // 2026-11-29T18:30Z = 01:30 sáng 30/11 giờ VN.
      expect(SchoolTime.dateKey(DateTime.utc(2026, 11, 29, 18, 30)), '2026-11-30');
      expect(SchoolTime.todayKey(DateTime.utc(2026, 11, 29, 16, 59)), '2026-11-29');
    });

    test('parseDateKey', () {
      expect(SchoolTime.parseDateKey('2026-12-01'), DateTime(2026, 12));
      expect(SchoolTime.parseDateKey(null), isNull);
    });
  });

  group('Formatters', () {
    test('tiền VND số nguyên hỗ trợ vi và vi_VN', () {
      expect(Formatters.money(4300000), contains('4.300.000'));
      expect(Formatters.money(4300000, 'vi_VN'), contains('4.300.000'));
      expect(Formatters.money(null), '—');
    });

    test('dateKeyDisplay, period và weekdayDate xử lý múi giờ trường', () {
      expect(Formatters.dateKeyDisplay('2026-11-30'), '30/11/2026');
      expect(Formatters.period('2026-04'), '04/2026');
      // 2026-11-29T18:30Z = 01:30 ngày 30/11 giờ VN.
      expect(Formatters.weekdayDate(DateTime.utc(2026, 11, 29, 18, 30)), contains('30/11'));
    });

    test('giờ hiển thị theo giờ trường', () {
      expect(Formatters.time(DateTime.utc(2026, 11, 30, 0, 35)), '07:35');
    });

    test('chữ viết tắt avatar bỏ tiền tố Bé/Cô và phần ngoặc', () {
      expect(Formatters.initials('Bé Trần Gia Hân'), 'GH');
      expect(Formatters.initials('Chị Trần Thị Ngọc (Phụ huynh)'), 'TN');
      expect(Formatters.initials(''), '?');
    });
  });

  group('JsonReader', () {
    test('id đọc được dạng string và object populate', () {
      final JsonMap json = {
        'a': 'x1',
        'b': {'_id': 'y2', 'name': 'B'},
        'c': 5,
      };
      expect(json.id('a'), 'x1');
      expect(json.id('b'), 'y2');
      expect(json.id('c'), isNull);
    });

    test('kiểu sai không ném lỗi, trả giá trị an toàn', () {
      final JsonMap json = {'n': '12', 'f': 3.6, 'l': 'notalist', 'd': 'bad-date'};
      expect(json.integer('n'), 12);
      expect(json.integer('f'), 4);
      expect(json.objList('l'), isEmpty);
      expect(json.dateTime('d'), isNull);
      expect(json.strOr('missing', 'x'), 'x');
    });

    test('requireDataList ném MalformedResponse khi thiếu data', () {
      expect(() => requireDataList({'success': true}), throwsA(isA<AppException>()));
      expect(
        requireDataList({
          'data': [
            {'_id': '1'},
            'bad',
          ],
        }),
        hasLength(1),
      );
    });

    test('PageInfo.hasMore', () {
      expect(PageInfo.fromJson({'page': 1, 'totalPages': 3}).hasMore, isTrue);
      expect(PageInfo.fromJson(null, fallbackCount: 4).hasMore, isFalse);
    });
  });

  group('guardResult', () {
    test('AppException → Result.failure giữ nguyên Failure', () async {
      final r = await guardResult<int>(() async => throw const AppException(NotFoundFailure()));
      expect(r.failureOrNull, isA<NotFoundFailure>());
    });

    test('TypeError khi map DTO → MalformedResponseFailure (không nuốt lỗi)', () async {
      final r = await guardResult<int>(() async => (null as dynamic) as int);
      expect(r.failureOrNull, isA<MalformedResponseFailure>());
    });
  });

  group('awaitBlocIdle (P1-09)', () {
    test('không ném StateError khi BLoC đóng giữa chừng đang refreshing', () async {
      final bloc = _TestBloc();
      final wait = awaitBlocIdle(bloc, (s) => s.isBusy);
      await bloc.close();
      expect(await wait, LoadStatus.refreshing);
    });

    test('hoàn tất khi BLoC phát trạng thái không còn bận', () async {
      final bloc = _TestBloc();
      final wait = awaitBlocIdle(bloc, (s) => s.isBusy);
      bloc.add(1);
      expect(await wait, LoadStatus.success);
      await bloc.close();
    });
  });
}
