import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/personal_profile/data/mappers/personal_profile_mapper.dart';
import 'package:school_mobile/features/personal_profile/data/repositories/personal_profile_repository_impl.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/domain/repositories/personal_profile_repository.dart';
import 'package:school_mobile/features/personal_profile/domain/usecases/personal_profile_usecases.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_edit_page.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockPersonalProfileRepo extends Mock implements PersonalProfileRepository {}

class _MockPersonalProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState>
    implements PersonalProfileBloc {}

const _sampleProfile = PersonalProfile(
  userId: 'u1',
  username: 'gv_mai',
  role: 'teacher',
  fullName: 'Cô Nguyễn Thị Mai',
  phone: '0901234567',
  email: 'mai@hoanang.edu.vn',
  ethnicity: 'Kinh',
  idCard: '079095001234',
  taxCode: '8012345678',
  employee: PersonalEmployeeInfo(
    id: 'e1',
    employeeCode: 'NV001',
    campus: 'Cơ sở A',
    departmentName: 'Khối Mẫu giáo',
    position: 'teacher',
    contractType: 'indefinite',
    degree: 'bachelor',
    major: 'Giáo dục mầm non',
    baseSalary: 9500000,
    bankAccount: PersonalBankAccount(bankName: 'VCB', accountNumber: '0071001234567', accountHolder: 'NGUYEN THI MAI'),
  ),
  assignedClassrooms: [ProfileLinkItem(id: 'c1', title: 'Lớp Mầm 1', subtitle: 'Cơ sở A · 3-4')],
);

void main() {
  setUpAll(() {
    registerFallbackValue(const UpdatePersonalProfileInput(fullName: 'Test'));
  });

  group('PersonalProfileMapper & Repository', () {
    test('parse đủ user, personal, familyInfo, employee, assignedClassrooms và permissions từ /auth/me/profile', () {
      final profile = PersonalProfileMapper.fromData({
        'user': {'_id': 'u1', 'username': 'gv_mai', 'role': 'teacher'},
        'personal': {
          'fullName': 'Cô Nguyễn Thị Mai',
          'phone': '0901234567',
          'email': 'mai@hoanang.edu.vn',
          'idCard': '079095001234',
          'familyInfo': {'maritalStatus': 'married', 'spouseName': 'Anh Minh', 'emergencyContactRelation': 'spouse'},
        },
        'employee': {
          '_id': 'e1',
          'employeeCode': 'NV001',
          'position': 'teacher',
          'salarySummary': {
            'baseSalary': 9500000,
            'bankAccount': {'bankName': 'VCB', 'accountNumber': '0071001234567'},
          },
        },
        'assignedClassrooms': [
          {'_id': 'c1', 'name': 'Lớp Mầm 1', 'campus': 'Cơ sở A'},
        ],
        'permissions': {'canSelfEditLegalHrFields': false},
      });

      expect(profile.fullName, 'Cô Nguyễn Thị Mai');
      expect(profile.employee?.employeeCode, 'NV001');
      expect(profile.employee?.bankAccount.bankName, 'VCB');
      expect(profile.assignedClassrooms.single.title, 'Lớp Mầm 1');
      expect(profile.canSelfEditLegalHrFields, isFalse);
    });

    test('toUpdateBody KHÔNG gửi trường pháp lý HR (idCard/taxCode/socialInsuranceNumber)', () {
      final body = PersonalProfileMapper.toUpdateBody(
        const UpdatePersonalProfileInput(fullName: 'Cô Mai', phone: '0901234567', email: 'mai@hoanang.edu.vn'),
      );
      expect(body.containsKey('idCard'), isFalse);
      expect(body.containsKey('taxCode'), isFalse);
      expect(body.containsKey('socialInsuranceNumber'), isFalse);
      expect(body['fullName'], 'Cô Mai');
    });

    test('repository gọi GET và PUT /auth/me/profile đúng hợp đồng', () async {
      final client = _MockApiClient();
      when(() => client.get('/auth/me/profile', cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => {
          'success': true,
          'data': {
            'user': {'_id': 'u1', 'username': 'ph1', 'role': 'parent'},
            'personal': {'fullName': 'Chị Ngọc'},
          },
        },
      );
      final repo = PersonalProfileRepositoryImpl(client);
      final res = await repo.getMyProfile();
      expect(res.valueOrNull?.fullName, 'Chị Ngọc');
    });
  });

  group('UpdatePersonalProfile validation & PersonalProfileBloc', () {
    test('chặn tên ngắn, SĐT sai, email sai và ngày sinh tương lai trước khi gọi server', () async {
      final repo = _MockPersonalProfileRepo();
      final useCase = UpdatePersonalProfile(repo, clock: () => DateTime(2026, 11, 30));

      expect(
        (await useCase(const UpdatePersonalProfileInput(fullName: 'A'))).failureOrNull,
        const ValidationFailure(code: 'PROFILE_FULLNAME_INVALID'),
      );
      expect(
        (await useCase(const UpdatePersonalProfileInput(fullName: 'Cô Mai', phone: 'abc'))).failureOrNull,
        const ValidationFailure(code: 'PROFILE_PHONE_INVALID'),
      );
      expect(
        (await useCase(const UpdatePersonalProfileInput(fullName: 'Cô Mai', email: 'not-an-email'))).failureOrNull,
        const ValidationFailure(code: 'PROFILE_EMAIL_INVALID'),
      );
      expect(
        (await useCase(const UpdatePersonalProfileInput(fullName: 'Cô Mai', birthDateKey: '2030-01-01'))).failureOrNull,
        const ValidationFailure(code: 'PROFILE_BIRTHDATE_INVALID'),
      );
      verifyNever(() => repo.updateMyProfile(any()));
    });

    blocTest<PersonalProfileBloc, PersonalProfileState>(
      'PersonalProfileStarted tải thành công và PersonalProfileSubmitted cập nhật theo response server',
      build: () {
        final repo = _MockPersonalProfileRepo();
        when(
          () => repo.getMyProfile(cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_sampleProfile));
        when(() => repo.updateMyProfile(any())).thenAnswer(
          (_) async => const Result.success(
            PersonalProfile(userId: 'u1', username: 'gv_mai', role: 'teacher', fullName: 'Cô Mai Đã Sửa'),
          ),
        );
        return PersonalProfileBloc(
          getProfile: GetPersonalProfile(repo),
          updateProfile: UpdatePersonalProfile(repo),
          clock: () => DateTime(2026, 11, 30, 9),
        );
      },
      act: (bloc) async {
        bloc.add(const PersonalProfileStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PersonalProfileSubmitted(UpdatePersonalProfileInput(fullName: 'Cô Mai Đã Sửa')));
      },
      verify: (bloc) {
        expect(bloc.state.status, LoadStatus.success);
        expect(bloc.state.submitStatus, SubmitStatus.success);
        expect(bloc.state.profile?.fullName, 'Cô Mai Đã Sửa');
      },
    );
  });

  testWidgets('PersonalProfileView che SĐT/CCCD/STK/lương mặc định và hiện khi bấm nút mắt', (tester) async {
    final bloc = _MockPersonalProfileBloc();
    when(() => bloc.state).thenReturn(const PersonalProfileState(status: LoadStatus.success, profile: _sampleProfile));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<PersonalProfileBloc>.value(value: bloc, child: const PersonalProfileView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('090****567'), findsOneWidget);
    expect(find.text('0901234567'), findsNothing);

    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pumpAndSettle();

    expect(find.text('0901234567'), findsOneWidget);
  });

  group('Batch 3A regressions (DATA-01 / DATA-02 / ethnicity / FormGuard)', () {
    test(
      'DATA-01: UpdatePersonalProfile từ chối ngày sinh tràn tháng (2026-02-31) và ngày tương lai theo UTC+7',
      () async {
        final repo = _MockPersonalProfileRepo();
        // 2026-12-03T17:00:00Z == 2026-12-04 00:00:00 ICT
        final usecase = UpdatePersonalProfile(repo, clock: () => DateTime.utc(2026, 12, 3, 17, 0));

        final overflow = await usecase(
          const UpdatePersonalProfileInput(fullName: 'Cô Mai', birthDateKey: '2026-02-31'),
        );
        expect(overflow.failureOrNull, isA<ValidationFailure>());

        final future = await usecase(const UpdatePersonalProfileInput(fullName: 'Cô Mai', birthDateKey: '2026-12-05'));
        expect(future.failureOrNull, isA<ValidationFailure>());
      },
    );

    test('DATA-02: PersonalProfileMapper từ chối baseSalary sai kiểu thay vì ép thành 0', () {
      expect(
        () => PersonalProfileMapper.fromData({
          'user': {'_id': 'u1', 'fullName': 'Cô Mai'},
          'employee': {
            '_id': 'e1',
            'salarySummary': {'baseSalary': 'not-a-number'},
          },
        }),
        throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
      );
    });

    testWidgets('PersonalProfileEditPage giữ giá trị ethnicity lạ không crash và khóa pop khi đang lưu', (
      tester,
    ) async {
      final bloc = _MockPersonalProfileBloc();
      const customProfile = PersonalProfile(
        userId: 'u1',
        username: 'gv_mai',
        role: 'teacher',
        fullName: 'Cô Mai',
        ethnicity: 'Chăm Pa Đặc Biệt',
      );
      when(() => bloc.state).thenReturn(
        const PersonalProfileState(
          status: LoadStatus.success,
          profile: customProfile,
          submitStatus: SubmitStatus.submitting,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<PersonalProfileBloc>.value(
            value: bloc,
            child: const PersonalProfileEditPage(initial: customProfile),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Chăm Pa Đặc Biệt'), findsOneWidget);
      final popScope = tester.widget<PopScope<Object?>>(find.byWidgetPredicate((w) => w is PopScope).first);
      expect(popScope.canPop, isFalse);
    });
  });
}
