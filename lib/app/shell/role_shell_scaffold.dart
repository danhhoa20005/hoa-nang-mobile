import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/lucian_notched_nav_bar.dart';
import '../../features/auth/domain/entities/auth_entities.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

/// Một mục điều hướng của shell.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon, this.badgeCount = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Đọc an toàn `AuthSession` cho 7 shell (trả `null` khi dựng cô lập trong unit test).
AuthSession? watchAuthSessionForShell(BuildContext context) {
  try {
    return context.select<AuthBloc, AuthSession?>((b) => b.state.session);
  } on ProviderNotFoundException {
    return null;
  }
}

/// Khung shell chuẩn di động hiện đại (Facebook + Hoa Nắng):
/// - Thanh đáy thích ứng có chỉ báo trượt mượt ([LucianNotchedNavBar]) trên điện thoại.
/// - `NavigationRail` bọc cuộn thích ứng trên màn hình rộng (≥ 840dp) và màn ngang 852×393 + 200% chữ.
/// - Hỗ trợ [visibleBranchIndices] động theo `RoleNavRegistry` và tự chuyển về branch hợp lệ đầu tiên
///   sau frame khi phiên làm mới tắt module của tab đang mở (HN-019).
class RoleShellScaffold extends StatefulWidget {
  const RoleShellScaffold({super.key, required this.shell, required this.destinations, this.visibleBranchIndices});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  /// Danh sách chỉ số branch thực tế tương ứng với từng mục hiển thị trên thanh điều hướng.
  /// Khi `null`, ánh xạ 1-1 theo thứ tự `0..destinations.length - 1`.
  final List<int>? visibleBranchIndices;

  @override
  State<RoleShellScaffold> createState() => _RoleShellScaffoldState();
}

class _RoleShellScaffoldState extends State<RoleShellScaffold> {
  int? _pendingSyncBranch;

  @override
  void initState() {
    super.initState();
    _syncCurrentBranchIfHidden();
  }

  @override
  void didUpdateWidget(covariant RoleShellScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncCurrentBranchIfHidden();
  }

  void _syncCurrentBranchIfHidden() {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      _pendingSyncBranch = null;
      return;
    }
    if (indices.contains(widget.shell.currentIndex)) {
      _pendingSyncBranch = null;
      return;
    }
    final target = indices.first;
    if (_pendingSyncBranch == target) return;
    _pendingSyncBranch = target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pendingSyncBranch = null;
      final currentIndices = widget.visibleBranchIndices;
      if (currentIndices != null && currentIndices.isNotEmpty && !currentIndices.contains(widget.shell.currentIndex)) {
        widget.shell.goBranch(currentIndices.first);
      }
    });
  }

  List<ShellDestination> get _visibleDestinations {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) return widget.destinations;
    if (widget.destinations.length == indices.length) return widget.destinations;
    return [
      for (final bi in indices)
        if (bi >= 0 && bi < widget.destinations.length) widget.destinations[bi],
    ];
  }

  int _branchIndexFor(int barIndex) {
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) return barIndex;
    final clamped = barIndex.clamp(0, indices.length - 1);
    return indices[clamped];
  }

  int _selectedBarIndex(int itemCount) {
    if (itemCount <= 0) return 0;
    final indices = widget.visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      return widget.shell.currentIndex.clamp(0, itemCount - 1);
    }
    final mapped = indices.indexOf(widget.shell.currentIndex);
    return mapped >= 0 && mapped < itemCount ? mapped : 0;
  }

  void _onSelect(int barIndex, {bool haptic = true}) {
    final branchIndex = _branchIndexFor(barIndex);
    if (haptic) AppHaptics.selection();
    widget.shell.goBranch(branchIndex, initialLocation: branchIndex == widget.shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    _syncCurrentBranchIfHidden();
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.expandedMin;
    final visible = _visibleDestinations;
    final selectedIndex = _selectedBarIndex(visible.length);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: NavigationRail(
                        selectedIndex: selectedIndex,
                        onDestinationSelected: _onSelect,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final d in visible)
                            NavigationRailDestination(
                              icon: d.badgeCount > 0
                                  ? Badge.count(count: d.badgeCount, child: Icon(d.icon))
                                  : Icon(d.icon),
                              selectedIcon: d.badgeCount > 0
                                  ? Badge.count(count: d.badgeCount, child: Icon(d.selectedIcon))
                                  : Icon(d.selectedIcon),
                              label: Text(d.label),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: widget.shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: widget.shell,
      bottomNavigationBar: LucianNotchedNavBar(
        selectedIndex: selectedIndex,
        onSelected: (index) => _onSelect(index, haptic: false),
        items: [
          for (final d in visible)
            LucianNotchedNavItem(label: d.label, icon: d.icon, selectedIcon: d.selectedIcon, badgeCount: d.badgeCount),
        ],
      ),
    );
  }
}
