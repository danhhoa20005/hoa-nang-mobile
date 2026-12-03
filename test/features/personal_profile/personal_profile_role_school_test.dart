import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/features/auth/domain/entities/auth_entities.dart';
import 'package:school_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_mobile/features/personal_profile/domain/entities/personal_profile_entities.dart';
import 'package:school_mobile/features/personal_profile/presentation/bloc/personal_profile_bloc.dart';
import 'package:school_mobile/features/personal_profile/presentation/pages/personal_profile_page.dart';
import 'package:school_mobile/l10n/gen/app_localizations.dart';

class _MockProfileBloc extends MockBloc<PersonalProfileEvent, PersonalProfileState> implements PersonalProfileBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  testWidgets('C05: vai trò ngoài giáo viên không rơi về Phụ huynh và hiển thị tên trường từ AuthBloc', (tester) async {
    final profileBloc = _MockProfileBloc();
    final authBloc = _MockAuthBloc();

    when(() => authBloc.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        session: AuthSession(
          user: AuthUser(id: 'u1', username: 'bep1', role: UserRole.chef, rawRole: 'chef', fullName: 'Cô Bếp'),
          tenant: Tenant(id: 't1', code: 'HN01', name: 'Mầm non Hoa Nắng', status: 'active'),
        ),
      ),
    );
    when(() => profileBloc.state).thenReturn(
      const PersonalProfileState(
        status: LoadStatus.success,
        profile: PersonalProfile(userId: 'u1', username: 'bep1', role: 'chef', fullName: 'Cô Bếp'),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(RoleTheme.teacher, Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<PersonalProfileBloc>.value(value: profileBloc),
          ],
          child: const PersonalProfileView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Đầu bếp / Dinh dưỡng'), findsOneWidget);
    expect(find.text('Phụ huynh'), findsNothing);
    expect(find.text('Mầm non Hoa Nắng'), findsOneWidget);
  });
}
