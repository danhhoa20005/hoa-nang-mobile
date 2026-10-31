import 'package:equatable/equatable.dart';

/// Tập hợp toàn bộ sự kiện của phân hệ Đón trẻ ([PickupBloc]).
///
/// Mọi thao tác trên [PickupListForm] và [CreatePickupForm] đều phát sự kiện
/// kế thừa từ lớp này vào [PickupBloc].
sealed class PickupEvent extends Equatable {
  const PickupEvent();

  @override
  List<Object?> get props => [];
}

/// Sự kiện tải danh sách lịch đón trẻ từ [PickupListPage] hoặc khi làm mới/đổi bộ lọc.
///
/// - **Nguồn kích hoạt**: Khởi tạo [PickupListPage], kéo làm mới trên [PickupListForm] hoặc đổi con/lớp.
/// - **Dữ liệu truyền vào**: [pickupDate] (`YYYY-MM-DD`), [studentId], [classroomId].
/// - **Kết quả**: Tăng `requestGeneration`, xóa dữ liệu cũ nếu đổi phạm vi và gọi [GetPickupRecordsUseCase].
final class PickupRecordsRequested extends PickupEvent {
  const PickupRecordsRequested({
    this.pickupDate,
    this.studentId,
    this.classroomId,
  });

  final String? pickupDate;
  final String? studentId;
  final String? classroomId;

  @override
  List<Object?> get props => [pickupDate, studentId, classroomId];
}

/// Sự kiện khi người dùng chọn người được ủy quyền đón trên [AuthorizedPickerSelector].
///
/// - **Nguồn kích hoạt**: Nhấn chọn một thẻ người đón trên [CreatePickupForm].
/// - **Dữ liệu truyền vào**: [pickerId] là định danh trong `authorizedPickers`.
/// - **Kết quả**: Cập nhật [PickupState.selectedPickerId] và xóa thông báo lỗi cũ.
final class PickupPickerSelected extends PickupEvent {
  const PickupPickerSelected(this.pickerId);

  final String pickerId;

  @override
  List<Object?> get props => [pickerId];
}

/// Sự kiện khi phụ huynh đổi ngày đón trên [CreatePickupForm].
///
/// - **Nguồn kích hoạt**: Chọn ngày từ hộp thoại lịch trên [CreatePickupForm].
/// - **Dữ liệu truyền vào**: [pickupDate] định dạng `YYYY-MM-DD`.
/// - **Kết quả**: Cập nhật [PickupState.pickupDate].
final class PickupDateChanged extends PickupEvent {
  const PickupDateChanged(this.pickupDate);

  final String pickupDate;

  @override
  List<Object?> get props => [pickupDate];
}

/// Sự kiện khi phụ huynh nhập giờ đón dự kiến trên [CreatePickupForm].
///
/// - **Nguồn kích hoạt**: Ô nhập giờ đón dự kiến (`HH:mm`) trên [CreatePickupForm].
/// - **Dữ liệu truyền vào**: [expectedPickupTime] chuỗi giờ người dùng nhập.
/// - **Kết quả**: Cập nhật [PickupState.expectedPickupTime] và xóa thông báo lỗi cũ.
final class PickupExpectedTimeChanged extends PickupEvent {
  const PickupExpectedTimeChanged(this.expectedPickupTime);

  final String expectedPickupTime;

  @override
  List<Object?> get props => [expectedPickupTime];
}

/// Sự kiện khi phụ huynh thay đổi ghi chú dặn dò trên [CreatePickupForm].
///
/// - **Nguồn kích hoạt**: Ô nhập ghi chú trên [CreatePickupForm].
/// - **Dữ liệu truyền vào**: [note] nội dung ghi chú.
/// - **Kết quả**: Cập nhật [PickupState.note].
final class PickupNoteChanged extends PickupEvent {
  const PickupNoteChanged(this.note);

  final String note;

  @override
  List<Object?> get props => [note];
}

/// Sự kiện gửi biểu mẫu tạo lịch đón trẻ mới từ [CreatePickupForm].
///
/// - **Nguồn kích hoạt**: Nhấn nút "Đăng ký lịch đón" trên [CreatePickupForm].
/// - **Dữ liệu truyền vào**: [studentId] mã định danh học sinh cần đón.
/// - **Kết quả**: Kiểm tra người đón và giờ đón (`HH:mm`), gọi [CreatePickupRecordUseCase].
final class PickupCreateSubmitted extends PickupEvent {
  const PickupCreateSubmitted({required this.studentId});

  final String studentId;

  @override
  List<Object?> get props => [studentId];
}

/// Sự kiện phụ huynh yêu cầu hủy lịch đón trẻ đang ở trạng thái `scheduled`.
///
/// - **Nguồn kích hoạt**: Xác nhận hộp thoại hủy lịch đón trên [PickupListForm].
/// - **Dữ liệu truyền vào**: [pickupId] mã bản ghi đón, [reason] lý do hủy.
/// - **Kết quả**: Gọi [CancelPickupRecordUseCase] và cập nhật lại danh sách bản ghi.
final class PickupCancelRequested extends PickupEvent {
  const PickupCancelRequested({required this.pickupId, this.reason = ''});

  final String pickupId;
  final String reason;

  @override
  List<Object?> get props => [pickupId, reason];
}

/// Sự kiện giáo viên xác nhận bàn giao trẻ cho người đón từ [PickupConfirmSheet].
///
/// - **Nguồn kích hoạt**: Nhấn nút xác nhận trong [PickupConfirmSheet].
/// - **Dữ liệu truyền vào**: [pickupId], [confirmationNote], [photoCompared], [vehicleCompared].
/// - **Kết quả**: Gọi [ConfirmPickupRecordUseCase] và cập nhật bản ghi sang `confirmed`.
final class PickupConfirmRequested extends PickupEvent {
  const PickupConfirmRequested({
    required this.pickupId,
    this.confirmationNote = '',
    this.photoCompared = true,
    this.vehicleCompared = true,
  });

  final String pickupId;
  final String confirmationNote;
  final bool photoCompared;
  final bool vehicleCompared;

  @override
  List<Object?> get props => [
    pickupId,
    confirmationNote,
    photoCompared,
    vehicleCompared,
  ];
}
