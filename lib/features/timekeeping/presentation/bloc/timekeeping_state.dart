import 'package:equatable/equatable.dart';
import '../../domain/entities/timekeeping_record.dart';

/// Trạng thái tải dữ liệu chấm công cá nhân.
enum TimekeepingStatus { initial, loading, success, failure }

/// Trạng thái bất biến của [TimekeepingBloc].
class TimekeepingState extends Equatable {
  const TimekeepingState({
    this.status = TimekeepingStatus.initial,
    this.records = const [],
    this.corrections = const [],
    this.selectedWorkDate = '',
    this.requestGeneration = 0,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  /// Trạng thái tải bảng chấm công cá nhân.
  final TimekeepingStatus status;

  /// Danh sách các ngày công gần nhất của nhân sự.
  final List<StaffAttendanceRecord> records;

  /// Danh sách các đơn xin chấm công bù / điều chỉnh đã gửi.
  final List<TimekeepingCorrection> corrections;

  /// Ngày công đang chọn trên biểu mẫu xin chấm công bù (`YYYY-MM-DD`).
  final String selectedWorkDate;

  /// Bộ đếm thế hệ yêu cầu nhằm loại bỏ kết quả cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang bấm chấm công hoặc gửi đơn điều chỉnh.
  final bool isSubmitting;

  /// Thông báo thao tác thành công.
  final String? actionMessage;

  /// Thông báo lỗi tiếng Việt hiển thị trên giao diện.
  final String? errorMessage;

  TimekeepingState copyWith({
    TimekeepingStatus? status,
    List<StaffAttendanceRecord>? records,
    List<TimekeepingCorrection>? corrections,
    String? selectedWorkDate,
    int? requestGeneration,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearAction = false,
    bool clearError = false,
  }) {
    return TimekeepingState(
      status: status ?? this.status,
      records: records ?? this.records,
      corrections: corrections ?? this.corrections,
      selectedWorkDate: selectedWorkDate ?? this.selectedWorkDate,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    records,
    corrections,
    selectedWorkDate,
    requestGeneration,
    isSubmitting,
    actionMessage,
    errorMessage,
  ];
}
