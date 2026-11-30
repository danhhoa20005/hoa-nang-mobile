import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// Biểu tượng thương hiệu tạm thời (Hoa Nắng — tên làm việc, chưa chốt).
///
/// NOTE: Vẽ bằng icon Material, không dùng logo/ảnh có bản quyền.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? Theme.of(context).colorScheme.primaryContainer : AppPalette.textPrimary;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(size * 0.32)),
        child: Icon(Icons.wb_sunny_rounded, color: const Color(0xFFF4B755), size: size * 0.55),
      ),
    );
  }
}
