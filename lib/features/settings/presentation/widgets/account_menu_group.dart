import 'package:flutter/material.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';

/// Một mục điều hướng trong màn hình Tài khoản.
class AccountMenuEntry {
  const AccountMenuEntry({required this.icon, required this.title, this.subtitle, this.trailing, this.onTap});

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
}

/// Nhóm các mục điều hướng bọc trong một [AppCard] gọn gàng, touch target ≥ 48dp.
class AccountMenuGroup extends StatelessWidget {
  const AccountMenuGroup({super.key, required this.entries});

  final List<AccountMenuEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const Divider(height: 1, indent: 56),
            ListTile(
              minTileHeight: AppSizes.minTouch + 4,
              leading: Icon(entries[i].icon, color: Theme.of(context).colorScheme.primary),
              title: Text(entries[i].title),
              subtitle: entries[i].subtitle == null ? null : Text(entries[i].subtitle!),
              trailing: entries[i].trailing ?? const Icon(Icons.chevron_right_rounded),
              onTap: entries[i].onTap,
            ),
          ],
        ],
      ),
    );
  }
}
