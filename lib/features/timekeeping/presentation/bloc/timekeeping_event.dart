import 'package:equatable/equatable.dart';

/// Tập hợp sự kiện của [TimekeepingBloc] quản lý chấm công nhân sự nội bộ (`P2-02`).
sealed class TimekeepingEvent extends Equatable {
  const TimekeepingEvent();

  @override
  List<Object?> get props => const [];
}

/// Sự kiện tải lịch sử chấm công và danh sách đơn điều chỉnh của bản thân:
/// - (1) Nguồn kích hoạt: Khởi tạo [StaffTimekeepingPage] hoặc kéo làm mới tại [StaffTimekeepingForm].
/// - (2) Dữ liệu truyền vào: Không có.
/// - (3) Trạng thái/UseCase thực thi: Tăng `requestGeneration`, gọi [GetMyTimekeepingUseCase].
final class MyTimekeepingRequested extends TimekeepingEvent {
  const MyTimekeepingRequested();
}

/// Sự kiện nhân sự bấm chấm công vào ca làm việc hôm nay:
/// - (1) Nguồn kích hoạt: Nút "Chấm công vào ca hôm nay" trên [StaffCheckInCard].
/// - (2) Dữ liệu truyền vào: Ghi chú [note] (tùy chọn).
/// - (3) Trạng thái/UseCase thực thi: Chặn bấm trùng bằng `isSubmitting`, gọi [ManualCheckInUseCase].
final class ManualCheckInSubmitted extends TimekeepingEvent {
  const ManualCheckInSubmitted({this.note = ''});

  final String note;

  @override
  List<Object?> get props => [note];
}

/// Sự kiện chọn ngày công cần xin điều chỉnh trên biểu mẫu chấm công bù:
/// - (1) Nguồn kích hoạt: Nút chọn ngày [AppDateSelectorButton] trong [CreateTimekeepingCorrectionForm].
/// - (2) Dữ liệu truyền vào: Khóa ngày `YYYY-MM-DD` [workDate].
/// - (3) Trạng thái/UseCase thực thi: Cập nhật `selectedWorkDate` trong `TimekeepingState`.
final class CorrectionWorkDateSelected extends TimekeepingEvent {
  const CorrectionWorkDateSelected(this.workDate);

  final String workDate;

  @override
  List<Object?> get props => [workDate];
}

/// Sự kiện gửi đơn chấm công bù / điều chỉnh giờ công:
/// - (1) Nguồn kích hoạt: Nút "Gửi đơn chấm công bù" trên [CreateTimekeepingCorrectionForm].
/// - (2) Dữ liệu truyền vào: Lý do [reason], giờ vào đề xuất [checkInTime], giờ ra đề xuất [checkOutTime].
/// - (3) Trạng thái/UseCase thực thi: Kiểm tra lý do hợp lệ, chặn bấm trùng bằng `isSubmitting`, gọi [CreateTimekeepingCorrectionUseCase].
final class TimekeepingCorrectionSubmitted extends TimekeepingEvent {
  const TimekeepingCorrectionSubmitted({
    required this.reason,
    this.requestedCheckInTime,
    this.requestedCheckOutTime,
  });

  final String reason;
  final String? requestedCheckInTime;
  final String? requestedCheckOutTime;

  @override
  List<Object?> get props => [
    reason,
    requestedCheckInTime,
    requestedCheckOutTime,
  ];
}
