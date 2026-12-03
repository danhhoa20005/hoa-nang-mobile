import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/lucian_notched_nav_bar.dart';

/// Một mục điều hướng của shell.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon, this.badgeCount = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Khung shell chuẩn di động hiện đại (Facebook + Hoa Nắng):
/// hỗ trợ thanh đáy sát cạnh có thanh chỉ báo đỉnh trượt mượt ([LucianNotchedNavBar]) trên điện thoại
/// và tự chuyển sang `NavigationRail` trên màn hình rộng (≥ 840dp).
///
/// Hỗ trợ [visibleBranchIndices] khi một chức danh chỉ được hiển thị tập con các tab của
/// `StatefulShellRoute.indexedStack` (ví dụ nhân viên hỗ trợ trong `GuardShell` chỉ thấy `[0, 4]`).
class RoleShellScaffold extends StatelessWidget {
  const RoleShellScaffold({super.key, required this.shell, required this.destinations, this.visibleBranchIndices});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  /// Danh sách chỉ số branch thực tế tương ứng với từng mục hiển thị trên thanh điều hướng.
  /// Khi `null`, ánh xạ 1-1 theo thứ tự `0..destinations.length - 1`.
  final List<int>? visibleBranchIndices;

  List<ShellDestination> get _visibleDestinations {
    final indices = visibleBranchIndices;
    if (indices == null || indices.isEmpty) return destinations;
    if (destinations.length == indices.length) return destinations;
    return [
      for (final bi in indices)
        if (bi >= 0 && bi < destinations.length) destinations[bi],
    ];
  }

  int _branchIndexFor(int barIndex) {
    final indices = visibleBranchIndices;
    if (indices == null || indices.isEmpty) return barIndex;
    final clamped = barIndex.clamp(0, indices.length - 1);
    return indices[clamped];
  }

  int _selectedBarIndex(int itemCount) {
    if (itemCount <= 0) return 0;
    final indices = visibleBranchIndices;
    if (indices == null || indices.isEmpty) {
      return shell.currentIndex.clamp(0, itemCount - 1);
    }
    final mapped = indices.indexOf(shell.currentIndex);
    return mapped >= 0 && mapped < itemCount ? mapped : 0;
  }

  void _onSelect(int barIndex, {bool haptic = true}) {
    final branchIndex = _branchIndexFor(barIndex);
    if (haptic) AppHaptics.selection();
    shell.goBranch(branchIndex, initialLocation: branchIndex == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.expandedMin;
    final visible = _visibleDestinations;
    final selectedIndex = _selectedBarIndex(visible.length);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: selectedIndex,
                onDestinationSelected: _onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in visible)
                    NavigationRailDestination(
                      icon: d.badgeCount > 0 ? Badge.count(count: d.badgeCount, child: Icon(d.icon)) : Icon(d.icon),
                      selectedIcon: d.badgeCount > 0
                          ? Badge.count(count: d.badgeCount, child: Icon(d.selectedIcon))
                          : Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: shell),
          ],
        ),
      );
    }
    return Scaffold(
      body: shell,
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
