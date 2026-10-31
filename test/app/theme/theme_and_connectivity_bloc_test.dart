import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/app/connectivity/connectivity_bloc.dart';
import 'package:hoa_nang_mobile/app/connectivity/connectivity_event.dart';
import 'package:hoa_nang_mobile/app/connectivity/connectivity_state.dart';
import 'package:hoa_nang_mobile/app/theme/theme_bloc.dart';
import 'package:hoa_nang_mobile/app/theme/theme_event.dart';
import 'package:hoa_nang_mobile/app/theme/theme_state.dart';
import 'package:hoa_nang_mobile/core/storage/theme_storage.dart';

class _InMemoryThemeStorage implements ThemeStorage {
  ThemeMode mode = ThemeMode.dark;
  bool largeText = true;

  @override
  Future<bool> readLargeTextEnabled() async => largeText;

  @override
  Future<ThemeMode> readThemeMode() async => mode;

  @override
  Future<void> saveLargeTextEnabled({required bool enabled}) async {
    largeText = enabled;
  }

  @override
  Future<void> saveThemeMode(ThemeMode newMode) async {
    mode = newMode;
  }
}

void main() {
  group('ThemeBloc', () {
    blocTest<ThemeBloc, ThemeState>(
      'chuyển đổi chế độ Sáng/Tối và bật chữ lớn trợ năng 1.12x',
      build: () => ThemeBloc(storage: _InMemoryThemeStorage()),
      act: (bloc) {
        bloc
          ..add(const ThemeModeChanged(ThemeMode.dark))
          ..add(const LargeTextToggled(enabled: true));
      },
      expect: () => const <ThemeState>[
        ThemeState(themeMode: ThemeMode.dark, largeTextEnabled: false),
        ThemeState(themeMode: ThemeMode.dark, largeTextEnabled: true),
      ],
      verify: (bloc) {
        expect(bloc.state.textScaleFactor, 1.12);
      },
    );

    blocTest<ThemeBloc, ThemeState>(
      'khôi phục tùy chọn giao diện đã lưu khi phát ThemePreferencesRestoreRequested',
      build: () => ThemeBloc(storage: _InMemoryThemeStorage()),
      act: (bloc) => bloc.add(const ThemePreferencesRestoreRequested()),
      expect: () => const <ThemeState>[
        ThemeState(themeMode: ThemeMode.dark, largeTextEnabled: true),
      ],
    );
  });

  group('ConnectivityBloc', () {
    blocTest<ConnectivityBloc, ConnectivityState>(
      'chuyển sang ngoại tuyến khi đứt kết nối và đánh dấu hasRecovered khi có mạng lại',
      build: ConnectivityBloc.new,
      act: (bloc) {
        bloc
          ..add(const ConnectivityStatusReported(isOnline: false))
          ..add(const ConnectivityStatusReported(isOnline: true));
      },
      expect: () => const <ConnectivityState>[
        ConnectivityState(isOnline: false, hasRecovered: false),
        ConnectivityState(isOnline: true, hasRecovered: true),
      ],
    );
  });
}
