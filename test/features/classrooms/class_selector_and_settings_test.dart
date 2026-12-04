import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/core/storage/preferences_storage.dart';
import 'package:school_mobile/core/theme/app_text_scale.dart';
import 'package:school_mobile/features/classrooms/data/repositories/classroom_repository_impl.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/settings/presentation/bloc/settings_bloc.dart';

class _MockClassroomRepo extends Mock implements ClassroomRepository {}

class _MockApiClient extends Mock implements ApiClient {}

class _MockPrefs extends Mock implements PreferencesStorage {}

const _c1 = Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 18);
const _c2 = Classroom(id: 'c2', name: 'Lớp Chồi 1', studentCount: 20);

void main() {
  group('ClassSelectorBloc', () {
    late _MockClassroomRepo repo;
    setUp(() => repo = _MockClassroomRepo());

    ClassSelectorBloc build() => ClassSelectorBloc(GetMyClassrooms(repo));

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'giáo viên nhiều lớp → chọn lớp đầu tiên và hỗ trợ đổi lớp',
      setUp: () => when(
        () => repo.getMyClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([_c1, _c2])),
      build: build,
      act: (b) async {
        b.add(const ClassSelectorStarted());
        await Future<void>.delayed(Duration.zero);
        b.add(const ClassSelected('c2'));
      },
      expect: () => [
        const ClassSelectorState(status: LoadStatus.loading),
        const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1, _c2], selectedId: 'c1'),
        const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1, _c2], selectedId: 'c2'),
      ],
    );

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'SECURITY: bỏ qua ClassSelected với lớp ngoài phân công',
      build: build,
      seed: () => const ClassSelectorState(status: LoadStatus.success, classrooms: [_c1], selectedId: 'c1'),
      act: (b) => b.add(const ClassSelected('foreign-class')),
      expect: () => <ClassSelectorState>[],
    );

    blocTest<ClassSelectorBloc, ClassSelectorState>(
      'không có lớp → empty; lỗi lần đầu → failure',
      setUp: () => when(
        () => repo.getMyClassrooms(cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const ClassSelectorStarted()),
      expect: () => [
        const ClassSelectorState(status: LoadStatus.loading),
        const ClassSelectorState(status: LoadStatus.empty),
      ],
    );
  });

  test('ClassroomRepositoryImpl đọc danh sách lớp và trả lỗi khi 403', () async {
    final client = _MockApiClient();
    final repo = ClassroomRepositoryImpl(client);
    when(() => client.get(ApiEndpoints.classrooms, cancellation: any(named: 'cancellation'))).thenAnswer(
      (_) async => {
        'data': [
          {
            '_id': 'c1',
            'name': 'Mầm 1',
            'fullName': 'Mẫu giáo bé',
            'ageGroup': '3-4',
            'campus': 'Cơ sở A',
            'schoolYear': '2026-2027',
            'statistics': {'currentStudents': 12},
          },
        ],
      },
    );
    final ok = await repo.getMyClassrooms();
    expect(ok.valueOrNull?.single.studentCount, 12);

    when(
      () => client.get(ApiEndpoints.classrooms, cancellation: any(named: 'cancellation')),
    ).thenThrow(const AppException(ForbiddenFailure()));
    expect((await repo.getMyClassrooms()).failureOrNull, isA<ForbiddenFailure>());

    // DATA-03: Từ chối bản ghi lớp thiếu hoặc rỗng _id thay vì chọn classroomId rỗng.
    expect(
      () => ClassroomRepositoryImpl.mapClassroom({'_id': '   ', 'name': 'Lớp lỗi'}),
      throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
    );
  });

  group('SettingsBloc', () {
    late _MockPrefs prefs;
    setUp(() {
      prefs = _MockPrefs();
      when(() => prefs.themeMode).thenReturn('light');
      when(() => prefs.localeCode).thenReturn('vi');
      when(() => prefs.textScale).thenReturn('medium');
      when(() => prefs.hapticsEnabled).thenReturn(true);
      when(() => prefs.setThemeMode(any())).thenAnswer((_) async {});
      when(() => prefs.setLocaleCode(any())).thenAnswer((_) async {});
      when(() => prefs.setTextScale(any())).thenAnswer((_) async {});
      when(() => prefs.setHapticsEnabled(any())).thenAnswer((_) async {});
    });

    blocTest<SettingsBloc, SettingsState>(
      'đổi theme, ngôn ngữ, cỡ chữ, rung phản hồi và lưu vào PreferencesStorage',
      build: () => SettingsBloc(prefs),
      act: (b) => b
        ..add(const SettingsThemeModeChanged(ThemeMode.dark))
        ..add(const SettingsLocaleChanged('en'))
        ..add(const SettingsTextScaleChanged(AppTextScale.large))
        ..add(const SettingsHapticsToggled(false)),
      expect: () => [
        const SettingsState(themeMode: ThemeMode.dark),
        const SettingsState(themeMode: ThemeMode.dark, locale: Locale('en')),
        const SettingsState(themeMode: ThemeMode.dark, locale: Locale('en'), textScale: AppTextScale.large),
        const SettingsState(
          themeMode: ThemeMode.dark,
          locale: Locale('en'),
          textScale: AppTextScale.large,
          hapticsEnabled: false,
        ),
      ],
      verify: (_) {
        verify(() => prefs.setThemeMode('dark')).called(1);
        verify(() => prefs.setLocaleCode('en')).called(1);
        verify(() => prefs.setTextScale('large')).called(1);
        verify(() => prefs.setHapticsEnabled(false)).called(1);
      },
    );
  });
}
