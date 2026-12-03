import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcement_form_page.dart';
import 'package:school_mobile/features/announcements/presentation/pages/announcements_page.dart';
import 'package:school_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/class_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockAnnouncementsBloc extends MockBloc<AnnouncementsEvent, AnnouncementsState> implements AnnouncementsBloc {}

class _MockFormBloc extends MockBloc<AnnouncementFormEvent, AnnouncementFormState> implements AnnouncementFormBloc {}

class _MockClassBloc extends MockBloc<ClassSelectorEvent, ClassSelectorState> implements ClassSelectorBloc {}

void main() {
  late _MockAnnouncementsBloc listBloc;
  late _MockFormBloc formBloc;
  late _MockClassBloc classBloc;

  setUp(() {
    listBloc = _MockAnnouncementsBloc();
    formBloc = _MockFormBloc();
    classBloc = _MockClassBloc();
    when(() => classBloc.state).thenReturn(
      const ClassSelectorState(
        status: LoadStatus.success,
        classrooms: [
          Classroom(id: 'c1', name: 'Lớp Mầm 1', studentCount: 20),
          Classroom(id: 'c2', name: 'Lớp Chồi 1', studentCount: 22),
        ],
        selectedId: 'c1',
      ),
    );
    when(() => formBloc.state).thenReturn(const AnnouncementFormState());
  });

  Widget wrap(Widget child) => MaterialApp(
    theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AnnouncementsBloc>.value(value: listBloc),
        BlocProvider<AnnouncementFormBloc>.value(value: formBloc),
        BlocProvider<ClassSelectorBloc>.value(value: classBloc),
      ],
      child: child,
    ),
  );

  testWidgets('T13: AnnouncementFormView hiển thị xem trước lớp nhận, tiêu đề và toàn bộ nội dung trước khi gửi', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const AnnouncementFormView()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Thông báo lễ hội mùa thu');
    await tester.enterText(find.byType(TextField).at(1), 'Phụ huynh cho bé mặc áo đồng phục màu vàng.');
    await tester.tap(find.text('Gửi tới phụ huynh lớp'));
    await tester.pumpAndSettle();

    expect(find.text('Xác nhận gửi thông báo?'), findsOneWidget);
    expect(find.text('Thông báo lễ hội mùa thu'), findsWidgets);
    expect(find.text('Phụ huynh cho bé mặc áo đồng phục màu vàng.'), findsWidgets);
    expect(find.text('Chỉnh sửa'), findsOneWidget);
  });

  testWidgets('PR14: AnnouncementsView cho Hiệu trưởng có chip Tất cả lớp gọi classroomId: null', (tester) async {
    when(() => listBloc.state).thenReturn(
      const AnnouncementsState(
        status: LoadStatus.success,
        classroomId: 'c1',
        items: [
          Announcement(
            id: 'a1',
            classroomId: 'c1',
            className: 'Lớp Mầm 1',
            title: 'Lịch nghỉ lễ',
            content: 'Thông báo nghỉ lễ toàn trường',
          ),
        ],
      ),
    );

    await tester.pumpWidget(wrap(const AnnouncementsView(isTeacher: true, allowAllClasses: true)));
    await tester.pumpAndSettle();

    expect(find.text('Tất cả lớp'), findsOneWidget);
    await tester.tap(find.text('Tất cả lớp'));
    verify(() => listBloc.add(const AnnouncementsClassroomChanged(null))).called(1);
  });
}
