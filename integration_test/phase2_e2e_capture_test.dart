import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:school_mobile/app/app.dart';
import 'package:school_mobile/app/config/app_config.dart';
import 'package:school_mobile/app/di/injector.dart';
import 'package:school_mobile/core/network/network_info.dart';
import 'package:school_mobile/core/storage/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _AlwaysOnline implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onStatusChanged => Stream.value(true);
}

/// Interceptor nhẹ đếm chính xác số request HTTP theo endpoint (không lưu PII/token)
/// để chứng minh không phát sinh request trùng khi rebuild UI (tiêu chí H1/H2).
class _RequestTraceInterceptor extends Interceptor {
  final List<String> entries = [];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    entries.add('${options.method} ${options.path}');
    handler.next(options);
  }

  Map<String, int> counts() {
    final map = <String, int>{};
    for (final e in entries) {
      map[e] = (map[e] ?? 0) + 1;
    }
    return map;
  }

  void clear() => entries.clear();
}

const _liveUrl = String.fromEnvironment('LIVE_API_URL', defaultValue: 'http://127.0.0.1:5055/api/v1');
const _capturePrefix = String.fromEnvironment('SCREENSHOT_PREFIX');
const _runPerfBench = bool.fromEnvironment('RUN_PERF_BENCH');
const _pass = String.fromEnvironment('TEST_PASS', defaultValue: '123456');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Phase 2 E2E thật trên backend: Phụ huynh + Giáo viên + Chụp ảnh + Đo hiệu năng', (tester) async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
    SharedPreferences.setMockInitialValues(const {});
    await sl.reset();

    await configureDependencies(
      AppConfig.parse(env: 'dev', baseUrl: _liveUrl),
      tokenStorage: InMemoryTokenStorage(),
      networkInfo: _AlwaysOnline(),
    );

    final trace = _RequestTraceInterceptor();
    sl<Dio>().interceptors.add(trace);

    final report = <String, Object?>{
      'liveUrl': _liveUrl,
      'platform': Platform.operatingSystem,
      'screenshotPrefix': _capturePrefix,
      'runPerfBench': _runPerfBench,
    };

    final firstFrameWatch = Stopwatch()..start();
    var firstFrameRecorded = false;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!firstFrameRecorded) {
        firstFrameRecorded = true;
        firstFrameWatch.stop();
        report['firstFrameRasterizedMs'] = double.parse(
          (firstFrameWatch.elapsedMicroseconds / 1000.0).toStringAsFixed(2),
        );
      }
    });

    var convertedSurface = false;
    Future<void> snap(String suffix) async {
      if (_capturePrefix.isEmpty) return;
      if (Platform.isAndroid && !convertedSurface) {
        await binding.convertFlutterSurfaceToImage();
        convertedSurface = true;
      }
      await tester.pumpAndSettle();
      await binding.takeScreenshot('${_capturePrefix}_$suffix');
    }

    Future<void> settleSafe({int maxPumps = 40}) async {
      for (var i = 0; i < maxPumps; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        if (!tester.binding.hasScheduledFrame) break;
      }
      try {
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 6),
        );
      } on FlutterError {
        // NOTE: bỏ qua trường hợp có vòng xoay hoặc hiệu ứng liên tục ngắn; chờ thêm 1 nhịp ổn định.
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    Future<void> waitForFinder(Finder finder, {Duration timeout = const Duration(seconds: 12)}) async {
      final deadline = DateTime.now().add(timeout);
      while (DateTime.now().isBefore(deadline)) {
        await tester.pump(const Duration(milliseconds: 150));
        if (finder.evaluate().isNotEmpty) return;
      }
    }

    Future<void> fillTextField(int index, String value) async {
      final finder = find.byType(TextField).at(index);
      await tester.enterText(finder, value);
      final field = tester.widget<TextField>(finder);
      if (field.controller != null && field.controller!.text != value) {
        // NOTE: trong chế độ --profile AOT, TestTextInput bị tắt nên cập nhật trực tiếp controller.
        field.controller!.text = value;
      }
      await tester.pump(const Duration(milliseconds: 100));
    }

    Future<void> login(String username) async {
      await waitForFinder(find.text('Tên đăng nhập'));
      expect(find.text('Tên đăng nhập'), findsOneWidget);
      await fillTextField(0, username);
      await fillTextField(1, _pass);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 350));
      final btn = find.widgetWithText(FilledButton, 'Đăng nhập');
      await tester.ensureVisible(btn);
      await tester.tap(btn);
      await settleSafe();
    }

    Future<void> tapBack() async {
      final backBtn = find.byType(BackButton);
      if (backBtn.evaluate().isNotEmpty) {
        await tester.tap(backBtn.first);
      } else {
        await tester.pageBack();
      }
      await settleSafe();
    }

    Future<void> tapScrollableItem(String label) async {
      await tester.scrollUntilVisible(find.text(label), 180, scrollable: find.byType(Scrollable).first);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.ensureVisible(find.text(label).first);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tap(find.text(label).first);
      await settleSafe();
    }

    Future<void> tapNavTab(String tabLabel) async {
      final navTab = find.descendant(of: find.byType(NavigationBar), matching: find.text(tabLabel));
      await tester.tap(navTab.evaluate().isNotEmpty ? navTab.first : find.text(tabLabel).last);
      await settleSafe();
    }

    Future<void> logoutFromAccountTab(String tabLabel) async {
      await tapNavTab(tabLabel);
      await tapScrollableItem('Đăng xuất');
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Đăng xuất')),
      );
      await settleSafe();
      await waitForFinder(find.text('Tên đăng nhập'));
    }

    await tester.pumpWidget(const SchoolApp());
    await settleSafe();
    await waitForFinder(find.text('Tên đăng nhập'));
    await snap('01_login_light');

    // === 1. PHỤ HUYNH (KINDEXA-A, 2 con thật trên backend) ===
    trace.clear();
    await login('parent');
    await waitForFinder(find.textContaining('Gia Hân'));
    await settleSafe();
    if (find.textContaining('Gia Hân').evaluate().isEmpty) {
      final visibleTexts = find
          .byType(Text)
          .evaluate()
          .map((e) => (e.widget as Text).data ?? (e.widget as Text).textSpan?.toPlainText() ?? '')
          .where((s) => s.isNotEmpty)
          .toList();
      fail('Không thấy Gia Hân sau login. Requests=${trace.entries} | VisibleTexts=$visibleTexts');
    }
    expect(find.textContaining('Gia Hân'), findsWidgets);
    report['parentHomeRequests'] = trace.counts();
    await snap('02_parent_home_light');
    // Cuộn xuống chụp phần Thông báo + Thực đơn + Học phí + Banner Kindexa cuối trang.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -480));
    await settleSafe();
    await snap('02b_parent_home_bottom_light');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 480));
    await settleSafe();

    // Kiểm tra các tab chính phụ huynh: Sổ bé, Đón trẻ, Tài khoản.
    await tapNavTab('Sổ bé');
    await snap('03_parent_care_light');

    await tapNavTab('Đón trẻ');
    await snap('04_parent_pickup_light');

    await tapNavTab('Tài khoản');

    // Mở Học phí từ Tài khoản để xác nhận hiển thị số liệu partial/overdue thật (PAR-04).
    await tapScrollableItem('Học phí');
    await waitForFinder(find.textContaining('10-2026'));
    await snap('05_parent_tuition_light');
    await tapBack();

    // Mở Hồ sơ cá nhân (GET /auth/me/profile trên Khoa) từ Tài khoản.
    await tapScrollableItem('Hồ sơ cá nhân');
    await waitForFinder(find.text('Chỉnh sửa hồ sơ'));
    await snap('05b_parent_personal_profile_light');
    await tapBack();

    // Chuyển Dark Mode và chụp màn Parent Home Dark để kiểm tra tương phản trực quan (F4/P2-26).
    await tapScrollableItem('Giao diện');
    await tester.tap(find.text('Tối'));
    await settleSafe();
    await tapNavTab('Trang chủ');
    await snap('06_parent_home_dark');

    // Chuyển lại Sáng trước khi đăng xuất.
    await tapNavTab('Tài khoản');
    await tapScrollableItem('Giao diện');
    await tester.tap(find.text('Sáng'));
    await settleSafe();

    await logoutFromAccountTab('Tài khoản');

    // === 2. GIÁO VIÊN (KINDEXA-A, 2 lớp thật trên backend: Lớp Lá 1 + Lớp Mầm 1) ===
    trace.clear();
    await login('teacher');
    await waitForFinder(find.textContaining('Lớp '));
    await settleSafe();
    expect(find.textContaining('Lớp '), findsWidgets);
    // Nếu mặc định chọn Lớp Lá 1, chuyển sang Lớp Mầm 1 qua ClassSwitcher (kiểm chứng TCH-01).
    if (find.text('Lớp Mầm 1').evaluate().isEmpty && find.textContaining('Lớp Lá 1').evaluate().isNotEmpty) {
      await tester.tap(find.textContaining('Lớp Lá 1').first);
      await settleSafe();
      await waitForFinder(find.text('Lớp Mầm 1'));
      await tester.tap(find.text('Lớp Mầm 1').last);
      await settleSafe();
    }
    expect(find.text('Lớp Mầm 1'), findsWidgets);
    report['teacherHomeRequests'] = trace.counts();
    await snap('07_teacher_home_light');

    // Tab Lớp học -> thấy danh sách học sinh thật của Lớp Mầm 1.
    await tapNavTab('Lớp học');
    await waitForFinder(find.textContaining('Gia Hân'));
    expect(find.textContaining('Gia Hân'), findsWidgets);
    await snap('08_teacher_class_light');

    // Quay về Hôm nay -> mở Điểm danh -> chụp ảnh -> quay lại.
    await tapNavTab('Hôm nay');
    if (find.text('Điểm danh').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Điểm danh').first);
      await tester.tap(find.text('Điểm danh').first);
      await settleSafe();
      await snap('09_teacher_attendance_light');
      await tapBack();
    }

    // Mở Thực đơn (có thẻ Nhận suất ăn P1-06 của giáo viên).
    if (find.text('Thực đơn').evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text('Thực đơn').first);
      await tester.tap(find.text('Thực đơn').first);
      await settleSafe();
      await snap('10_teacher_menu_serving_light');
      await tapBack();
    }

    // Mở Bàn giao trả trẻ (kiểm chứng roster + nút OTP đón hộ mới trên Khoa).
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 400));
    await settleSafe();
    if (find.text('Đón trả').evaluate().isNotEmpty) {
      await tester.tap(find.text('Đón trả').first);
      await settleSafe();
      await waitForFinder(find.byIcon(Icons.pin_outlined));
      await snap('11_teacher_pickups_light');
      if (find.byIcon(Icons.pin_outlined).evaluate().isNotEmpty) {
        await tester.tap(find.byIcon(Icons.pin_outlined).first);
        await settleSafe();
        await snap('11b_teacher_pickup_otp_sheet_light');
        await tester.tapAt(const Offset(20, 40));
        await settleSafe();
      }
      await tapBack();
    }

    // Mở Hồ sơ cá nhân & Phiếu lương (che thông tin nhạy cảm mặc định trên Khoa).
    await tapNavTab('Cá nhân');
    await tapScrollableItem('Hồ sơ cá nhân');
    await waitForFinder(find.text('Chỉnh sửa hồ sơ'));
    await snap('12_teacher_personal_profile_light');
    await tapBack();
    await tapNavTab('Hôm nay');

    // === 3. ĐO HIỆU NĂNG THỰC TẾ TRONG CHẾ ĐỘ --profile (H1, H2) ===
    if (_runPerfBench) {
      final traces = <Map<String, Object?>>[];
      for (var run = 1; run <= 3; run++) {
        final uiUs = <int>[];
        final rasterUs = <int>[];
        void onTimings(List<FrameTiming> list) {
          for (final t in list) {
            uiUs.add(t.buildDuration.inMicroseconds);
            rasterUs.add(t.rasterDuration.inMicroseconds);
          }
        }

        SchedulerBinding.instance.addTimingsCallback(onTimings);
        for (final tab in const ['Lớp học', 'Chăm sóc', 'Tin nhắn', 'Menu', 'Hôm nay']) {
          if (find.text(tab).evaluate().isNotEmpty) {
            await tester.tap(find.text(tab).last);
            await settleSafe(maxPumps: 25);
          }
        }
        // Cuộn danh sách trên Hôm nay để tạo workload render thực.
        final scrollables = find.byType(Scrollable);
        if (scrollables.evaluate().isNotEmpty) {
          await tester.fling(scrollables.first, const Offset(0, -450), 1200);
          await settleSafe(maxPumps: 25);
          await tester.fling(scrollables.first, const Offset(0, 450), 1200);
          await settleSafe(maxPumps: 25);
        }
        SchedulerBinding.instance.removeTimingsCallback(onTimings);
        traces.add(_summarizeTimings(run, uiUs, rasterUs));
      }
      report['frameTraces'] = traces;

      // H2: 20 vòng điều hướng tab để đo ổn định RAM (RSS byte trước/sau).
      final rssStartBytes = ProcessInfo.currentRss;
      final rssSamplesMb = <double>[rssStartBytes / (1024 * 1024)];
      for (var loop = 1; loop <= 20; loop++) {
        for (final tab in const ['Lớp học', 'Sổ lớp', 'Hôm nay']) {
          if (find.text(tab).evaluate().isNotEmpty) {
            await tester.tap(find.text(tab).last);
            await tester.pump(const Duration(milliseconds: 120));
          }
        }
        if (loop % 5 == 0) {
          await settleSafe(maxPumps: 15);
          rssSamplesMb.add(double.parse((ProcessInfo.currentRss / (1024 * 1024)).toStringAsFixed(2)));
        }
      }
      report['memoryLoops20'] = {
        'rssStartMb': double.parse((rssStartBytes / (1024 * 1024)).toStringAsFixed(2)),
        'rssEndMb': double.parse((ProcessInfo.currentRss / (1024 * 1024)).toStringAsFixed(2)),
        'rssSamplesEvery5LoopsMb': rssSamplesMb,
        'maxRssMb': double.parse((ProcessInfo.maxRss / (1024 * 1024)).toStringAsFixed(2)),
      };
    }

    await logoutFromAccountTab('Cá nhân');
    // NOTE: giữ nguyên key 'screenshots' đã được binding.takeScreenshot() ghi vào reportData.
    (binding.reportData ??= <String, dynamic>{}).addAll(report);
  });
}

Map<String, Object?> _summarizeTimings(int run, List<int> uiUs, List<int> rasterUs) {
  double percentile(List<int> raw, double p) {
    if (raw.isEmpty) return 0;
    final sorted = [...raw]..sort();
    final idx = ((sorted.length - 1) * p).round().clamp(0, sorted.length - 1);
    return double.parse((sorted[idx] / 1000.0).toStringAsFixed(2));
  }

  const budget60HzUs = 16667; // 60 Hz = 16.67 ms
  const budget120HzUs = 8333; // 120 Hz = 8.33 ms
  final total = uiUs.length;
  final uiJank60 = uiUs.where((v) => v > budget60HzUs).length;
  final rasterJank60 = rasterUs.where((v) => v > budget60HzUs).length;
  final combinedJank60 = [
    for (var i = 0; i < total; i++)
      if (uiUs[i] > budget60HzUs || (i < rasterUs.length && rasterUs[i] > budget60HzUs)) 1,
  ].length;
  final uiJank120 = uiUs.where((v) => v > budget120HzUs).length;
  final rasterJank120 = rasterUs.where((v) => v > budget120HzUs).length;
  final combinedJank120 = [
    for (var i = 0; i < total; i++)
      if (uiUs[i] > budget120HzUs || (i < rasterUs.length && rasterUs[i] > budget120HzUs)) 1,
  ].length;
  final jankPct60 = total == 0 ? 0.0 : double.parse((combinedJank60 * 100.0 / total).toStringAsFixed(2));
  final jankPct120 = total == 0 ? 0.0 : double.parse((combinedJank120 * 100.0 / total).toStringAsFixed(2));
  return {
    'trace': run,
    'frameCount': total,
    'budget60HzMs': 16.67,
    'budget120HzMs': 8.33,
    'uiP50Ms': percentile(uiUs, 0.50),
    'uiP95Ms': percentile(uiUs, 0.95),
    'rasterP50Ms': percentile(rasterUs, 0.50),
    'rasterP95Ms': percentile(rasterUs, 0.95),
    'uiJankFrames': uiJank60,
    'rasterJankFrames': rasterJank60,
    'jankPercent': jankPct60,
    'uiJankFrames60Hz': uiJank60,
    'rasterJankFrames60Hz': rasterJank60,
    'jankPercent60Hz': jankPct60,
    'uiJankFrames120Hz': uiJank120,
    'rasterJankFrames120Hz': rasterJank120,
    'jankPercent120Hz': jankPct120,
  };
}
