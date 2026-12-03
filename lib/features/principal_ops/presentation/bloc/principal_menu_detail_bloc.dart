import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_drilldown_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';

/// Sự kiện tải chi tiết thực đơn tuần theo yêu cầu (`PR03`).
sealed class PrincipalMenuDetailEvent extends Equatable {
  const PrincipalMenuDetailEvent();

  @override
  List<Object?> get props => [];
}

final class MenuDetailLoaded extends PrincipalMenuDetailEvent {
  const MenuDetailLoaded(this.menuId);

  final String menuId;

  @override
  List<Object?> get props => [menuId];
}

/// Trạng thái chi tiết thực đơn tuần khi xem trước phê duyệt.
final class PrincipalMenuDetailState extends Equatable {
  const PrincipalMenuDetailState({this.status = LoadStatus.initial, this.detail, this.failure});

  final LoadStatus status;
  final WeeklyMenuDetail? detail;
  final Failure? failure;

  PrincipalMenuDetailState copyWith({
    LoadStatus? status,
    WeeklyMenuDetail? detail,
    Failure? failure,
    bool clearFailure = false,
  }) => PrincipalMenuDetailState(
    status: status ?? this.status,
    detail: detail ?? this.detail,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [status, detail, failure];
}

/// BLoC tải chi tiết thực đơn tuần (`GET /nutrition/menus/:id`) để BGH không duyệt mù.
class PrincipalMenuDetailBloc extends Bloc<PrincipalMenuDetailEvent, PrincipalMenuDetailState> {
  PrincipalMenuDetailBloc(this._repo) : super(const PrincipalMenuDetailState()) {
    on<MenuDetailLoaded>(_onLoad, transformer: restartable());
  }

  final PrincipalDrilldownRepository _repo;

  Future<void> _onLoad(MenuDetailLoaded e, Emitter<PrincipalMenuDetailState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    final res = await _repo.getMenuDetail(e.menuId);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (detail) => emit(state.copyWith(status: LoadStatus.success, detail: detail, clearFailure: true)),
    );
  }
}
