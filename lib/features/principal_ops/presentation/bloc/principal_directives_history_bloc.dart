import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/principal_module_drilldown_entities.dart';
import '../../domain/repositories/principal_drilldown_repository.dart';

/// Sự kiện tải lịch sử chỉ đạo nội bộ đã gửi và biên nhận đọc (`PR15`).
sealed class PrincipalDirectivesHistoryEvent extends Equatable {
  const PrincipalDirectivesHistoryEvent();

  @override
  List<Object?> get props => [];
}

final class SentDirectivesLoaded extends PrincipalDirectivesHistoryEvent {
  const SentDirectivesLoaded({this.page = 1});

  final int page;

  @override
  List<Object?> get props => [page];
}

final class DirectiveReceiptsLoaded extends PrincipalDirectivesHistoryEvent {
  const DirectiveReceiptsLoaded(this.announcementId);

  final String announcementId;

  @override
  List<Object?> get props => [announcementId];
}

/// Trạng thái lịch sử chỉ đạo nội bộ & biên nhận đọc (`PR15`).
final class PrincipalDirectivesHistoryState extends Equatable {
  const PrincipalDirectivesHistoryState({
    this.status = LoadStatus.initial,
    this.receiptsStatus = LoadStatus.initial,
    this.directives = const [],
    this.receipts,
    this.failure,
    this.receiptsFailure,
  });

  final LoadStatus status;
  final LoadStatus receiptsStatus;
  final List<SentInternalDirective> directives;
  final DirectiveReceiptsReport? receipts;
  final Failure? failure;
  final Failure? receiptsFailure;

  PrincipalDirectivesHistoryState copyWith({
    LoadStatus? status,
    LoadStatus? receiptsStatus,
    List<SentInternalDirective>? directives,
    DirectiveReceiptsReport? receipts,
    Failure? failure,
    bool clearFailure = false,
    Failure? receiptsFailure,
    bool clearReceiptsFailure = false,
  }) => PrincipalDirectivesHistoryState(
    status: status ?? this.status,
    receiptsStatus: receiptsStatus ?? this.receiptsStatus,
    directives: directives ?? this.directives,
    receipts: receipts ?? this.receipts,
    failure: clearFailure ? null : (failure ?? this.failure),
    receiptsFailure: clearReceiptsFailure ? null : (receiptsFailure ?? this.receiptsFailure),
  );

  @override
  List<Object?> get props => [status, receiptsStatus, directives, receipts, failure, receiptsFailure];
}

/// BLoC tải danh sách chỉ đạo đã phát hành (`GET /hr/internal`) và biên nhận đọc (`.../receipts`).
class PrincipalDirectivesHistoryBloc extends Bloc<PrincipalDirectivesHistoryEvent, PrincipalDirectivesHistoryState> {
  PrincipalDirectivesHistoryBloc(this._repo) : super(const PrincipalDirectivesHistoryState()) {
    on<SentDirectivesLoaded>(_onLoadSent, transformer: restartable());
    on<DirectiveReceiptsLoaded>(_onLoadReceipts, transformer: restartable());
  }

  final PrincipalDrilldownRepository _repo;

  Future<void> _onLoadSent(SentDirectivesLoaded e, Emitter<PrincipalDirectivesHistoryState> emit) async {
    emit(state.copyWith(status: LoadStatus.loading, clearFailure: true));
    final res = await _repo.getInternalAnnouncements(page: e.page);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, failure: f)),
      (rows) => emit(
        state.copyWith(
          status: rows.isEmpty ? LoadStatus.empty : LoadStatus.success,
          directives: List.unmodifiable(rows),
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onLoadReceipts(DirectiveReceiptsLoaded e, Emitter<PrincipalDirectivesHistoryState> emit) async {
    emit(state.copyWith(receiptsStatus: LoadStatus.loading, clearReceiptsFailure: true));
    final res = await _repo.getAnnouncementReceipts(e.announcementId);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(receiptsStatus: LoadStatus.failure, receiptsFailure: f)),
      (report) =>
          emit(state.copyWith(receiptsStatus: LoadStatus.success, receipts: report, clearReceiptsFailure: true)),
    );
  }
}
