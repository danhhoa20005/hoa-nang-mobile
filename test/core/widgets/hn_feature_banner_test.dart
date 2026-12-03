import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/app/theme/app_theme.dart';
import 'package:school_mobile/core/assets/hoa_nang_kit_assets.dart';
import 'package:school_mobile/core/widgets/hn_feature_banner.dart';

void main() {
  testWidgets('HnFeatureBanner hiển thị tiêu đề, phụ đề và linh vật ở màn hình chuẩn Light/Dark', (tester) async {
    for (final brightness in Brightness.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(RoleTheme.parent, brightness),
          home: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 390,
                child: HnFeatureBanner(
                  title: 'Nhật ký mỗi ngày của bé',
                  subtitle: 'Theo dõi ăn, ngủ, sức khỏe và hoạt động lớp',
                  iconAsset: HoaNangKitAssets.stickerBook,
                  mascotAsset: HoaNangKitAssets.mascotReading,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nhật ký mỗi ngày của bé'), findsOneWidget);
      expect(find.text('Theo dõi ăn, ngủ, sức khỏe và hoạt động lớp'), findsOneWidget);
      expect(find.byType(Image), findsNWidgets(3)); // stickerHills + iconAsset + mascotAsset
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'HnFeatureBanner tự ẩn linh vật để chống tràn ở 320dp + 200% font scale và chạy an toàn không ThemeExtension',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: Size(320, 640), textScaler: TextScaler.linear(2.0)),
            child: Scaffold(
              body: HnFeatureBanner(
                title: 'Bảng tin trường học',
                subtitle: 'Cập nhật tức thì lịch đón, sức khỏe và hoạt động mới',
                iconAsset: HoaNangKitAssets.moduleNotifications,
                mascotAsset: HoaNangKitAssets.expExcited,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bảng tin trường học'), findsOneWidget);
      // Khi hẹp < 340dp hoặc phóng chữ >= 1.55x, linh vật bên phải được ẩn đi (chỉ còn stickerHills + iconAsset).
      expect(find.byType(Image), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
}
