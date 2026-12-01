import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_tokens.dart';

/// Widget hiển thị SVG vector tĩnh theo chuẩn Clean Architecture.
///
/// NOTE: Không chứa nghiệp vụ hay gọi API. Dùng `tint` chỉ cho icon đơn sắc;
/// không tint lên minh họa/icon nhiều màu để giữ đúng nhận diện trạng thái.
class AppSvg extends StatelessWidget {
  const AppSvg({
    super.key,
    required this.asset,
    this.size = 24,
    this.width,
    this.height,
    this.tint,
    this.label,
    this.fit = BoxFit.contain,
    this.fallbackIcon,
  });

  final String asset;
  final double size;
  final double? width;
  final double? height;
  final Color? tint;
  final String? label;
  final BoxFit fit;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;
    return SvgPicture.asset(
      asset,
      width: w,
      height: h,
      fit: fit,
      colorFilter: tint == null ? null : ColorFilter.mode(tint!, BlendMode.srcIn),
      semanticsLabel: label,
      excludeFromSemantics: label == null,
      placeholderBuilder: (_) => SizedBox(width: w, height: h),
      errorBuilder: (_, _, _) => Icon(
        fallbackIcon ?? Icons.broken_image_outlined,
        size: size,
        color: tint ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Phản hồi nhấn co nhẹ (120ms) tôn trọng cài đặt Reduced Motion của hệ thống.
///
/// NOTE: Tuyệt đối không chạy ticker vô hạn; khi `disableAnimationsOf(context)`
/// bật thì giữ nguyên tỷ lệ 1.0 không gây chóng mặt.
class AppPressScale extends StatefulWidget {
  const AppPressScale({super.key, required this.child, this.onTap, this.pressedScale = 0.96});

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<AppPressScale> createState() => _AppPressScaleState();
}

class _AppPressScaleState extends State<AppPressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final scale = (!reduceMotion && _pressed) ? widget.pressedScale : 1.0;

    return Listener(
      onPointerDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onPointerUp: widget.onTap == null ? null : (_) => _setPressed(false),
      onPointerCancel: widget.onTap == null ? null : (_) => _setPressed(false),
      child: AnimatedScale(
        scale: scale,
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Khung minh họa trạng thái rỗng/mất mạng đặt kích thước tối ưu và tự co trên màn nhỏ.
class AppStateIllustration extends StatelessWidget {
  const AppStateIllustration({super.key, required this.asset, this.width = 160, this.height = 120, this.fallbackIcon});

  final String asset;
  final double width;
  final double height;
  final IconData? fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppSvg(asset: asset, width: width, height: height, fallbackIcon: fallbackIcon),
    );
  }
}
