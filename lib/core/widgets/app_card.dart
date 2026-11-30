import 'package:flutter/material.dart';

import '../../app/theme/app_tokens.dart';
import '../formatting/formatters.dart';

/// Thẻ nội dung chuẩn (bo góc 20, viền mảnh, không đổ bóng nặng).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.card,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: Card(
        color: color,
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// Avatar chữ viết tắt. Không hiển thị ảnh trẻ khi chưa có chính sách cache an toàn.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = AppSizes.avatarMd});

  final String name;
  final double size;

  static const _tones = [
    (Color(0xFFF6DDBD), Color(0xFF80532E)),
    (Color(0xFFD9E3FC), Color(0xFF345BC5)),
    (Color(0xFFF6DFE5), Color(0xFF93435E)),
    (Color(0xFFD9EFE4), Color(0xFF27775C)),
    (Color(0xFFEEE9FF), Color(0xFF7451A7)),
  ];

  @override
  Widget build(BuildContext context) {
    final tone = _tones[name.hashCode.abs() % _tones.length];
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tone.$1, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Text(
          Formatters.initials(name),
          style: TextStyle(color: tone.$2, fontWeight: FontWeight.w800, fontSize: size * 0.34),
          textScaler: TextScaler.noScaling,
        ),
      ),
    );
  }
}

/// Tiêu đề mục kèm hành động tùy chọn.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: Text(title, style: Theme.of(context).textTheme.titleMedium)),
          ),
          if (actionLabel != null && onAction != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
