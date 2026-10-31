import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/usecases/checkout_guard_visitor_usecase.dart';
import '../../domain/usecases/create_guard_visitor_usecase.dart';
import '../../domain/usecases/create_security_incident_usecase.dart';
import '../../domain/usecases/get_guard_dashboard_usecase.dart';
import 'guard_event.dart';
import 'guard_state.dart';

/// Bloc quản lý nghiệp vụ Bảo vệ trực cổng (`P2-01`: khách ra vào & sự cố an ninh).
class GuardBloc extends Bloc<GuardEvent, GuardState> {
  GuardBloc({
    this.getDashboardUseCase,
    this.createVisitorUseCase,
    this.checkoutVisitorUseCase,
    this.createIncidentUseCase,
  }) : super(const GuardState()) {
    on<GuardDashboardRequested>(_onDashboardRequested);
    on<GuardVisitorCheckedOut>(_onVisitorCheckedOut);
    on<GuardVisitorCreated>(_onVisitorCreated);
    on<GuardIncidentCreated>(_onIncidentCreated);
  }

  final GetGuardDashboardUseCase? getDashboardUseCase;
  final CreateGuardVisitorUseCase? createVisitorUseCase;
  final CheckoutGuardVisitorUseCase? checkoutVisitorUseCase;
  final CreateSecurityIncidentUseCase? createIncidentUseCase;

  /// Tải tổng quan trực cổng Bảo vệ theo ngày, chống lẫn dữ liệu bằng `requestGeneration`.
  Future<void> _onDashboardRequested(
    GuardDashboardRequested event,
    Emitter<GuardState> emit,
  ) async {
    final useCase = getDashboardUseCase;
    if (useCase == null) return;

    final nextGen = state.requestGeneration + 1;
    emit(
      state.copyWith(
        status: GuardStatus.loading,
        requestGeneration: nextGen,
        clearError: true,
        clearAction: true,
      ),
    );

    try {
      final dashboard = await useCase(date: event.date);
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: GuardStatus.success,
          activeDate: dashboard.date,
          visitorsInsideCount: dashboard.visitorsInsideCount,
          openIncidentsCount: dashboard.openIncidentsCount,
          visitors: dashboard.visitorsInside,
          incidents: dashboard.incidents,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: GuardStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Xác nhận khách đã rời khỏi trường, loại khỏi danh sách đang ở trong trường.
  Future<void> _onVisitorCheckedOut(
    GuardVisitorCheckedOut event,
    Emitter<GuardState> emit,
  ) async {
    final useCase = checkoutVisitorUseCase;
    if (useCase == null || state.isSubmitting) return;

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );
    try {
      await useCase(event.visitorId);
      if (emit.isDone) return;

      final remaining = state.visitors
          .where((v) => v.id != event.visitorId)
          .toList();
      emit(
        state.copyWith(
          visitors: remaining,
          visitorsInsideCount: remaining.length,
          isSubmitting: false,
          actionMessage: 'Đã ghi nhận khách rời khỏi trường.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }

  /// Kiểm tra hợp lệ và ghi nhận lượt khách mới vào cổng trường.
  Future<void> _onVisitorCreated(
    GuardVisitorCreated event,
    Emitter<GuardState> emit,
  ) async {
    final useCase = createVisitorUseCase;
    if (useCase == null || state.isSubmitting) return;

    if (event.fullName.trim().isEmpty ||
        event.purpose.trim().isEmpty ||
        event.hostName.trim().isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'Họ tên khách, mục đích và người cần gặp là bắt buộc.',
          clearAction: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );
    try {
      final created = await useCase(
        CreateGuardVisitorParams(
          fullName: event.fullName,
          purpose: event.purpose,
          hostName: event.hostName,
          phone: event.phone,
          organization: event.organization,
          vehiclePlate: event.vehiclePlate,
        ),
      );
      if (emit.isDone) return;

      final updated = [created, ...state.visitors];
      emit(
        state.copyWith(
          status: GuardStatus.success,
          visitors: updated,
          visitorsInsideCount: updated.length,
          isSubmitting: false,
          actionMessage: 'Đã ghi nhận khách vào trường thành công.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }

  /// Kiểm tra hợp lệ và tạo báo cáo sự cố an ninh cổng trường.
  Future<void> _onIncidentCreated(
    GuardIncidentCreated event,
    Emitter<GuardState> emit,
  ) async {
    final useCase = createIncidentUseCase;
    if (useCase == null || state.isSubmitting) return;

    if (event.location.trim().isEmpty || event.description.trim().isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'Vị trí xảy ra và mô tả sự cố là bắt buộc.',
          clearAction: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearAction: true),
    );
    try {
      final created = await useCase(
        CreateSecurityIncidentParams(
          category: event.category,
          severity: event.severity,
          location: event.location,
          description: event.description,
          actionTaken: event.actionTaken,
        ),
      );
      if (emit.isDone) return;

      final updated = [created, ...state.incidents];
      emit(
        state.copyWith(
          status: GuardStatus.success,
          incidents: updated,
          openIncidentsCount: state.openIncidentsCount + 1,
          isSubmitting: false,
          actionMessage: 'Đã ghi nhận sự cố an ninh và gửi cảnh báo.',
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone) return;
      emit(
        state.copyWith(isSubmitting: false, errorMessage: error.userMessage),
      );
    }
  }
}
