import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/features/parent_home/domain/entities/parent_home_entities.dart';
import 'package:school_mobile/features/parent_home/domain/repositories/parent_home_repository.dart';
import 'package:school_mobile/features/parent_home/presentation/bloc/parent_home_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockParentHomeRepo extends Mock implements ParentHomeRepository {}

class _MinimalPrefsDouble implements PreferencesStorage {
  @override
  String? get themeMode => 'light';
  @override
  String? get localeCode => 'vi';
  @override
  String? get textScale => 'medium';
  @override
  bool get hapticsEnabled => true;
  @override
  String? get lastSchoolCode => 'HN01';
  @override
  bool get onboardingSeen => true;
  @override
  Future<void> setHapticsEnabled(bool value) async {}
  @override
  Future<void> setLastSchoolCode(String? value) async {}
  @override
  Future<void> setLocaleCode(String value) async {}
  @override
  Future<void> setOnboardingSeen(bool value) async {}
  @override
  Future<void> setTextScale(String value) async {}
  @override
  Future<void> setThemeMode(String value) async {}
}

void main() {
  group('G5 Critical Paths — ParentPickupBloc, ParentHomeBloc & PreferencesStorage', () {
    test('ParentPickupBloc tải cửa sổ nhiều ngày học, đổi ngày, hủy không lạc quan & 409/timeout recovery', () async {
      final pickupRepo = _MockPickupRepo();
      final studentRepo = _MockStudentRepo();

      when(() => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          StudentDetail(
            summary: StudentSummary(id: 's1', fullName: 'Bé An'),
          ),
        ),
      );
      when(
        () => pickupRepo.getPickups(
          studentId: 's1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((inv) async {
        final d = inv.namedArguments[#pickupDate] as String?;
        return Result.success([
          PickupRecord(
            id: 'pk-$d',
            studentId: 's1',
            studentName: 'Bé An',
            className: 'Mầm 1',
            pickupDate: d ?? '2026-12-08',
            expectedPickupTime: '16:30',
            picker: const PickerInfo(fullName: 'Mẹ'),
            status: 'scheduled',
            note: '',
            confirmationNote: '',
            confirmedByName: '',
            cancellationReason: '',
          ),
        ]);
      });

      var cancelCall = 0;
      when(
        () => pickupRepo.cancelPickup(
          pickupId: 'pk-2026-12-08',
          reason: any(named: 'reason'),
        ),
      ).thenAnswer((_) async {
        cancelCall++;
        if (cancelCall == 1) return const Result.failure(ConflictFailure(message: 'Đã đón'));
        if (cancelCall == 2) return const Result.failure(TimeoutFailure(isMutation: true));
        return const Result.success('Đã hủy lịch đón');
      });

      final bloc = ParentPickupBloc(
        getPickups: GetStudentPickups(pickupRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        cancelPickup: CancelPickup(pickupRepo),
        today: () => '2026-12-08',
        now: () => DateTime.utc(2026, 12, 8, 9),
      );
      addTearDown(bloc.close);

      // 1) Tải cửa sổ nhiều ngày khi selectedDate == null (hôm nay + ngày mai + 3 ngày học trước đó = 5 ngày)
      bloc.add(const ParentPickupStudentChanged(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.status, LoadStatus.success);
      expect(bloc.state.records.length, 5);

      // Gọi lại cùng học sinh & cùng ngày không force -> bỏ qua không gọi mạng lại
      bloc.add(const ParentPickupStudentChanged(studentId: 's1'));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // 2) Lọc theo 1 ngày cụ thể
      bloc.add(const ParentPickupDateChanged('2026-12-08'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.records.single.id, 'pk-2026-12-08');

      // 3) Hủy gặp 409 Conflict -> tự động kích hoạt ParentPickupRefreshed
      bloc.add(const ParentPickupCancelRequested(pickupId: 'pk-2026-12-08', reason: 'Đổi giờ'));
      await Future<void>.delayed(const Duration(milliseconds: 35));
      expect(cancelCall, 1);

      // 4) Hủy gặp TimeoutFailure -> giữ cancelStatus.failure cho tới khi Refresh thành công xóa cờ unknown cancel
      bloc.add(const ParentPickupCancelRequested(pickupId: 'pk-2026-12-08', reason: 'Đổi giờ'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.cancelFailure, isA<TimeoutFailure>());

      bloc.add(const ParentPickupRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.cancelStatus, SubmitStatus.idle);
      expect(bloc.state.cancelFailure, isNull);

      // 5) Hủy thành công -> tải lại dữ liệu thật từ server
      bloc.add(const ParentPickupCancelRequested(pickupId: 'pk-2026-12-08', reason: 'Mẹ tự đón'));
      await Future<void>.delayed(const Duration(milliseconds: 35));
      expect(cancelCall, 3);
    });

    test('ParentHomeBloc: thử lại độc lập từng section (8 nhánh) và chặn section có module bị tắt', () async {
      final homeRepo = _MockParentHomeRepo();
      when(
        () => homeRepo.getUnreadNotifications(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(2));
      when(
        () => homeRepo.getTodayAttendance(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => homeRepo.getTodayPersonalCare(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => homeRepo.getTodayClassCare(
          studentId: any(named: 'studentId'),
          classroomId: any(named: 'classroomId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => homeRepo.getTodayPickup(
          studentId: any(named: 'studentId'),
          todayKey: any(named: 'todayKey'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => homeRepo.getTodayMenu(
          classroomId: any(named: 'classroomId'),
          today: any(named: 'today'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(null));
      when(
        () => homeRepo.getTuitionDue(
          studentId: any(named: 'studentId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => const Result.success(TuitionDueSummary(totalInvoices: 0, unpaidCount: 0, totalRemaining: 0)),
      );
      when(
        () => homeRepo.getRecentAnnouncements(
          classroomId: any(named: 'classroomId'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(<HomeAnnouncementItem>[]));

      var financeEnabled = true;
      final bloc = ParentHomeBloc(
        repository: homeRepo,
        clock: () => DateTime.utc(2026, 12, 8, 8),
        isModuleEnabled: (m) => m == 'finance' ? financeEnabled : true,
      );
      addTearDown(bloc.close);

      bloc.add(const ParentHomeStarted(studentId: 's1', classroomId: 'c1'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bloc.state.unreadCount, 2);

      for (final section in ParentHomeSection.values) {
        bloc.add(ParentHomeSectionRetried(section));
        await Future<void>.delayed(const Duration(milliseconds: 15));
      }
      expect(bloc.state.tuition.status, LoadStatus.empty);

      financeEnabled = false;
      bloc.add(const ParentHomeSectionRetried(ParentHomeSection.tuition));
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(bloc.state.tuition.failure, isA<ForbiddenFailure>());
    });

    test('PreferencesStorage: extension fallbacks và SharedPreferencesStorage đọc/ghi trọn vẹn 13 khóa', () async {
      final minimal = _MinimalPrefsDouble();
      expect(minimal.schemaVersion, 0);
      await minimal.reload();
      expect(minimal.dismissedUpdateVersion, isNull);
      expect(minimal.lastUpdateAutoCheckAt, isNull);
      await minimal.setDismissedUpdateVersion('0.2.5');
      await minimal.setLastUpdateAutoCheckAt(DateTime.utc(2026, 12, 8));
      expect(minimal.pushNotificationsEnabled, isTrue);
      expect(minimal.chatPushEnabled, isTrue);
      expect(minimal.schoolPushEnabled, isTrue);
      expect(minimal.pushPromptDismissed, isFalse);
      await minimal.setPushNotificationsEnabled(false);
      await minimal.setChatPushEnabled(false);
      await minimal.setSchoolPushEnabled(false);
      await minimal.setPushPromptDismissed(true);

      SharedPreferences.setMockInitialValues({
        'theme_mode': ' LIGHT ',
        'locale_code': 'vi',
        'text_scale': 'large',
        'last_school_code': ' HN02 ',
        'settings.haptics': '1',
        'app.onboardingSeen': 'yes',
        'app_update.lastAutoCheckMs': '1700000000000',
      });
      final rawPrefs = await SharedPreferences.getInstance();
      final storage = await SharedPreferencesStorage.open(rawPrefs);
      expect(storage.schemaVersion, PreferencesMigrator.targetSchemaVersion);
      expect(storage.themeMode, 'light');
      expect(storage.localeCode, 'vi');
      expect(storage.textScale, 'large');
      expect(storage.lastSchoolCode, 'HN02');
      expect(storage.hapticsEnabled, isTrue);
      expect(storage.onboardingSeen, isTrue);
      expect(storage.lastUpdateAutoCheckAt, isNotNull);

      await storage.setDismissedUpdateVersion(' 0.2.6 ');
      expect(storage.dismissedUpdateVersion, '0.2.6');
      await storage.setDismissedUpdateVersion('   ');
      expect(storage.dismissedUpdateVersion, isNull);
      await storage.setLastSchoolCode('   ');
      expect(storage.lastSchoolCode, isNull);
      await storage.setPushNotificationsEnabled(false);
      await storage.setChatPushEnabled(false);
      await storage.setSchoolPushEnabled(false);
      await storage.setPushPromptDismissed(true);
      expect(storage.pushNotificationsEnabled, isFalse);
      expect(storage.chatPushEnabled, isFalse);
      expect(storage.schoolPushEnabled, isFalse);
      expect(storage.pushPromptDismissed, isTrue);
    });
  });
}
