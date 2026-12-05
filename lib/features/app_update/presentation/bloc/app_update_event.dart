part of 'app_update_bloc.dart';

sealed class AppUpdateEvent extends Equatable {
  const AppUpdateEvent();

  @override
  List<Object?> get props => [];
}

/// Kiểm tra phiên bản mới tự động ở nền (giới hạn tần suất 6 giờ, im lặng khi lỗi mạng).
final class AppUpdateAutoCheckRequested extends AppUpdateEvent {
  const AppUpdateAutoCheckRequested();
}

/// Kiểm tra phiên bản mới thủ công do người dùng chủ động bấm tại màn Tài khoản/Menu.
final class AppUpdateManualCheckRequested extends AppUpdateEvent {
  const AppUpdateManualCheckRequested();
}

/// Ghi nhận người dùng chọn "Để sau" cho một phiên bản cụ thể để không tự bật lại hộp thoại.
final class AppUpdateDismissed extends AppUpdateEvent {
  const AppUpdateDismissed(this.version);

  final String version;

  @override
  List<Object?> get props => [version];
}
