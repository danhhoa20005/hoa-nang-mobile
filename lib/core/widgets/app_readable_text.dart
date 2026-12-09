import 'package:flutter/material.dart';

/// Văn bản dễ đọc chuẩn Kindexa, giữ nguyên tỷ lệ chữ từ hệ điều hành.
///
/// Khi thiếu chiều rộng, xuống dòng theo bố cục văn bản của Flutter; từ đơn quá
/// dài được ngắt ở ranh giới ký tự hiển thị thay vì vẽ lấn sang phần tử bên cạnh.
/// Không co chữ sau layout, cắt nội dung hay giới hạn số dòng để che lỗi bố cục.
/// Thành phần cha phải cho phép tăng chiều cao khi văn bản xuống dòng.
class AppReadableText extends StatelessWidget {
  const AppReadableText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.preferSingleLine = true,
    this.singleLineOnly = false,
    this.minSingleLineScale = 1.0,
    this.minWordFitScale = 1.0,
    this.textScaler,
    this.semanticsLabel,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;

  /// Gợi ý tương thích với bên gọi cũ: giữ một dòng khi nội dung vừa khung.
  /// Không được thu nhỏ chữ nếu cần xuống dòng để giữ cỡ chữ đã chọn.
  final bool preferSingleLine;

  /// Gợi ý một dòng của bên gọi cũ; khả năng đọc được ưu tiên khi thiếu chỗ.
  final bool singleLineOnly;

  /// Tham số tương thích của API cũ; không còn áp dụng phép co chữ cục bộ.
  final double minSingleLineScale;

  /// Tham số tương thích của API cũ; từ dài xuống dòng, không bị co chữ.
  final double minWordFitScale;

  final TextScaler? textScaler;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final inherited = DefaultTextStyle.of(context);
    return DefaultTextStyle(
      style: inherited.style,
      textAlign: inherited.textAlign,
      softWrap: true,
      overflow: TextOverflow.visible,
      textWidthBasis: inherited.textWidthBasis,
      textHeightBehavior: inherited.textHeightBehavior,
      child: Text(
        data,
        style: style,
        textAlign: textAlign,
        softWrap: true,
        overflow: TextOverflow.visible,
        textScaler: textScaler,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}
