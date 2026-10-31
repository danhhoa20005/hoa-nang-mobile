import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [GuardBloc] điều phối trực cổng Bảo vệ (`P2-01`).
sealed class GuardEvent extends Equatable {
  const GuardEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải tổng quan trực cổng, danh sách khách đang trong trường và sự cố mở:
/// - (1) Nguồn kích hoạt: Khởi tạo [GuardDashboardPage] hoặc kéo làm mới tại [GuardDashboardForm].
/// - (2) Dữ liệu truyền vào: Chuỗi ngày `YYYY-MM-DD` [date] (tùy chọn).
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetGuardDashboardUseCase].
final class GuardDashboardRequested extends GuardEvent {
  const GuardDashboardRequested({this.date});

  final String? date;

  @override
  List<Object?> get props => [date];
}

/// Sự kiện xác nhận khách đã rời khỏi cổng trường:
/// - (1) Nguồn kích hoạt: Nút "Xác nhận rời trường" trên [GuardVisitorCard].
/// - (2) Dữ liệu truyền vào: Mã lượt khách [visitorId].
/// - (3) Trạng thái/UseCase thực thi: Chặn bấm trùng bằng `isSubmitting`, gọi [CheckoutGuardVisitorUseCase].
final class GuardVisitorCheckedOut extends GuardEvent {
  const GuardVisitorCheckedOut(this.visitorId);

  final String visitorId;

  @override
  List<Object?> get props => [visitorId];
}

/// Sự kiện ghi nhận khách mới vào cổng trường:
/// - (1) Nguồn kích hoạt: Nút "Ghi nhận khách vào trường" trên [CreateVisitorForm].
/// - (2) Dữ liệu truyền vào: Họ tên [fullName], mục đích [purpose], người cần gặp [hostName], SĐT [phone], đơn vị [organization], biển số [vehiclePlate].
/// - (3) Trạng thái/UseCase thực thi: Kiểm tra các trường bắt buộc, gọi [CreateGuardVisitorUseCase].
final class GuardVisitorCreated extends GuardEvent {
  const GuardVisitorCreated({
    required this.fullName,
    required this.purpose,
    required this.hostName,
    this.phone = '',
    this.organization = '',
    this.vehiclePlate = '',
  });

  final String fullName;
  final String purpose;
  final String hostName;
  final String phone;
  final String organization;
  final String vehiclePlate;

  @override
  List<Object?> get props => [
    fullName,
    purpose,
    hostName,
    phone,
    organization,
    vehiclePlate,
  ];
}

/// Sự kiện tạo báo cáo sự cố an ninh cổng trường:
/// - (1) Nguồn kích hoạt: Nút "Gửi báo cáo sự cố" trên [CreateIncidentForm].
/// - (2) Dữ liệu truyền vào: Phân loại [category], mức độ [severity], vị trí [location], mô tả [description], xử lý ban đầu [actionTaken].
/// - (3) Trạng thái/UseCase thực thi: Chặn bấm trùng bằng `isSubmitting`, gọi [CreateSecurityIncidentUseCase].
final class GuardIncidentCreated extends GuardEvent {
  const GuardIncidentCreated({
    required this.category,
    required this.severity,
    required this.location,
    required this.description,
    this.actionTaken = '',
  });

  final String category;
  final String severity;
  final String location;
  final String description;
  final String actionTaken;

  @override
  List<Object?> get props => [
    category,
    severity,
    location,
    description,
    actionTaken,
  ];
}
