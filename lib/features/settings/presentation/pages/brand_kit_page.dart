import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_paths.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/assets/hoa_nang_kit_assets.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/hn_segmented_tabs.dart';
import '../../../auth/presentation/widgets/brand_mark.dart';
import '../widgets/brand_kit_sections.dart';

/// Màn **Thư viện nhận diện & Tài nguyên Hoa Nắng** (`/brand-kit`):
/// trình bày đầy đủ 100% tài nguyên PNG trích xuất từ `Hoa_Nang_App_Asset_Kit (1).zip`
/// gồm Logo & App Icon (19 PNG), Minh họa 3D Glass (10 PNG), Linh vật 2D (29 PNG),
/// Đồ họa & Module (22 PNG), Pattern lặp (3 PNG), Ảnh nền (8 ảnh) và Bảng màu.
class BrandKitPage extends StatefulWidget {
  const BrandKitPage({super.key});

  @override
  State<BrandKitPage> createState() => _BrandKitPageState();
}

class _BrandKitPageState extends State<BrandKitPage> {
  int _tab = 0;

  static const _tabs = <HnSegmentOption<int>>[
    HnSegmentOption(value: 0, label: 'Logo'),
    HnSegmentOption(value: 1, label: 'Linh vật'),
    HnSegmentOption(value: 2, label: 'Đồ họa'),
    HnSegmentOption(value: 3, label: 'Nền'),
  ];

  static const _logoCoreEntries = <BrandKitEntry>[
    BrandKitEntry('App Icon Bo góc', HoaNangKitAssets.appIconRounded),
    BrandKitEntry('App Icon Đầy khung', HoaNangKitAssets.appIconFullBleed),
    BrandKitEntry('Glass 3D', HoaNangKitAssets.mascotGlass),
    BrandKitEntry('Phẳng 2D', HoaNangKitAssets.mascotFlat),
    BrandKitEntry('Đơn sắc Xanh', HoaNangKitAssets.mascotMonoGreen),
    BrandKitEntry('Đơn sắc Trắng', HoaNangKitAssets.mascotMonoWhite, darkBackdrop: true),
    BrandKitEntry('Đơn sắc Đen', HoaNangKitAssets.mascotMonoBlack),
    BrandKitEntry('Logo Ngang Sáng', HoaNangKitAssets.logoHorizontalLight),
    BrandKitEntry('Logo Ngang Tối', HoaNangKitAssets.logoHorizontalDark, darkBackdrop: true),
    BrandKitEntry('Logo Ngang Đen', HoaNangKitAssets.logoHorizontalMonoBlack),
    BrandKitEntry('Logo Ngang Trắng', HoaNangKitAssets.logoHorizontalMonoWhite, darkBackdrop: true),
    BrandKitEntry('Logo Dọc Sáng', HoaNangKitAssets.logoVerticalLight),
    BrandKitEntry('Logo Dọc Tối', HoaNangKitAssets.logoVerticalDark, darkBackdrop: true),
    BrandKitEntry('Logo Dọc Đen', HoaNangKitAssets.logoVerticalMonoBlack),
    BrandKitEntry('Logo Dọc Trắng', HoaNangKitAssets.logoVerticalMonoWhite, darkBackdrop: true),
    BrandKitEntry('Chữ Sáng', HoaNangKitAssets.logoWordmarkLight),
    BrandKitEntry('Chữ Tối', HoaNangKitAssets.logoWordmarkDark, darkBackdrop: true),
    BrandKitEntry('Chữ Đen', HoaNangKitAssets.logoWordmarkMonoBlack),
    BrandKitEntry('Chữ Trắng', HoaNangKitAssets.logoWordmarkMonoWhite, darkBackdrop: true),
  ];

  static const _standaloneEntries = <BrandKitEntry>[
    BrandKitEntry('Mầm Non 3D Toàn thân', HoaNangKitAssets.glassFullBody),
    BrandKitEntry('Huy hiệu Hoa Nắng', HoaNangKitAssets.glassBadge),
    BrandKitEntry('App Icon 3D Trong suốt', HoaNangKitAssets.glassAppIconTransparent),
    BrandKitEntry('App Icon 3D Nền sáng', HoaNangKitAssets.glassAppIconLight),
    BrandKitEntry('Lockup Ngang 3D', HoaNangKitAssets.glassHorizontal),
    BrandKitEntry('Lockup Dọc 3D', HoaNangKitAssets.glassVertical),
    BrandKitEntry('Tham chiếu Mập tròn', HoaNangKitAssets.flatChubbyRef),
    BrandKitEntry('Tham chiếu Khuôn mặt', HoaNangKitAssets.flatFaceRef),
    BrandKitEntry('Tham chiếu Toàn thân', HoaNangKitAssets.flatFullBodyRef),
    BrandKitEntry('Tham chiếu Nửa thân', HoaNangKitAssets.flatHalfBodyRef),
  ];

  static const _mascotPoseEntries = <BrandKitEntry>[
    BrandKitEntry('Khuôn mặt', HoaNangKitAssets.mascotFace),
    BrandKitEntry('Nửa thân', HoaNangKitAssets.mascotHalfBody),
    BrandKitEntry('Toàn thân', HoaNangKitAssets.mascotFullBody),
    BrandKitEntry('Vẫy chào', HoaNangKitAssets.mascotWave),
    BrandKitEntry('Đọc sách', HoaNangKitAssets.mascotReading),
    BrandKitEntry('Ăn mừng', HoaNangKitAssets.mascotCelebrate),
    BrandKitEntry('Ôm trái tim', HoaNangKitAssets.mascotHoldingHeart),
    BrandKitEntry('Khám phá', HoaNangKitAssets.mascotSearching),
  ];

  static const _mascotExpressionEntries = <BrandKitEntry>[
    BrandKitEntry('Vui vẻ', HoaNangKitAssets.expHappy),
    BrandKitEntry('Phấn khởi', HoaNangKitAssets.expExcited),
    BrandKitEntry('Tò mò', HoaNangKitAssets.expCurious),
    BrandKitEntry('Buồn ngủ', HoaNangKitAssets.expSleep),
    BrandKitEntry('Tự hào', HoaNangKitAssets.expProud),
    BrandKitEntry('Ngại ngùng', HoaNangKitAssets.expShy),
    BrandKitEntry('Yêu thương', HoaNangKitAssets.expLove),
    BrandKitEntry('Buồn nhẹ', HoaNangKitAssets.expSad),
    BrandKitEntry('Nháy mắt', HoaNangKitAssets.expWink),
  ];

  static const _mascotStateEntries = <BrandKitEntry>[
    BrandKitEntry('Trống dữ liệu', HoaNangKitAssets.stateEmpty),
    BrandKitEntry('Báo lỗi', HoaNangKitAssets.stateError),
    BrandKitEntry('Đang tải', HoaNangKitAssets.stateLoading),
    BrandKitEntry('Không tìm thấy', HoaNangKitAssets.stateNoResults),
    BrandKitEntry('Ngoại tuyến', HoaNangKitAssets.stateOffline),
    BrandKitEntry('Thành công', HoaNangKitAssets.stateSuccess),
    BrandKitEntry('Logo Squircle', HoaNangKitAssets.logoSquircle),
    BrandKitEntry('Logo Tròn Sáng', HoaNangKitAssets.logoRoundLight),
    BrandKitEntry('Logo Tròn Tối', HoaNangKitAssets.logoRoundDark, darkBackdrop: true),
    BrandKitEntry('Logo Vuông', HoaNangKitAssets.logoSquare),
    BrandKitEntry('Đơn sắc Xanh 2D', HoaNangKitAssets.logoMonoGreen2d),
    BrandKitEntry('Đơn sắc Navy 2D', HoaNangKitAssets.logoMonoNavy2d),
  ];

  static const _moduleEntries = <BrandKitEntry>[
    BrandKitEntry('Điểm danh', HoaNangKitAssets.moduleAttendance),
    BrandKitEntry('Lịch / Xin nghỉ', HoaNangKitAssets.moduleCalendar),
    BrandKitEntry('Học phí', HoaNangKitAssets.moduleFees),
    BrandKitEntry('Thư viện ảnh', HoaNangKitAssets.moduleGallery),
    BrandKitEntry('Phát triển', HoaNangKitAssets.moduleGrowth),
    BrandKitEntry('Sức khỏe', HoaNangKitAssets.moduleHealth),
    BrandKitEntry('Trang chủ', HoaNangKitAssets.moduleHome),
    BrandKitEntry('Học tập', HoaNangKitAssets.moduleLearning),
    BrandKitEntry('Bữa ăn', HoaNangKitAssets.moduleMeal),
    BrandKitEntry('Tin nhắn', HoaNangKitAssets.moduleMessages),
    BrandKitEntry('Thông báo', HoaNangKitAssets.moduleNotifications),
    BrandKitEntry('Hồ sơ', HoaNangKitAssets.moduleProfile),
    BrandKitEntry('Ngôi trường', HoaNangKitAssets.moduleSchool),
    BrandKitEntry('Cài đặt', HoaNangKitAssets.moduleSettings),
  ];

  static const _stickerEntries = <BrandKitEntry>[
    BrandKitEntry('Sách học', HoaNangKitAssets.stickerBook),
    BrandKitEntry('Đám mây', HoaNangKitAssets.stickerCloud),
    BrandKitEntry('Hoa cúc', HoaNangKitAssets.stickerFlower),
    BrandKitEntry('Trái tim', HoaNangKitAssets.stickerHeart),
    BrandKitEntry('Đồi cỏ', HoaNangKitAssets.stickerHills),
    BrandKitEntry('Cặp lá mầm', HoaNangKitAssets.stickerLeafPair),
    BrandKitEntry('Ngôi sao', HoaNangKitAssets.stickerStar),
    BrandKitEntry('Mặt trời', HoaNangKitAssets.stickerSun),
  ];

  void _openOnboarding() {
    try {
      context.push(AppPaths.onboarding);
    } on Object {
      // Fallback an toàn khi dựng độc lập trong widget test không có GoRouter.
    }
  }

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpacing.screenGutter(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: 30, variant: BrandMarkVariant.appIcon),
            SizedBox(width: AppSpacing.xs),
            Flexible(child: Text('Bộ nhận diện Hoa Nắng', overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: ListView(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.sm, gutter, AppSpacing.xl),
            children: [
              BrandKitHeroBanner(onReplayOnboarding: _openOnboarding),
              const SizedBox(height: AppSpacing.md),
              HnSegmentedTabs<int>(options: _tabs, selected: _tab, onChanged: (index) => setState(() => _tab = index)),
              const SizedBox(height: AppSpacing.sm),
              if (_tab == 0) ...[
                const AppSectionHeader(title: 'Minh họa 3D Glass & Lockup (10 PNG)', topPadding: AppSpacing.xs),
                const BrandKitAssetGrid(entries: _standaloneEntries, columns: 2, imageHeight: 84, aspectRatio: 1.02),
                const AppSectionHeader(title: 'Bộ Logo & Kích cỡ (19 PNG)', topPadding: AppSpacing.md),
                const BrandKitAssetGrid(entries: _logoCoreEntries, columns: 3, imageHeight: 56, aspectRatio: 0.9),
              ] else if (_tab == 1) ...[
                const AppSectionHeader(title: 'Tư thế & Định dạng cốt lõi (8 PNG)', topPadding: AppSpacing.xs),
                const BrandKitAssetGrid(entries: _mascotPoseEntries, columns: 3),
                const AppSectionHeader(title: 'Biểu cảm linh vật (9 PNG)', topPadding: AppSpacing.md),
                const BrandKitAssetGrid(entries: _mascotExpressionEntries, columns: 3),
                const AppSectionHeader(title: 'Trạng thái & Logo 2D (12 PNG)', topPadding: AppSpacing.md),
                const BrandKitAssetGrid(entries: _mascotStateEntries, columns: 3),
              ] else if (_tab == 2) ...[
                const AppSectionHeader(title: 'Icon Module ứng dụng (14 PNG)', topPadding: AppSpacing.xs),
                const BrandKitAssetGrid(entries: _moduleEntries, columns: 3, imageHeight: 52),
                const AppSectionHeader(title: 'Sticker đồ họa trang trí (8 PNG)', topPadding: AppSpacing.md),
                const BrandKitAssetGrid(entries: _stickerEntries, columns: 4, imageHeight: 46, aspectRatio: 0.86),
              ] else ...[
                const BrandKitPatternsAndBackgrounds(),
                const BrandKitColorAndShapes(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
