import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/network/network_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/app_haptics.dart';
import '../../core/widgets/app_offline_banner.dart';
import '../di/injector.dart';

/// Một mục điều hướng của shell.
class ShellDestination {
  const ShellDestination({required this.label, required this.icon, required this.selectedIcon});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Khung shell dùng chung cho Parent/Teacher: thanh điều hướng bo tròn nổi trên điện thoại,
/// NavigationRail trên màn hình rộng (≥ 840dp), giữ state từng tab
/// (StatefulShellRoute.indexedStack giữ vị trí cuộn khi quay lại).
class RoleShellScaffold extends StatelessWidget {
  const RoleShellScaffold({super.key, required this.shell, required this.destinations});

  final StatefulNavigationShell shell;
  final List<ShellDestination> destinations;

  void _onSelect(int index) {
    AppHaptics.selection();
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    // NOTE: SafeArea(bottom: false) nằm bên trong nhánh offline của
    // AppOfflineBanner để tránh tạo khoảng trống status bar kép khi đang online.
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
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      body: body,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: isDark ? 0.85 : 0.75)),
          ),
          boxShadow: isDark
              ? null
              : const [BoxShadow(color: AppPalette.dockShadow, blurRadius: 20, offset: Offset(0, -6))],
        ),
        clipBehavior: Clip.antiAlias,
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: _onSelect,
          backgroundColor: Colors.transparent,
          elevation: 0,
          destinations: [
            for (final d in destinations)
              NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
          ],
        ),
      ),
    );
  }
}
