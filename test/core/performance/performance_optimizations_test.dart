import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/formatting/formatters.dart';
import 'package:school_mobile/core/widgets/app_card.dart';
import 'package:school_mobile/core/widgets/app_readable_text.dart';
import 'package:school_mobile/core/widgets/hn_card_grid.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/attendance_row.dart';
import 'package:school_mobile/features/attendance/presentation/bloc/teacher_attendance_bloc.dart';
import 'package:school_mobile/features/attendance/presentation/pages/teacher_attendance_page.dart';
import 'package:school_mobile/features/attendance/presentation/widgets/teacher_attendance_row_card.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockTeacherAttendanceBloc extends MockBloc<TeacherAttendanceEvent, TeacherAttendanceState>
    implements TeacherAttendanceBloc {}

class _MockClassSelectorBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

const String _tinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  tearDown(AppAvatar.clearMemoryCache);

  group('Tối ưu bộ nhớ & cấp phát (Theme cache, Avatar LRU, Formatters cache)', () {
    test('AppTheme.build tái sử dụng cùng instance ThemeData cho mỗi cặp (RoleTheme, Brightness)', () {
      for (final role in RoleTheme.values) {
        for (final brightness in Brightness.values) {
          final first = AppTheme.build(role, brightness);
          final second = AppTheme.build(role, brightness);
          expect(identical(first, second), isTrue);
        }
      }
      expect(
        identical(
          AppTheme.build(RoleTheme.parent, Brightness.light),
          AppTheme.build(RoleTheme.parent, Brightness.dark),
        ),
        isFalse,
      );
    });

    testWidgets('AppAvatar cache base64 trong LRU có giới hạn <= 64 mục và xóa sạch khi đăng xuất', (tester) async {
      AppAvatar.clearMemoryCache();
      const uri1 = 'data:image/png;base64,$_tinyPngBase64';
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppAvatar(name: 'Bé A', photoUrl: uri1),
                AppAvatar(name: 'Bé A', photoUrl: uri1),
              ],
            ),
          ),
        ),
      );
      expect(AppAvatar.memoryCacheLength, 1);

      // Tạo 70 payload base64 PNG hợp lệ khác nhau -> LRU phải chặn cứng ở tối đa 64 mục.
      final baseBytes = base64Decode(_tinyPngBase64);
      final widgets = <Widget>[
        for (var i = 0; i < 70; i++)
          AppAvatar(
            name: 'Bé $i',
            photoUrl: 'data:image/png;base64,${base64Encode(Uint8List.fromList([...baseBytes, i]))}',
            size: 24,
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: Wrap(children: widgets)),
        ),
      );
      expect(AppAvatar.memoryCacheLength, 64);

      AppAvatar.clearMemoryCache();
      expect(AppAvatar.memoryCacheLength, 0);
    });

    test('Formatters định dạng hàng loạt ngày, tiền và viết tắt chính xác với cache', () {
      final dt = DateTime.utc(2026, 5, 14, 2, 30);
      for (var i = 0; i < 500; i++) {
        expect(Formatters.date(dt, 'vi'), '14/05/2026');
        expect(Formatters.time(dt, 'vi'), '09:30');
        expect(Formatters.money(4300000, 'vi'), contains('4.300.000'));
        expect(Formatters.initials('Bé Trần Gia Hân (Na)'), 'GH');
      }
    });
  });

  group('Ảo hóa danh sách & bố cục nhanh (SliverList.builder + AppReadableText)', () {
    testWidgets('TeacherAttendanceView ảo hóa danh sách 60 học sinh thay vì dựng toàn bộ cùng lúc', (tester) async {
      final teacherBloc = _MockTeacherAttendanceBloc();
      final classBloc = _MockClassSelectorBloc();
      final rows = List<AttendanceRow>.generate(
        60,
        (i) => AttendanceRow(
          student: StudentSummary(
            id: 's-$i',
            fullName: 'Bé Học Sinh $i',
            studentCode: 'HS${i.toString().padLeft(3, '0')}',
            birthDate: DateTime(2022, 1 + (i % 12), 1 + (i % 28)),
          ),
        ),
      );
      when(() => classBloc.state).thenReturn(
        const ClassSelectorState(
          status: LoadStatus.success,
          classrooms: [Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 60)],
          selectedId: 'c1',
        ),
      );
      when(() => teacherBloc.state).thenReturn(
        TeacherAttendanceState(classroomId: 'c1', dateKey: '2026-11-30', status: LoadStatus.success, rows: rows),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<ClassSelectorBloc>.value(value: classBloc),
              BlocProvider<TeacherAttendanceBloc>.value(value: teacherBloc),
            ],
            child: const TeacherAttendanceView(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Chỉ dựng một phần nhỏ trong khung nhìn + cacheExtent, không dựng đủ 60 thẻ cùng lúc.
      final initialMountedCards = find.byType(TeacherAttendanceRowCard).evaluate().length;
      expect(initialMountedCards, greaterThan(0));
      expect(initialMountedCards, lessThan(20));

      // Cuộn xuống cuối vẫn tìm được bé cuối danh sách mượt mà.
      await tester.scrollUntilVisible(find.text('Bé Học Sinh 59'), 500, scrollable: find.byType(Scrollable).first);
      expect(find.text('Bé Học Sinh 59'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('AppReadableText trong lưới IntrinsicHeight nhiều thẻ dựng mượt không lỗi', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HnCardGrid(
                columns: 2,
                children: [
                  for (var i = 0; i < 30; i++)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: AppReadableText('Lối tắt quản lý mục $i'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('Lối tắt quản lý mục 0'), findsOneWidget);
      expect(find.text('Lối tắt quản lý mục 29'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
