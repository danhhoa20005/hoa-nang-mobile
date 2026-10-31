import 'package:equatable/equatable.dart';
import '../../domain/entities/guard_visitor.dart';
import '../../domain/entities/security_incident.dart';

/// Trạng thái tải dữ liệu trực cổng Bảo vệ.
enum GuardStatus { initial, loading, success, failure }

/// Trạng thái bất biến của [GuardBloc].
class GuardState extends Equatable {
  const GuardState({
    this.status = GuardStatus.initial,
    this.activeDate = '',
    this.visitorsInsideCount = 0,
    this.openIncidentsCount = 0,
    this.visitors = const [],
    this.incidents = const [],
    this.requestGeneration = 0,
    this.isSubmitting = false,
    this.actionMessage,
    this.errorMessage,
  });

  /// Trạng thái tải tổng quan trực cổng.
  final GuardStatus status;

  /// Ngày trực cổng hiện tại (`YYYY-MM-DD`).
  final String activeDate;

  /// Số lượng khách đang ở trong khuôn viên trường.
  final int visitorsInsideCount;

  /// Số lượng sự cố an ninh đang mở.
  final int openIncidentsCount;

  /// Danh sách khách đang ở trong trường.
  final List<GuardVisitor> visitors;

  /// Danh sách các sự cố an ninh gần nhất.
  final List<SecurityIncidentItem> incidents;

  /// Bộ đếm thế hệ yêu cầu nhằm loại bỏ kết quả cũ đến muộn.
  final int requestGeneration;

  /// Cờ chặn gửi trùng khi đang ghi nhận khách hoặc sự cố.
  final bool isSubmitting;

  /// Thông báo thao tác thành công.
  final String? actionMessage;

  /// Thông báo lỗi tiếng Việt hiển thị trên giao diện.
  final String? errorMessage;

  GuardState copyWith({
    GuardStatus? status,
    String? activeDate,
    int? visitorsInsideCount,
    int? openIncidentsCount,
    List<GuardVisitor>? visitors,
    List<SecurityIncidentItem>? incidents,
    int? requestGeneration,
    bool? isSubmitting,
    String? actionMessage,
    String? errorMessage,
    bool clearAction = false,
    bool clearError = false,
  }) {
    return GuardState(
      status: status ?? this.status,
      activeDate: activeDate ?? this.activeDate,
      visitorsInsideCount: visitorsInsideCount ?? this.visitorsInsideCount,
      openIncidentsCount: openIncidentsCount ?? this.openIncidentsCount,
      visitors: visitors ?? this.visitors,
      incidents: incidents ?? this.incidents,
      requestGeneration: requestGeneration ?? this.requestGeneration,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      actionMessage: clearAction ? null : (actionMessage ?? this.actionMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    activeDate,
    visitorsInsideCount,
    openIncidentsCount,
    visitors,
    incidents,
    requestGeneration,
    isSubmitting,
    actionMessage,
    errorMessage,
  ];
}
