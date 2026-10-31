import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/entities/classroom_dietary_alert.dart';
import '../../domain/entities/weekly_menu.dart';
import '../../domain/usecases/get_classroom_dietary_alerts_usecase.dart';
import '../../domain/usecases/get_menu_detail_usecase.dart';
import '../../domain/usecases/get_weekly_menus_usecase.dart';
import 'nutrition_event.dart';
import 'nutrition_state.dart';

/// Bloc quản lý nghiệp vụ Thực đơn tuần & Cảnh báo dị ứng lớp học (`P3-01`).
class NutritionBloc extends Bloc<NutritionEvent, NutritionState> {
  NutritionBloc({
    required this.getWeeklyMenusUseCase,
    this.getMenuDetailUseCase,
    this.getClassroomDietaryAlertsUseCase,
  }) : super(const NutritionState()) {
    on<WeeklyMenusRequested>(_onWeeklyMenusRequested);
    on<ActiveWeeklyMenuSelected>(_onActiveWeeklyMenuSelected);
  }

  final GetWeeklyMenusUseCase getWeeklyMenusUseCase;
  final GetMenuDetailUseCase? getMenuDetailUseCase;
  final GetClassroomDietaryAlertsUseCase? getClassroomDietaryAlertsUseCase;

  /// Tải danh sách thực đơn tuần và cảnh báo dị ứng lớp học, bảo vệ bằng `requestGeneration`.
  Future<void> _onWeeklyMenusRequested(
    WeeklyMenusRequested event,
    Emitter<NutritionState> emit,
  ) async {
    final nextGen = state.requestGeneration + 1;
    emit(
      state.copyWith(
        status: NutritionStatus.loading,
        activeClassroomId: event.classroomId,
        requestGeneration: nextGen,
        clearError: true,
      ),
    );

    try {
      final menus = await getWeeklyMenusUseCase(
        GetWeeklyMenusParams(classroomId: event.classroomId),
      );
      if (emit.isDone || state.requestGeneration != nextGen) return;

      ClassroomDietaryAlert? alert;
      final alertUseCase = getClassroomDietaryAlertsUseCase;
      final classId =
          event.classroomId ??
          (menus.isNotEmpty ? menus.first.classroomId : '');
      if (event.includeDietaryAlerts &&
          alertUseCase != null &&
          classId.isNotEmpty) {
        try {
          alert = await alertUseCase(classId);
        } on AppException {
          alert = null;
        }
      }
      if (emit.isDone || state.requestGeneration != nextGen) return;

      if (menus.isEmpty) {
        emit(
          state.copyWith(
            status: NutritionStatus.empty,
            menus: const [],
            dietaryAlert: alert,
          ),
        );
        return;
      }

      var firstMenu = menus.first;
      final detailUseCase = getMenuDetailUseCase;
      if (firstMenu.days.isEmpty &&
          detailUseCase != null &&
          firstMenu.id.isNotEmpty) {
        try {
          firstMenu = await detailUseCase(firstMenu.id);
        } on AppException {
          // Giữ bản tóm tắt nếu truy vấn chi tiết không khả dụng.
        }
      }
      if (emit.isDone || state.requestGeneration != nextGen) return;

      emit(
        state.copyWith(
          status: NutritionStatus.success,
          menus: menus,
          selectedMenu: firstMenu,
          dietaryAlert: alert,
        ),
      );
    } on AppException catch (error) {
      if (emit.isDone || state.requestGeneration != nextGen) return;
      emit(
        state.copyWith(
          status: NutritionStatus.failure,
          errorMessage: error.userMessage,
        ),
      );
    }
  }

  /// Đổi thực đơn tuần đang hiển thị trên màn hình (tự động tải chi tiết ngày ăn nếu danh sách rỗng).
  Future<void> _onActiveWeeklyMenuSelected(
    ActiveWeeklyMenuSelected event,
    Emitter<NutritionState> emit,
  ) async {
    WeeklyMenu selected = event.menu;
    emit(state.copyWith(selectedMenu: selected, clearError: true));

    final detailUseCase = getMenuDetailUseCase;
    if (selected.days.isEmpty &&
        detailUseCase != null &&
        selected.id.isNotEmpty) {
      try {
        selected = await detailUseCase(selected.id);
        if (!emit.isDone) {
          emit(state.copyWith(selectedMenu: selected, clearError: true));
        }
      } on AppException {
        // Giữ nguyên thực đơn đang chọn nếu lỗi mạng tạm thời.
      }
    }
  }
}
