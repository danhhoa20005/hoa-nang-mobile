import 'package:flutter/material.dart';

import '../../../../core/assets/app_assets.dart';
import '../../../../core/assets/app_svg.dart';

/// Biểu tượng hoa mặt trời 3D clay thương hiệu Hoa Nắng School (dự phòng SVG vector).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        AppAssets.clayBrandDaisy,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => AppSvg(asset: AppAssets.mascotSun, size: size, fallbackIcon: Icons.wb_sunny_rounded),
      ),
    );
  }
}
