import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/network_info.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/app_offline_banner.dart';
import '../../core/widgets/lucian_notched_nav_bar.dart';
import '../di/injector.dart';

/// Một mục điều hướng của shell.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon, this.badgeCount = 0});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
}

/// Khung shell chuẩn di động hiện đại (Facebook + Hoa Nắng):
/// giữ nguyên 5 tab theo từng vai trò qua `StatefulShellRoute.indexedStack`, sử dụng thanh đáy
/// sát cạnh có thanh chỉ báo đỉnh trượt mượt ([LucianNotchedNavBar]) trên điện thoại và tự chuyển
/// sang `NavigationRail` trên màn hình rộng (≥ 840dp).
class RoleShellScaffold extends StatelessWidget {
  const RoleShellScaffold({super.key, required this.shell, required this.destinations});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  void _onSelect(int index, {bool haptic = true}) {
    if (haptic) AppHaptics.selection();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppBreakpoints.expandedMin;
    final body = Column(
      children: [
        AppOfflineBanner(networkInfo: sl<NetworkInfo>()),
        Expanded(child: shell),
      ],
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in destinations)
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
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: LucianNotchedNavBar(
        selectedIndex: shell.currentIndex,
        onSelected: (index) => _onSelect(index, haptic: false),
        items: [
          for (final d in destinations)
            LucianNotchedNavItem(label: d.label, icon: d.icon, selectedIcon: d.selectedIcon, badgeCount: d.badgeCount),
        ],
      ),
    );
  }
}
