import 'dart:io';

/// Chọn ảnh golden canonical theo hệ điều hành rasterizer (Linux FreeType trên
/// CI `ubuntu-24.04` vs macOS CoreText cục bộ), giữ nguyên ngưỡng sai khác
/// tuyệt đối 0.00% (0 px) — không nới tolerance để che lỗi (HN-002).
String goldenAssetPath(String fileName) => Platform.isLinux ? 'goldens/linux/$fileName' : 'goldens/$fileName';
