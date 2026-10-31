import 'package:equatable/equatable.dart';
import '../../domain/entities/pickup_record.dart';

/// Trạng thái tải danh sách lịch đón trẻ.
enum PickupLoadStatus { initial, loading, success, empty, failure }

/// Trạng thái gửi thao tác tạo mới, hủy hoặc xác nhận bàn giao đón trẻ.
enum PickupSubmissionStatus { initial, submitting, success, failure }

/// Trạng thái bất biến của [PickupBloc] cho cả màn hình danh sách và biểu mẫu tạo lịch đón.
final class PickupState extends Equatable {
  const PickupState({
    this.loadStatus = PickupLoadStatus.initial,
    this.submissionStatus = PickupSubmissionStatus.initial,
    this.activeStudentId,
    this.activeClassroomId,
    this.pickupDate = '',
    this.records = const [],
    this.availablePickers = const [],
    this.selectedPickerId = '',
    this.expectedPickupTime = '',
    this.note = '',
    this.requestGeneration = 0,
    this.errorMessage,
    this.actionMessage,
  });

  /// Trạng thái tải danh sách lịch đón hiện tại.
  final PickupLoadStatus loadStatus;

  /// Trạng thái thực thi thao tác ghi (đăng ký, hủy, xác nhận bàn giao).
  final PickupSubmissionStatus submissionStatus;

  /// Định danh học sinh đang lọc (chống rò rỉ dữ liệu khi phụ huynh đổi con).
  final String? activeStudentId;

  /// Định danh lớp học đang lọc (chống rò rỉ dữ liệu khi giáo viên đổi lớp).
  final String? activeClassroomId;

  /// Ngày đón đang chọn hoặc lọc (`YYYY-MM-DD`).
  final String pickupDate;

  /// Danh sách các bản ghi đón trẻ đã tải.
  final List<PickupRecord> records;

  /// Danh sách người được ủy quyền đón của học sinh đang chọn.
  final List<PickupPickerCandidate> availablePickers;

  /// Mã người đón được chọn trên biểu mẫu tạo lịch đón.
  final String selectedPickerId;

  /// Giờ đón dự kiến (`HH:mm`) trên biểu mẫu tạo lịch đón.
  final String expectedPickupTime;

  /// Ghi chú dặn dò thêm trên biểu mẫu tạo lịch đón.
  final String note;

  /// Bộ đếm thế hệ truy vấn để bỏ qua phản hồi của yêu cầu cũ đến muộn.
  final int requestGeneration;

  /// Thông báo lỗi tiếng Việt hiển thị cho người dùng.
  final String? errorMessage;

  /// Thông báo phản hồi thành công sau khi tạo, hủy hoặc xác nhận lịch đón.
  final String? actionMessage;

  /// Kiểm tra đang có thao tác gửi lên máy chủ để khóa nút bấm.
  bool get isSubmitting =>
      submissionStatus == PickupSubmissionStatus.submitting;

  /// Tạo trạng thái bắt đầu tải danh sách lịch đón trẻ mới.
  PickupState startLoadingScope({
    required String? studentId,
    required String? classroomId,
    required String date,
    required bool changed,
    required int generation,
  }) => copyWith(
    loadStatus: PickupLoadStatus.loading,
    activeStudentId: studentId,
    activeClassroomId: classroomId,
    pickupDate: date,
    records: changed ? const [] : records,
    availablePickers: changed ? const [] : availablePickers,
    requestGeneration: generation,
    clearError: true,
    clearActionMessage: true,
  );

  /// Tạo trạng thái bắt đầu gửi thao tác ghi lên máy chủ.
  PickupState startSubmitting() => copyWith(
    submissionStatus: PickupSubmissionStatus.submitting,
    clearError: true,
    clearActionMessage: true,
  );

  /// Tạo bản sao trạng thái mới với các trường được cập nhật.
  PickupState copyWith({
    PickupLoadStatus? loadStatus,
    PickupSubmissionStatus? submissionStatus,
    String? activeStudentId,
    String? activeClassroomId,
    String? pickupDate,
    List<PickupRecord>? records,
    List<PickupPickerCandidate>? availablePickers,
    String? selectedPickerId,
    String? expectedPickupTime,
    String? note,
    int? requestGeneration,
    String? errorMessage,
    String? actionMessage,
    bool clearError = false,
    bool clearActionMessage = false,
  }) {
    return PickupState(
      loadStatus: loadStatus ?? this.loadStatus,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      activeStudentId: activeStudentId ?? this.activeStudentId,
      activeClassroomId: activeClassroomId ?? this.activeClassroomId,
      pickupDate: pickupDate ?? this.pickupDate,
      records: records ?? this.records,
      availablePickers: availablePickers ?? this.availablePickers,
      selectedPickerId: selectedPickerId ?? this.selectedPickerId,
      expectedPickupTime: expectedPickupTime ?? this.expectedPickupTime,
      note: note ?? this.note,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionMessage: clearActionMessage
          ? null
          : (actionMessage ?? this.actionMessage),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    submissionStatus,
    activeStudentId,
    activeClassroomId,
    pickupDate,
    records,
    availablePickers,
    selectedPickerId,
    expectedPickupTime,
    note,
    requestGeneration,
    errorMessage,
    actionMessage,
  ];
}
