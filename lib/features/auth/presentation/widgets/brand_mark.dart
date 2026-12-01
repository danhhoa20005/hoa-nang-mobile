import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';

/// Biểu tượng mặt trời mỉm cười vector SVG trang trí thương hiệu Hoa Nắng School.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AppSvg(asset: AppAssets.mascotSun, size: size, fallbackIcon: Icons.wb_sunny_rounded),
    );
  }
}
