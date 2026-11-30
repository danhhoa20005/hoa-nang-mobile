import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../features/students/presentation/bloc/child_selector_bloc.dart';
import '../di/injector.dart';

/// Cung cấp BLoC ngữ cảnh theo phiên đăng nhập.
///
/// SECURITY: Key theo `userId` → đăng xuất/đăng nhập tài khoản khác sẽ hủy
/// toàn bộ BLoC cũ (đóng stream, bỏ dữ liệu trẻ/lớp của phiên trước).
class SessionScope extends StatelessWidget {
  const SessionScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final session = context.select<AuthBloc, AuthSession?>(
      (b) => b.state.status == AuthStatus.authenticated ? b.state.session : null,
    );
    if (session == null) return child;
    final key = ValueKey('${session.tenant.id}:${session.user.id}');
    return switch (session.user.role) {
      UserRole.parent => BlocProvider<ChildSelectorBloc>(
        key: key,
        create: (_) => sl<ChildSelectorBloc>()..add(const ChildSelectorStarted()),
        child: child,
      ),
      UserRole.teacher => BlocProvider<ClassSelectorBloc>(
        key: key,
        create: (_) => sl<ClassSelectorBloc>()..add(const ClassSelectorStarted()),
        child: child,
      ),
      UserRole.unsupported => child,
    };
  }
}
