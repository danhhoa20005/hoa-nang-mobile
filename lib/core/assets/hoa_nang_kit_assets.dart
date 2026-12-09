import 'app_assets.dart';

/// Danh mục tập trung toàn bộ **106 tệp PNG** và ảnh nền raster trích xuất từ `Hoa_Nang_App_Asset_Kit` + bộ 45 icon Duotone 2D.
///
/// NOTE: Thuần hằng số đường dẫn (không import Flutter) để bảo toàn Clean Architecture và
/// dùng chung cho mọi màn hình, bộ sưu tập nhận diện và kiểm thử nạp tài nguyên.
abstract final class HoaNangKitAssets {
  // ── 01. Bộ Logo & Brand Lockups PNG (19 PNG) ───────────────────────────────────────────
  static const String appIconFullBleed = 'assets/kit/logos/app_icon_full_bleed_512.png';
  static const String appIconRounded = 'assets/kit/logos/app_icon_rounded_512.png';
  static const String mascotGlass = 'assets/kit/logos/mascot_glass_512.png';
  static const String mascotFlat = 'assets/kit/logos/mascot_flat_512.png';
  static const String mascotMonoGreen = 'assets/kit/logos/mascot_mono_green_512.png';
  static const String mascotMonoWhite = 'assets/kit/logos/mascot_mono_white_512.png';
  static const String mascotMonoBlack = 'assets/kit/logos/mascot_mono_black_512.png';
  static const String logoHorizontalLight = 'assets/kit/logos/logo_horizontal_light.png';
  static const String logoHorizontalDark = 'assets/kit/logos/logo_horizontal_dark.png';
  static const String logoHorizontalMonoBlack = 'assets/kit/logos/logo_horizontal_mono_black.png';
  static const String logoHorizontalMonoWhite = 'assets/kit/logos/logo_horizontal_mono_white.png';
  static const String logoVerticalLight = 'assets/kit/logos/logo_vertical_light.png';
  static const String logoVerticalDark = 'assets/kit/logos/logo_vertical_dark.png';
  static const String logoVerticalMonoBlack = 'assets/kit/logos/logo_vertical_mono_black.png';
  static const String logoVerticalMonoWhite = 'assets/kit/logos/logo_vertical_mono_white.png';
  static const String logoWordmarkLight = 'assets/kit/logos/logo_wordmark_light.png';
  static const String logoWordmarkDark = 'assets/kit/logos/logo_wordmark_dark.png';
  static const String logoWordmarkMonoBlack = 'assets/kit/logos/logo_wordmark_mono_black.png';
  static const String logoWordmarkMonoWhite = 'assets/kit/logos/logo_wordmark_mono_white.png';

  // ── 02. Minh họa 3D Glass & Reference PNG độ phân giải cao (10 PNG) ───────────────────
  static const String glassFullBody = 'assets/kit/illustrations/glass_full_body.png';
  static const String glassBadge = 'assets/kit/illustrations/glass_badge.png';
  static const String glassAppIconTransparent = 'assets/kit/illustrations/glass_app_icon_transparent.png';
  static const String glassAppIconLight = 'assets/kit/illustrations/glass_app_icon_light.png';
  static const String glassHorizontal = 'assets/kit/illustrations/glass_horizontal.png';
  static const String glassVertical = 'assets/kit/illustrations/glass_vertical.png';
  static const String flatChubbyRef = 'assets/kit/illustrations/flat_chubby_reference.png';
  static const String flatFaceRef = 'assets/kit/illustrations/flat_face_reference.png';
  static const String flatFullBodyRef = 'assets/kit/illustrations/flat_full_body_reference.png';
  static const String flatHalfBodyRef = 'assets/kit/illustrations/flat_half_body_reference.png';

  // ── 03. Hệ linh vật Mầm Non 2D PNG trong suốt (29 PNG) ────────────────────────────────
  static const String mascotFace = 'assets/kit/mascot/face.png';
  static const String mascotHalfBody = 'assets/kit/mascot/half_body.png';
  static const String mascotFullBody = 'assets/kit/mascot/full_body.png';
  static const String mascotWave = 'assets/kit/mascot/wave.png';
  static const String mascotReading = 'assets/kit/mascot/reading.png';
  static const String mascotCelebrate = 'assets/kit/mascot/celebrate.png';
  static const String mascotHoldingHeart = 'assets/kit/mascot/holding_heart.png';
  static const String mascotSearching = 'assets/kit/mascot/searching.png';
  static const String expHappy = 'assets/kit/mascot/expression_happy.png';
  static const String expExcited = 'assets/kit/mascot/expression_excited.png';
  static const String expCurious = 'assets/kit/mascot/expression_curious.png';
  static const String expSleep = 'assets/kit/mascot/expression_sleep.png';
  static const String expProud = 'assets/kit/mascot/expression_proud.png';
  static const String expShy = 'assets/kit/mascot/expression_shy.png';
  static const String expLove = 'assets/kit/mascot/expression_love.png';
  static const String expSad = 'assets/kit/mascot/expression_sad.png';
  static const String expWink = 'assets/kit/mascot/expression_wink.png';
  static const String stateEmpty = 'assets/kit/mascot/state_empty.png';
  static const String stateError = 'assets/kit/mascot/state_error.png';
  static const String stateLoading = 'assets/kit/mascot/state_loading.png';
  static const String stateNoResults = 'assets/kit/mascot/state_no_results.png';
  static const String stateOffline = 'assets/kit/mascot/state_offline.png';
  static const String stateSuccess = 'assets/kit/mascot/state_success.png';
  static const String logoSquircle = 'assets/kit/mascot/logo_squircle.png';
  static const String logoRoundLight = 'assets/kit/mascot/logo_round_light.png';
  static const String logoRoundDark = 'assets/kit/mascot/logo_round_dark.png';
  static const String logoSquare = 'assets/kit/mascot/logo_square.png';
  static const String logoMonoGreen2d = 'assets/kit/mascot/logo_monochrome_green.png';
  static const String logoMonoNavy2d = 'assets/kit/mascot/logo_monochrome_navy.png';

  // ── 04. Bộ 45 Icon Module & Sticker Đồ họa 2D Phẳng PNG (37 Module + 8 Sticker) ────────
  static const String moduleAllergyAlert = 'assets/kit/graphics/module_allergy_alert.png';
  static const String moduleAnalytics = 'assets/kit/graphics/module_analytics.png';
  static const String moduleAnnouncements = 'assets/kit/graphics/module_announcements.png';
  static const String moduleAppUpdate = 'assets/kit/graphics/module_app_update.png';
  static const String moduleAttendance = 'assets/kit/graphics/module_attendance.png';
  static const String moduleCalendar = 'assets/kit/graphics/module_calendar.png';
  static const String moduleCareHistory = 'assets/kit/graphics/module_care_history.png';
  static const String moduleDevicesLogout = 'assets/kit/graphics/module_devices_logout.png';
  static const String moduleDiagnostics = 'assets/kit/graphics/module_diagnostics.png';
  static const String moduleFeedback = 'assets/kit/graphics/module_feedback.png';
  static const String moduleFees = 'assets/kit/graphics/module_fees.png';
  static const String moduleGallery = 'assets/kit/graphics/module_gallery.png';
  static const String moduleGateSecurity = 'assets/kit/graphics/module_gate_security.png';
  static const String moduleGrowth = 'assets/kit/graphics/module_growth.png';
  static const String moduleHaptics = 'assets/kit/graphics/module_haptics.png';
  static const String moduleHealth = 'assets/kit/graphics/module_health.png';
  static const String moduleHome = 'assets/kit/graphics/module_home.png';
  static const String moduleInternalNews = 'assets/kit/graphics/module_internal_news.png';
  static const String moduleLanguage = 'assets/kit/graphics/module_language.png';
  static const String moduleLearning = 'assets/kit/graphics/module_learning.png';
  static const String moduleLeave = 'assets/kit/graphics/module_leave.png';
  static const String moduleMeal = 'assets/kit/graphics/module_meal.png';
  static const String moduleMessages = 'assets/kit/graphics/module_messages.png';
  static const String moduleNotifications = 'assets/kit/graphics/module_notifications.png';
  static const String modulePayroll = 'assets/kit/graphics/module_payroll.png';
  static const String modulePickup = 'assets/kit/graphics/module_pickup.png';
  static const String modulePrivacyLegal = 'assets/kit/graphics/module_privacy_legal.png';
  static const String moduleProfile = 'assets/kit/graphics/module_profile.png';
  static const String moduleProfileEdit = 'assets/kit/graphics/module_profile_edit.png';
  static const String moduleSchool = 'assets/kit/graphics/module_school.png';
  static const String moduleSettings = 'assets/kit/graphics/module_settings.png';
  static const String moduleStaffLeave = 'assets/kit/graphics/module_staff_leave.png';
  static const String moduleSupport = 'assets/kit/graphics/module_support.png';
  static const String moduleTasks = 'assets/kit/graphics/module_tasks.png';
  static const String moduleTextSize = 'assets/kit/graphics/module_text_size.png';
  static const String moduleTimekeeping = 'assets/kit/graphics/module_timekeeping.png';
  static const String moduleTimesheets = 'assets/kit/graphics/module_timesheets.png';
  static const String stickerBook = 'assets/kit/graphics/book.png';
  static const String stickerCloud = 'assets/kit/graphics/cloud.png';
  static const String stickerFlower = 'assets/kit/graphics/flower.png';
  static const String stickerHeart = 'assets/kit/graphics/heart.png';
  static const String stickerHills = 'assets/kit/graphics/hills.png';
  static const String stickerLeafPair = 'assets/kit/graphics/leaf_pair.png';
  static const String stickerStar = 'assets/kit/graphics/star.png';
  static const String stickerSun = 'assets/kit/graphics/sun.png';

  // ── 05. Pattern Seamless PNG (3 PNG) ──────────────────────────────────────────────────
  static const String patternSprout = 'assets/kit/patterns/sprout_tile_512.png';
  static const String patternFlower = 'assets/kit/patterns/flower_tile_512.png';
  static const String patternCloud = 'assets/kit/patterns/cloud_tile_512.png';

  // ── 06. Ảnh nền ứng dụng WebP ─────────────────────────────────────────────────────────
  static const String bgLightCartoon = 'assets/backgrounds/light_cartoon_1080x2400.webp';
  static const String bgDarkCartoon = 'assets/backgrounds/dark_cartoon_1080x2400.webp';
  static const String bgLightSoft = 'assets/backgrounds/light_soft_1080x2400.webp';
  static const String bgDarkSoft = 'assets/backgrounds/dark_soft_1080x2400.webp';

  /// Ánh xạ 1:1 từ 25 đường dẫn SVG kế thừa trong [AppAssets] sang bộ PNG 2D chính thức.
  static const Map<String, String> svgToPng = <String, String>{
    AppAssets.avatarPlaceholder: logoRoundLight,
    AppAssets.careActivity: moduleLearning,
    AppAssets.careHealth: moduleHealth,
    AppAssets.careMeal: moduleMeal,
    AppAssets.careSleep: expSleep,
    AppAssets.featureAnnouncements: moduleAnnouncements,
    AppAssets.featureAttendance: moduleAttendance,
    AppAssets.featureDailyCare: moduleCareHistory,
    AppAssets.featureFeedback: moduleFeedback,
    AppAssets.featureHealth: moduleHealth,
    AppAssets.featureLeave: moduleLeave,
    AppAssets.featureNutrition: moduleMeal,
    AppAssets.featurePickup: modulePickup,
    AppAssets.featureStaffTimekeeping: moduleTimekeeping,
    AppAssets.featureTuition: moduleFees,
    AppAssets.illustrationEmptyCare: mascotReading,
    AppAssets.illustrationEmptyChat: stateEmpty,
    AppAssets.illustrationError: stateError,
    AppAssets.illustrationOffline: stateOffline,
    AppAssets.illustrationSchool: moduleSchool,
    AppAssets.mascotCalendar: mascotCelebrate,
    AppAssets.mascotPrivacy: modulePrivacyLegal,
    AppAssets.mascotSleep: expSleep,
    AppAssets.mascotSun: mascotFullBody,
    AppAssets.mascotWave: mascotWave,
  };

  /// Trả về đường dẫn PNG tương ứng cho [asset] (hoặc giữ nguyên nếu đã là PNG/WebP).
  static String resolvePng(String asset) => svgToPng[asset] ?? asset;

  /// Danh sách toàn bộ 106 tệp PNG (gồm trọn bộ 45 icon & sticker 2D đồng bộ) dùng cho kiểm thử nạp gói.
  static const List<String> allPngAssets = <String>[
    // 19 Logos
    appIconFullBleed,
    appIconRounded,
    mascotGlass,
    mascotFlat,
    mascotMonoGreen,
    mascotMonoWhite,
    mascotMonoBlack,
    logoHorizontalLight,
    logoHorizontalDark,
    logoHorizontalMonoBlack,
    logoHorizontalMonoWhite,
    logoVerticalLight,
    logoVerticalDark,
    logoVerticalMonoBlack,
    logoVerticalMonoWhite,
    logoWordmarkLight,
    logoWordmarkDark,
    logoWordmarkMonoBlack,
    logoWordmarkMonoWhite,
    // 10 Standalone Illustrations
    glassFullBody,
    glassBadge,
    glassAppIconTransparent,
    glassAppIconLight,
    glassHorizontal,
    glassVertical,
    flatChubbyRef,
    flatFaceRef,
    flatFullBodyRef,
    flatHalfBodyRef,
    // 29 Editable 2D Mascots
    mascotFace,
    mascotHalfBody,
    mascotFullBody,
    mascotWave,
    mascotReading,
    mascotCelebrate,
    mascotHoldingHeart,
    mascotSearching,
    expHappy,
    expExcited,
    expCurious,
    expSleep,
    expProud,
    expShy,
    expLove,
    expSad,
    expWink,
    stateEmpty,
    stateError,
    stateLoading,
    stateNoResults,
    stateOffline,
    stateSuccess,
    logoSquircle,
    logoRoundLight,
    logoRoundDark,
    logoSquare,
    logoMonoGreen2d,
    logoMonoNavy2d,
    // 45 Unified 2D Module Icons & Stickers
    moduleAllergyAlert,
    moduleAnalytics,
    moduleAnnouncements,
    moduleAppUpdate,
    moduleAttendance,
    moduleCalendar,
    moduleCareHistory,
    moduleDevicesLogout,
    moduleDiagnostics,
    moduleFeedback,
    moduleFees,
    moduleGallery,
    moduleGateSecurity,
    moduleGrowth,
    moduleHaptics,
    moduleHealth,
    moduleHome,
    moduleInternalNews,
    moduleLanguage,
    moduleLearning,
    moduleLeave,
    moduleMeal,
    moduleMessages,
    moduleNotifications,
    modulePayroll,
    modulePickup,
    modulePrivacyLegal,
    moduleProfile,
    moduleProfileEdit,
    moduleSchool,
    moduleSettings,
    moduleStaffLeave,
    moduleSupport,
    moduleTasks,
    moduleTextSize,
    moduleTimekeeping,
    moduleTimesheets,
    stickerBook,
    stickerCloud,
    stickerFlower,
    stickerHeart,
    stickerHills,
    stickerLeafPair,
    stickerStar,
    stickerSun,
    // 3 Seamless Patterns
    patternSprout,
    patternFlower,
    patternCloud,
  ];
}
