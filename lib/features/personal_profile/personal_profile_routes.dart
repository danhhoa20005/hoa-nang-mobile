import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../app/di/injector.dart';
import '../../app/router/app_paths.dart';
import '../../core/localization/l10n.dart';
import '../../core/widgets/async_content.dart';
import 'presentation/bloc/personal_profile_bloc.dart';
import 'presentation/pages/personal_profile_edit_page.dart';
import 'presentation/pages/personal_profile_page.dart';

/// Route màn hình hồ sơ cá nhân (`/account/profile`) và chỉnh sửa (`/account/profile/edit`).
List<RouteBase> personalProfileRoutes() => [
  GoRoute(path: AppPaths.personalProfile, builder: (_, _) => const PersonalProfilePage()),
  GoRoute(
    path: AppPaths.personalProfileEdit,
    builder: (_, state) {
      final extra = state.extra;
      if (extra is PersonalProfileEditArgs) {
        return BlocProvider.value(
          value: extra.bloc,
          child: PersonalProfileEditPage(initial: extra.profile),
        );
      }
      return const _PersonalProfileEditLoaderPage();
    },
  ),
];

/// Khôi phục hồ sơ cá nhân khi mở trực tiếp `/account/profile/edit` không có `extra`.
class _PersonalProfileEditLoaderPage extends StatelessWidget {
  const _PersonalProfileEditLoaderPage();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PersonalProfileBloc>()..add(const PersonalProfileStarted()),
      child: BlocBuilder<PersonalProfileBloc, PersonalProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          if (profile != null) return PersonalProfileEditPage(initial: profile);
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.personalProfileEditTitle)),
            body: AsyncContent(
              status: state.status,
              failure: state.failure,
              onRetry: () => context.read<PersonalProfileBloc>().add(const PersonalProfileStarted()),
              builder: (_) => const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
