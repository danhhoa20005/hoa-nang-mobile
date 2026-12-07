import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme/app_text_scale.dart';

/// Văn bản dễ đọc chuẩn Hoa Nắng:
/// - **Không cắt dấu ba chấm (`...`)**: luôn hiển thị trọn vẹn nội dung.
/// - **Không bao giờ thu nhỏ dưới cỡ chữ Nhỏ nhất (`AppTextScale.small = 0.88`)**:
///   mọi bước co chữ để vừa 1 dòng hoặc vừa từ đơn đều dừng ở ngưỡng cỡ chữ Nhỏ nhất trong 3 cỡ.
/// - **Ưu tiên 1 dòng**: nếu vừa 1 dòng hoặc chỉ dư nhẹ trong ngưỡng [minSingleLineScale] (>= cỡ Nhỏ),
///   thu nhỏ mượt để giữ trọn vẹn trên 1 dòng gọn gàng.
/// - **Chỉ xuống dòng ở dấu cách, tuyệt đối không gãy từng chữ**: khi cần xuống dòng,
///   đảm bảo từ dài nhất luôn nằm trọn trong khung.
/// - Hỗ trợ đầy đủ `IntrinsicHeight` / `IntrinsicWidth` (ví dụ `HnCardGrid`) và giữ nguyên
///   widget [Text] thật bên trong để tương thích `Semantics`, `DefaultTextStyle` và `find.text`.
class AppReadableText extends StatelessWidget {
  const AppReadableText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.preferSingleLine = true,
    this.singleLineOnly = false,
    this.minSingleLineScale = AppTextScale.minAllowedFactor,
    this.minWordFitScale = AppTextScale.minAllowedFactor,
    this.textScaler,
    this.semanticsLabel,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Khi `true`, ưu tiên giữ văn bản trên 1 dòng nếu chỉ cần thu nhỏ nhẹ (>= [minSingleLineScale]).
  final bool preferSingleLine;

  /// Khi `true`, luôn giữ trên 1 dòng (dùng cho tab/thanh trượt cố định chiều cao), thu nhỏ nếu cần.
  final bool singleLineOnly;

  /// Ngưỡng thu nhỏ tối thiểu để ưu tiên giữ 1 dòng trước khi chuyển sang xuống dòng theo dấu cách.
  final double minSingleLineScale;

  /// Ngưỡng thu nhỏ tối thiểu khi một từ đơn dài hơn chiều rộng khung.
  final double minWordFitScale;

  final TextScaler? textScaler;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context);
    final effectiveStyle = defaultStyle.style.merge(style);
    final effectiveScaler = textScaler ?? MediaQuery.textScalerOf(context);
    final effectiveAlign = textAlign ?? defaultStyle.textAlign ?? TextAlign.start;
    final direction = Directionality.of(context);

    final config = _ReadableTextConfig(
      data: data,
      effectiveStyle: effectiveStyle,
      textScaler: effectiveScaler,
      textAlign: effectiveAlign,
      textDirection: direction,
      preferSingleLine: preferSingleLine,
      singleLineOnly: singleLineOnly,
      minSingleLineScale: minSingleLineScale,
      minWordFitScale: minWordFitScale,
    );

    return _ReadableTextLayoutBox(
      config: config,
      child: Text(
        data,
        style: style,
        textAlign: textAlign,
        softWrap: true,
        textScaler: textScaler,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}

final class _ReadableTextConfig {
  const _ReadableTextConfig({
    required this.data,
    required this.effectiveStyle,
    required this.textScaler,
    required this.textAlign,
    required this.textDirection,
    required this.preferSingleLine,
    required this.singleLineOnly,
    required this.minSingleLineScale,
    required this.minWordFitScale,
  });

  final String data;
  final TextStyle effectiveStyle;
  final TextScaler textScaler;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final bool preferSingleLine;
  final bool singleLineOnly;
  final double minSingleLineScale;
  final double minWordFitScale;

  bool sameMetricsAs(_ReadableTextConfig other) =>
      data == other.data &&
      effectiveStyle == other.effectiveStyle &&
      textScaler == other.textScaler &&
      textDirection == other.textDirection;

  bool sameLayoutAs(_ReadableTextConfig other) =>
      sameMetricsAs(other) &&
      textAlign == other.textAlign &&
      preferSingleLine == other.preferSingleLine &&
      singleLineOnly == other.singleLineOnly &&
      minSingleLineScale == other.minSingleLineScale &&
      minWordFitScale == other.minWordFitScale;
}

class _ReadableTextLayoutBox extends SingleChildRenderObjectWidget {
  const _ReadableTextLayoutBox({required this.config, required super.child});

  final _ReadableTextConfig config;

  @override
  _RenderReadableText createRenderObject(BuildContext context) => _RenderReadableText(config);

  @override
  void updateRenderObject(BuildContext context, _RenderReadableText renderObject) {
    renderObject.updateConfig(config);
  }
}

final class _LayoutPlan {
  const _LayoutPlan({required this.layoutWidth, required this.scale, required this.forceSingleLine});

  final double layoutWidth;
  final double scale;
  final bool forceSingleLine;
}

class _RenderReadableText extends RenderProxyBox {
  _RenderReadableText(this._config);

  static final RegExp _whitespace = RegExp(r'\s+');

  _ReadableTextConfig _config;
  bool _fullWidthDirty = true;
  bool _wordMetricsDirty = true;
  double _fullWidth = 0;
  double _maxWordWidth = 0;
  int _wordCount = 0;
  bool _hasExplicitNewline = false;

  double? _cachedIntrinsicWidth;
  double? _cachedIntrinsicHeight;

  double _scale = 1.0;
  Offset _paintOffset = Offset.zero;
  final LayerHandle<TransformLayer> _transformLayer = LayerHandle<TransformLayer>();

  void updateConfig(_ReadableTextConfig next) {
    if (_config.sameLayoutAs(next)) return;
    if (!_config.sameMetricsAs(next)) {
      _fullWidthDirty = true;
      _wordMetricsDirty = true;
    }
    _cachedIntrinsicWidth = null;
    _cachedIntrinsicHeight = null;
    _config = next;
    markNeedsLayout();
  }

  double _measureSingleLine(String sample) {
    final painter = TextPainter(
      text: TextSpan(text: sample, style: _config.effectiveStyle),
      maxLines: 1,
      textDirection: _config.textDirection,
      textScaler: _config.textScaler,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  /// Fast path: chỉ đo tổng chiều rộng 1 dòng; bỏ qua tách từ khi văn bản đã vừa khít 1 dòng.
  void _ensureFullWidth() {
    if (!_fullWidthDirty) return;
    _fullWidthDirty = false;
    final text = _config.data;
    _hasExplicitNewline = text.contains('\n');
    if (text.isEmpty) {
      _fullWidth = 0;
      _maxWordWidth = 0;
      _wordCount = 0;
      _wordMetricsDirty = false;
      return;
    }
    _fullWidth = _hasExplicitNewline ? double.infinity : _measureSingleLine(text);
  }

  /// Lazy path: chỉ tách từ và đo từ dài nhất khi thực sự cần xuống dòng hoặc tính minIntrinsicWidth.
  void _ensureWordMetrics() {
    _ensureFullWidth();
    if (!_wordMetricsDirty) return;
    _wordMetricsDirty = false;
    final text = _config.data;
    if (text.isEmpty) return;

    final words = text.trim().split(_whitespace).where((w) => w.isNotEmpty).toList(growable: false);
    _wordCount = words.length;
    if (_wordCount <= 1) {
      _maxWordWidth = _hasExplicitNewline ? _measureSingleLine(text.trim()) : _fullWidth;
      return;
    }

    var widest = 0.0;
    final seen = <String>{};
    for (final word in words) {
      if (!seen.add(word)) continue;
      final w = _measureSingleLine(word);
      if (w > widest) widest = w;
    }
    _maxWordWidth = widest;
  }

  double _minAllowedScale() =>
      AppTextScale.minShrinkScaleFor(_config.textScaler, baseFontSize: _config.effectiveStyle.fontSize ?? 14.0);

  _LayoutPlan _planForWidth(double maxWidth) {
    _ensureFullWidth();
    if (_config.data.isEmpty || maxWidth.isInfinite || maxWidth <= 0) {
      return _LayoutPlan(layoutWidth: maxWidth, scale: 1.0, forceSingleLine: false);
    }

    // 1. Vừa khít 1 dòng ở cỡ chữ chuẩn -> giữ nguyên 100%, không tách từ / không biến đổi.
    if (!_hasExplicitNewline && _fullWidth <= maxWidth + 0.5) {
      return _LayoutPlan(layoutWidth: maxWidth, scale: 1.0, forceSingleLine: false);
    }

    final minScaleFloor = _minAllowedScale();
    final effectiveMinSingleLine = math.max(_config.minSingleLineScale, minScaleFloor);
    final effectiveMinWordFit = math.max(_config.minWordFitScale, minScaleFloor);

    // 2. Bắt buộc 1 dòng -> chỉ giữ 1 dòng nếu không phải thu nhỏ xuống dưới cỡ chữ Nhỏ nhất;
    //    nếu cụm nhiều từ quá dài khiến chữ nhỏ hơn cỡ Nhỏ, tự động chuyển sang xuống dòng theo dấu cách.
    if (_config.singleLineOnly) {
      final singleLineRatio = _fullWidth > 0 && _fullWidth.isFinite ? (maxWidth / _fullWidth) : 1.0;
      if (singleLineRatio >= minScaleFloor) {
        return _LayoutPlan(
          layoutWidth: double.infinity,
          scale: singleLineRatio.clamp(minScaleFloor, 1.0),
          forceSingleLine: true,
        );
      }
      _ensureWordMetrics();
      if (_wordCount <= 1 && !_hasExplicitNewline) {
        return _LayoutPlan(layoutWidth: double.infinity, scale: minScaleFloor, forceSingleLine: true);
      }
    }

    // 3. Ưu tiên 1 dòng nếu chỉ tràn nhẹ trong ngưỡng cho phép (>= cỡ chữ Nhỏ nhất).
    if (!_config.singleLineOnly && _config.preferSingleLine && !_hasExplicitNewline && _fullWidth > 0) {
      final singleLineRatio = maxWidth / _fullWidth;
      if (singleLineRatio >= effectiveMinSingleLine) {
        return _LayoutPlan(layoutWidth: double.infinity, scale: singleLineRatio, forceSingleLine: true);
      }
    }

    // 4. Cần xuống dòng -> lúc này mới đo từng từ (lazy) để chặn gãy giữa từ.
    _ensureWordMetrics();
    final hasSpaces = _wordCount > 1;
    if (!hasSpaces && !_hasExplicitNewline) {
      final fitScale = _fullWidth > 0 ? (maxWidth / _fullWidth).clamp(minScaleFloor, 1.0) : 1.0;
      return _LayoutPlan(layoutWidth: double.infinity, scale: fitScale, forceSingleLine: true);
    }

    // 5. Xuống dòng theo dấu cách: nếu mọi từ đều lọt khung -> xuống dòng chuẩn ở scale 1.0.
    if (_maxWordWidth <= maxWidth + 0.5) {
      return _LayoutPlan(layoutWidth: maxWidth, scale: 1.0, forceSingleLine: false);
    }

    // 6. Có từ đơn dài hơn khung -> mở rộng khung đo vừa bằng từ dài nhất rồi thu nhỏ không dưới cỡ Nhỏ.
    final safeLayoutWidth = _maxWordWidth + 1.0;
    final wordScale = (maxWidth / safeLayoutWidth).clamp(effectiveMinWordFit, 1.0);
    return _LayoutPlan(layoutWidth: safeLayoutWidth, scale: wordScale, forceSingleLine: false);
  }

  double _measureHeight(double width) {
    if (_cachedIntrinsicHeight != null && _cachedIntrinsicWidth == width) {
      return _cachedIntrinsicHeight!;
    }
    if (_config.data.isEmpty) {
      final painter = TextPainter(
        text: TextSpan(text: '', style: _config.effectiveStyle),
        textDirection: _config.textDirection,
        textScaler: _config.textScaler,
      )..layout();
      final h = painter.height;
      painter.dispose();
      _cachedIntrinsicWidth = width;
      _cachedIntrinsicHeight = h;
      return h;
    }
    final plan = _planForWidth(width);
    final painter = TextPainter(
      text: TextSpan(text: _config.data, style: _config.effectiveStyle),
      textAlign: _config.textAlign,
      textDirection: _config.textDirection,
      textScaler: _config.textScaler,
      maxLines: plan.forceSingleLine ? 1 : null,
    )..layout(maxWidth: plan.layoutWidth);
    final h = painter.height * plan.scale;
    painter.dispose();
    _cachedIntrinsicWidth = width;
    _cachedIntrinsicHeight = h;
    return h;
  }

  Offset _computeOffset(Size boxSize, Size visualSize) {
    final extraW = math.max(0.0, boxSize.width - visualSize.width);
    final extraH = math.max(0.0, boxSize.height - visualSize.height);
    final isRtl = _config.textDirection == TextDirection.rtl;
    final dx = switch (_config.textAlign) {
      TextAlign.center => extraW / 2,
      TextAlign.right => extraW,
      TextAlign.left => 0.0,
      TextAlign.end => isRtl ? 0.0 : extraW,
      TextAlign.start || TextAlign.justify => isRtl ? extraW : 0.0,
    };
    return Offset(dx, extraH / 2);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    if (_config.singleLineOnly) {
      _ensureFullWidth();
      if (_fullWidth.isFinite) return _fullWidth;
    }
    _ensureWordMetrics();
    return _maxWordWidth;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    _ensureFullWidth();
    if (_fullWidth.isFinite) return _fullWidth;
    _ensureWordMetrics();
    return _maxWordWidth;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _measureHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _measureHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final childBaseline = child?.getDistanceToActualBaseline(baseline);
    if (childBaseline == null) return null;
    return _paintOffset.dy + childBaseline * _scale;
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    final maxW = constraints.maxWidth;
    if (maxW.isInfinite || maxW <= 0 || _config.data.isEmpty) {
      _scale = 1.0;
      _paintOffset = Offset.zero;
      c.layout(constraints, parentUsesSize: true);
      size = c.size;
      return;
    }

    final plan = _planForWidth(maxW);
    final childConstraints = plan.scale == 1.0 && !plan.forceSingleLine
        ? BoxConstraints(minWidth: constraints.minWidth, maxWidth: maxW, minHeight: 0, maxHeight: double.infinity)
        : BoxConstraints(minWidth: 0, maxWidth: plan.layoutWidth, minHeight: 0, maxHeight: double.infinity);

    c.layout(childConstraints, parentUsesSize: true);
    final raw = c.size;
    final minScaleFloor = _minAllowedScale();
    var scale = math.max(plan.scale, minScaleFloor);
    if (raw.width > 0 && raw.width * scale > maxW + 0.5) {
      scale = (maxW / raw.width).clamp(minScaleFloor, 1.0);
    }
    if (constraints.hasBoundedHeight &&
        constraints.maxHeight > 0 &&
        raw.height > 0 &&
        raw.height * scale > constraints.maxHeight + 0.5) {
      final heightScale = (constraints.maxHeight / raw.height).clamp(minScaleFloor, 1.0);
      if (heightScale < scale) scale = heightScale;
    }

    _scale = scale;
    final visualSize = Size(raw.width * scale, raw.height * scale);
    size = constraints.constrain(visualSize);
    _paintOffset = _computeOffset(size, visualSize);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    if (_scale == 1.0) {
      _transformLayer.layer = null;
      context.paintChild(c, offset + _paintOffset);
      return;
    }
    final transform = Matrix4.diagonal3Values(_scale, _scale, 1.0);
    _transformLayer.layer = context.pushTransform(
      needsCompositing,
      offset + _paintOffset,
      transform,
      (ctx, innerOffset) => ctx.paintChild(c, innerOffset),
      oldLayer: _transformLayer.layer,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    if (_scale == 1.0) {
      return result.addWithPaintOffset(
        offset: _paintOffset,
        position: position,
        hitTest: (res, transformed) => c.hitTest(res, position: transformed),
      );
    }
    final transform = Matrix4.translationValues(_paintOffset.dx, _paintOffset.dy, 0.0)
      ..multiply(Matrix4.diagonal3Values(_scale, _scale, 1.0));
    return result.addWithPaintTransform(
      transform: transform,
      position: position,
      hitTest: (res, transformed) => c.hitTest(res, position: transformed),
    );
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(Matrix4.translationValues(_paintOffset.dx, _paintOffset.dy, 0.0));
    if (_scale != 1.0) {
      transform.multiply(Matrix4.diagonal3Values(_scale, _scale, 1.0));
    }
  }

  @override
  void dispose() {
    _transformLayer.layer = null;
    super.dispose();
  }
}
