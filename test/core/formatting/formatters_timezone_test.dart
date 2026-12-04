import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/core/formatting/formatters.dart';

/// Kiểm thử độc lập múi giờ máy chủ cho [SchoolTime] và [Formatters] (HN-003).
/// Mọi mốc thời gian UTC phải luôn quy đổi về giờ trường học Asia/Ho_Chi_Minh (UTC+7)
/// với kết quả đồng nhất dưới `TZ=UTC`, `TZ=Asia/Ho_Chi_Minh` và `TZ=America/Los_Angeles`.
void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  group('SchoolTime.toSchool & SchoolTime.dateKey (UTC -> ICT UTC+7)', () {
    test('quy đổi chính xác các mốc UTC trong ngày và vượt ranh giới nửa đêm ICT', () {
      final morning = SchoolTime.toSchool(DateTime.utc(2026, 12, 3, 0, 15));
      expect(morning.isUtc, isFalse);
      expect(morning, DateTime(2026, 12, 3, 7, 15));

      final justBeforeMidnight = SchoolTime.toSchool(DateTime.utc(2026, 12, 3, 16, 59));
      expect(justBeforeMidnight, DateTime(2026, 12, 3, 23, 59));

      final exactMidnightNextDay = SchoolTime.toSchool(DateTime.utc(2026, 12, 3, 17));
      expect(exactMidnightNextDay, DateTime(2026, 12, 4));

      final earlyNextDay = SchoolTime.toSchool(DateTime.utc(2026, 12, 3, 23, 30));
      expect(earlyNextDay, DateTime(2026, 12, 4, 6, 30));

      final newYearBoundary = SchoolTime.toSchool(DateTime.utc(2026, 12, 31, 17));
      expect(newYearBoundary, DateTime(2027));
    });

    test('SchoolTime.dateKey và todayKey không bị lệch ngày trước 07:00 ICT hay sau 17:00Z', () {
      expect(SchoolTime.dateKey(DateTime.utc(2026, 12, 3, 0, 15)), '2026-12-03');
      expect(SchoolTime.dateKey(DateTime.utc(2026, 12, 3, 16, 59)), '2026-12-03');
      expect(SchoolTime.dateKey(DateTime.utc(2026, 12, 3, 17)), '2026-12-04');
      expect(SchoolTime.dateKey(DateTime.utc(2026, 12, 3, 23, 30)), '2026-12-04');
      expect(SchoolTime.dateKey(DateTime.utc(2026, 12, 31, 17)), '2027-01-01');
      // Ngày lịch naive (không phải UTC) giữ nguyên ngày bất kể TZ máy chủ.
      expect(SchoolTime.dateKey(DateTime(2026, 12, 3)), '2026-12-03');

      expect(SchoolTime.todayKey(DateTime.utc(2026, 12, 3, 16, 59)), '2026-12-03');
      expect(SchoolTime.todayKey(DateTime.utc(2026, 12, 3, 17)), '2026-12-04');
    });
  });

  group('Formatters.time (24h HH:mm ổn định cho cả vi & en)', () {
    test('định dạng đúng giờ ICT qua các mốc biên và không đổi sang 12h AM/PM', () {
      expect(Formatters.time(null), '—');
      expect(Formatters.time(null, 'en'), '—');

      final samples = <DateTime, String>{
        DateTime.utc(2026, 12, 3, 0, 15): '07:15',
        DateTime.utc(2026, 12, 3, 5, 5): '12:05',
        DateTime.utc(2026, 12, 3, 6, 30): '13:30',
        DateTime.utc(2026, 12, 3, 10, 5): '17:05',
        DateTime.utc(2026, 12, 3, 16, 59): '23:59',
        DateTime.utc(2026, 12, 3, 17): '00:00',
        DateTime.utc(2026, 12, 3, 23, 30): '06:30',
      };

      for (final entry in samples.entries) {
        expect(Formatters.time(entry.key), entry.value, reason: 'vi locale for ${entry.key}');
        expect(Formatters.time(entry.key, 'en'), entry.value, reason: 'en locale for ${entry.key}');
      }
    });
  });

  group('Formatters.date & Formatters.dateTime', () {
    test('chuyển ngày chính xác tại 16:59Z (cùng ngày) vs 17:00Z / 23:30Z (ngày hôm sau)', () {
      expect(Formatters.date(null), '—');
      expect(Formatters.dateTime(null), '—');

      final t0015 = DateTime.utc(2026, 12, 3, 0, 15);
      final t1659 = DateTime.utc(2026, 12, 3, 16, 59);
      final t1700 = DateTime.utc(2026, 12, 3, 17);
      final t2330 = DateTime.utc(2026, 12, 3, 23, 30);
      final tNewYear = DateTime.utc(2026, 12, 31, 17);

      for (final locale in const ['vi', 'en']) {
        expect(Formatters.date(t0015, locale), '03/12/2026');
        expect(Formatters.date(t1659, locale), '03/12/2026');
        expect(Formatters.date(t1700, locale), '04/12/2026');
        expect(Formatters.date(t2330, locale), '04/12/2026');
        expect(Formatters.date(tNewYear, locale), '01/01/2027');

        expect(Formatters.dateTime(t0015, locale), '07:15 03/12/2026');
        expect(Formatters.dateTime(t1659, locale), '23:59 03/12/2026');
        expect(Formatters.dateTime(t1700, locale), '00:00 04/12/2026');
        expect(Formatters.dateTime(t2330, locale), '06:30 04/12/2026');
        expect(Formatters.dateTime(tNewYear, locale), '00:00 01/01/2027');
      }
    });
  });

  group('Formatters.weekdayDate', () {
    test('hiển thị đúng thứ và ngày theo giờ trường ở cả locale vi và en', () {
      // 2026-12-03 là Thứ Năm (Thursday), 2026-12-04 là Thứ Sáu (Friday).
      final t0015 = DateTime.utc(2026, 12, 3, 0, 15);
      final t1659 = DateTime.utc(2026, 12, 3, 16, 59);
      final t1700 = DateTime.utc(2026, 12, 3, 17);
      final t2330 = DateTime.utc(2026, 12, 3, 23, 30);

      expect(Formatters.weekdayDate(t0015), 'Thứ Năm, 03/12');
      expect(Formatters.weekdayDate(t1659), 'Thứ Năm, 03/12');
      expect(Formatters.weekdayDate(t1700), 'Thứ Sáu, 04/12');
      expect(Formatters.weekdayDate(t2330), 'Thứ Sáu, 04/12');

      expect(Formatters.weekdayDate(t0015, 'en'), 'Thursday, 03/12');
      expect(Formatters.weekdayDate(t1659, 'en'), 'Thursday, 03/12');
      expect(Formatters.weekdayDate(t1700, 'en'), 'Friday, 04/12');
      expect(Formatters.weekdayDate(t2330, 'en'), 'Friday, 04/12');
    });
  });
}
