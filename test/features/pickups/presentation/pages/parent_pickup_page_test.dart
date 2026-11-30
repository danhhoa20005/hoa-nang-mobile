import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/pages/parent_pickup_page.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockChildSelectorBloc extends MockBloc<ChildSelectorEvent, ChildSelectorState> implements ChildSelectorBloc {}

class _MockParentPickupBloc extends MockBloc<ParentPickupEvent, ParentPickupState> implements ParentPickupBloc {}

const _child = StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Lớp Mầm 1');

void main() {
  late _MockChildSelectorBloc childBloc;
  late _MockParentPickupBloc pickupBloc;

  setUpAll(() {
    registerFallbackValue(const ParentPickupRefreshed());
    registerFallbackValue(const ChildSelectorRefreshed());
  });

  setUp(() {
    childBloc = _MockChildSelectorBloc();
    pickupBloc = _MockParentPickupBloc();
    when(
      () => childBloc.state,
    ).thenReturn(const ChildSelectorState(status: LoadStatus.success, children: [_child], selectedId: 's1'));
  });

  Widget buildApp() => MaterialApp(
    theme: AppTheme.build(RoleTheme.parent, Brightness.light),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('vi'),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<ChildSelectorBloc>.value(value: childBloc),
        BlocProvider<ParentPickupBloc>.value(value: pickupBloc),
      ],
      child: const ParentPickupView(),
    ),
  );

  testWidgets('hiển thị người được phép đón, lịch sắp tới/lịch sử, chỉ hủy khi scheduled và KHÔNG có QR/OTP', (
    tester,
  ) async {
    when(() => pickupBloc.state).thenReturn(
      const ParentPickupState(
        studentId: 's1',
        todayKey: '2026-11-30',
        status: LoadStatus.success,
        authorizedPickers: [
          AuthorizedPicker(id: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ', phone: '0909'),
        ],
        records: [
          PickupRecord(
            id: 'p1',
            studentId: 's1',
            pickupDate: '2026-11-30',
            expectedPickupTime: '16:45',
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ'),
            status: 'scheduled',
          ),
          PickupRecord(
            id: 'p2',
            studentId: 's1',
            pickupDate: '2026-11-29',
            picker: PickerInfo(pickerId: 'pk1', fullName: 'Chị Trần Thị Ngọc', relationship: 'Mẹ'),
            status: 'confirmed',
            confirmedByName: 'Cô Mai',
          ),
        ],
      ),
    );

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Người được phép đón'), findsOneWidget);
    expect(find.text('Chị Trần Thị Ngọc'), findsOneWidget);
    expect(find.text('Yêu cầu đổi danh sách đón'), findsOneWidget);
    expect(find.text('Hôm nay / Sắp tới'), findsOneWidget);
    expect(find.text('Hủy lịch đón'), findsOneWidget);
    expect(find.text('Đăng ký người đón'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Cô Mai'), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Lịch sử'), findsOneWidget);
    expect(find.text('Cô Mai'), findsOneWidget);

    // SECURITY: tuyệt đối không hiển thị QR/OTP
    expect(find.textContaining('QR'), findsNothing);
    expect(find.textContaining('OTP'), findsNothing);
    expect(find.byIcon(Icons.qr_code), findsNothing);
  });
}
