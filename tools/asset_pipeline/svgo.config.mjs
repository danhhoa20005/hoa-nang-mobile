// Cấu hình SVGO khóa phiên bản cho Hoa Nắng School.
// SECURITY/GEOMETRY: Tuyệt đối giữ nguyên viewBox và cấu trúc hình học;
// không bật removeViewBox hoặc thay đổi fill-rule gây vỡ icon trong Flutter.
export default {
  multipass: true,
  floatPrecision: 2,
  plugins: [
    {
      name: 'preset-default',
      params: {
        overrides: {
          removeViewBox: false,
          cleanupIds: {
            minify: false,
          },
          convertPathData: {
            floatPrecision: 2,
          },
        },
      },
    },
    'removeDimensions',
    'sortAttrs',
  ],
};
