part of 'app_update_bloc.dart';

/// Sự kiện của [AppUpdateBloc] quản lý vòng đời kiểm tra, tải và cài đặt bản cập nhật.
sealed class AppUpdateEvent {
  const AppUpdateEvent();
}

/// Kiểm tra tự động nhẹ lúc khởi động (tôn trọng throttle 6 giờ & phiên bản đã bỏ qua).
final class AppUpdateStartupChecked extends AppUpdateEvent {
  const AppUpdateStartupChecked();
}

/// Người dùng chủ động bấm "Kiểm tra cập nhật" (bỏ qua throttle & phiên bản đã bỏ qua).
final class AppUpdateManualChecked extends AppUpdateEvent {
  const AppUpdateManualChecked();
}

/// Tải tệp APK từ GitHub Releases (chỉ trên Android) rồi mở trình cài đặt hệ thống.
final class AppUpdateDownloadRequested extends AppUpdateEvent {
  const AppUpdateDownloadRequested();
}

/// Hủy tiến trình tải APK đang chạy.
final class AppUpdateDownloadCancelled extends AppUpdateEvent {
  const AppUpdateDownloadCancelled();
}

/// Cập nhật tiến độ tải nội bộ từ callback của Dio.
final class _AppUpdateDownloadProgressReported extends AppUpdateEvent {
  const _AppUpdateDownloadProgressReported(this.progress);

  final double progress;
}

/// Mở trang GitHub Releases trên trình duyệt hệ thống (iOS hoặc dự phòng Android).
final class AppUpdateOpenReleaseRequested extends AppUpdateEvent {
  const AppUpdateOpenReleaseRequested();
}

/// Người dùng chọn "Bỏ qua bản này" để không hiện lại hộp thoại tự động cho cùng tag.
final class AppUpdateVersionSkipped extends AppUpdateEvent {
  const AppUpdateVersionSkipped();
}
