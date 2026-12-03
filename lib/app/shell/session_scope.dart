import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/classrooms/presentation/bloc/class_selector_bloc.dart';
import '../../features/students/presentation/bloc/child_selector_bloc.dart';
import '../di/injector.dart';

/// Cung cấp BLoC ngữ cảnh (`ChildSelectorBloc`, `ClassSelectorBloc`) ổn định phía trên `Navigator`.
///
/// SECURITY & LIFECYCLE:
/// - Giữ cấu trúc cây widget phía trên `Navigator` không đổi để không gây
///   `ProviderNotFoundException` trong frame chuyển cảnh khi đăng xuất.
/// - Mỗi khi đổi phiên (đăng xuất, hết phiên, đăng nhập tài khoản/tenant khác),
///   tạo mới hoàn toàn BLoC rỗng và đóng BLoC cũ sau frame hiện tại → không bao
///   giờ rò dữ liệu trẻ/lớp giữa hai tài khoản.
class SessionScope extends StatefulWidget {
  const SessionScope({super.key, required this.child});

  final Widget child;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  late ChildSelectorBloc _childBloc;
  late ClassSelectorBloc _classBloc;
  String? _sessionKey;

  @override
  void initState() {
    super.initState();
    _childBloc = sl<ChildSelectorBloc>();
    _classBloc = sl<ClassSelectorBloc>();
    final session = _currentSession(context.read<AuthBloc>().state);
    _sessionKey = _keyFor(session);
    _startFor(session);
  }

  AuthSession? _currentSession(AuthState state) => state.status == AuthStatus.authenticated ? state.session : null;

  String? _keyFor(AuthSession? s) => s == null ? null : '${s.tenant.id}:${s.user.id}:${s.user.role.name}';

  void _startFor(AuthSession? session) {
    if (session == null) return;
    if (session.user.role == UserRole.parent) {
      _childBloc.add(const ChildSelectorStarted());
    } else if (session.user.role.canReadAllClassrooms) {
      // SECURITY: chỉ teacher, principal, hr được gọi GET /classrooms (chef/accountant/guard dùng API riêng).
      _classBloc.add(const ClassSelectorStarted());
    }
  }

  void _syncSession(AuthState state) {
    final session = _currentSession(state);
    final nextKey = _keyFor(session);
    if (nextKey == _sessionKey) return;
    final oldChild = _childBloc;
    final oldClass = _classBloc;
    setState(() {
      _sessionKey = nextKey;
      _childBloc = sl<ChildSelectorBloc>();
      _classBloc = sl<ClassSelectorBloc>();
      _startFor(session);
    });
    // NOTE: Đóng BLoC cũ sau khi cây widget đã ngắt lắng nghe ở frame này.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(oldChild.close());
      unawaited(oldClass.close());
    });
  }

  @override
  void dispose() {
    unawaited(_childBloc.close());
    unawaited(_classBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (a, b) => _keyFor(_currentSession(a)) != _keyFor(_currentSession(b)),
      listener: (_, state) => _syncSession(state),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ChildSelectorBloc>.value(value: _childBloc),
          BlocProvider<ClassSelectorBloc>.value(value: _classBloc),
        ],
        child: widget.child,
      ),
    );
  }
}
