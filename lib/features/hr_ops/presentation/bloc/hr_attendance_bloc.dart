import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';

import '../../../../core/bloc/load_status.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/result/result.dart';
import '../../../../l10n/gen/pure_l10n.dart';
import '../../domain/entities/hr_attendance_entities.dart';
import '../../domain/repositories/hr_ops_repository.dart';
import 'hr_attendance_event.dart';
import 'hr_attendance_state.dart';

export 'hr_attendance_event.dart';
export 'hr_attendance_state.dart';

/// BLoC chấm công toàn trường, nghỉ phép (chỉ xem) và sinh trắc học (Tab 3 HR).
class HrAttendanceBloc extends Bloc<HrAttendanceEvent, HrAttendanceState> {
  HrAttendanceBloc(this._repo, {DateTime? initialDate})
    : super(HrAttendanceState(date: initialDate ?? SchoolTime.now())) {
    on<HrAttendanceStarted>(_onStarted, transformer: restartable());
    on<HrAttendanceRefreshed>(_onRefreshed, transformer: restartable());
    on<HrAttendanceDateChanged>(_onDateChanged, transformer: restartable());
    on<HrAttendanceSegmentChanged>((e, emit) => emit(state.copyWith(segment: e.segment)));
    on<HrDeviceMappingsRequested>(_onMappingsRequested, transformer: restartable());
    on<HrDeviceMappingSaved>(_onMappingSaved, transformer: sequential());
    on<HrDeviceMappingDeleted>(_onMappingDeleted, transformer: sequential());
    on<HrAttendanceFeedbackCleared>(
      (_, emit) =>
          emit(state.copyWith(submitStatus: SubmitStatus.idle, clearActionFailure: true, clearActionMessage: true)),
    );
  }

  final HrOpsRepository _repo;

  Future<void> _onStarted(HrAttendanceStarted e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: e.date ?? state.date, refreshing: false);

  Future<void> _onRefreshed(HrAttendanceRefreshed e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: state.date, refreshing: true);

  Future<void> _onDateChanged(HrAttendanceDateChanged e, Emitter<HrAttendanceState> emit) =>
      _loadAll(emit, date: e.date, refreshing: true);

  Future<void> _loadAll(Emitter<HrAttendanceState> emit, {required DateTime date, required bool refreshing}) async {
    emit(
      state.copyWith(date: date, status: refreshing ? LoadStatus.refreshing : LoadStatus.loading, clearFailure: true),
    );
    final dateKey = SchoolTime.dateKey(date);
    final (dailyRes, corrRes, liveRes, leaveOvRes, leaveReqRes, bioRes, devRes, unmappedRes) = await (
      _repo.getDailyTimekeeping(dateKey),
      _repo.getPendingCorrections(),
      _repo.getLiveScanEvents(),
      _repo.getLeaveOverview(year: date.year, date: dateKey),
      _repo.getLeaveRequests(year: date.year),
      _repo.getBiometricOverview(),
      _repo.getBiometricDevices(),
      _repo.getUnmappedEvents(),
    ).wait;
    if (emit.isDone) return;

    if (dailyRes is Err<DailyTimekeepingReport> &&
        leaveOvRes is Err<LeaveOverviewReport> &&
        devRes is Err<List<BiometricDevice>>) {
      emit(state.copyWith(status: LoadStatus.failure, failure: dailyRes.failure));
      return;
    }

    final devices = devRes.valueOrNull ?? bioRes.valueOrNull?.devices ?? state.devices;
    emit(
      state.copyWith(
        status: LoadStatus.success,
        dailyReport: dailyRes.valueOrNull ?? state.dailyReport,
        pendingCorrections: corrRes.valueOrNull ?? state.pendingCorrections,
        liveEvents: liveRes.valueOrNull ?? state.liveEvents,
        leaveOverview: leaveOvRes.valueOrNull ?? state.leaveOverview,
        leaveRequests: leaveReqRes.valueOrNull ?? state.leaveRequests,
        biometricOverview: bioRes.valueOrNull ?? state.biometricOverview,
        devices: devices,
        unmappedEvents: unmappedRes.valueOrNull ?? state.unmappedEvents,
        lastUpdated: DateTime.now(),
        clearFailure: true,
      ),
    );
  }

  Future<void> _onMappingsRequested(HrDeviceMappingsRequested event, Emitter<HrAttendanceState> emit) async {
    emit(state.copyWith(selectedDeviceId: event.deviceId, mappingsStatus: LoadStatus.loading));
    final res = await _repo.getDevicePersonMappings(event.deviceId);
    if (emit.isDone) return;
    res.fold(
      (f) => emit(state.copyWith(mappingsStatus: LoadStatus.failure, actionFailure: f)),
      (items) => emit(
        state.copyWith(mappingsStatus: items.isEmpty ? LoadStatus.empty : LoadStatus.success, deviceMappings: items),
      ),
    );
  }

  Future<void> _onMappingSaved(HrDeviceMappingSaved event, Emitter<HrAttendanceState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.upsertDevicePersonMapping(
      event.deviceId,
      externalPersonId: event.externalPersonId,
      subjectType: event.subjectType,
      subjectId: event.subjectId,
      displayName: event.displayName,
      note: event.note,
    );
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrMappingSaved()));
      await _onMappingsRequested(HrDeviceMappingsRequested(event.deviceId), emit);
      if (emit.isDone) return;
      await _loadAll(emit, date: state.date, refreshing: true);
    });
  }

  Future<void> _onMappingDeleted(HrDeviceMappingDeleted event, Emitter<HrAttendanceState> emit) async {
    emit(state.copyWith(submitStatus: SubmitStatus.submitting, clearActionFailure: true, clearActionMessage: true));
    final res = await _repo.deleteDevicePersonMapping(event.deviceId, event.mappingId);
    if (emit.isDone) return;
    await res.fold((f) async => emit(state.copyWith(submitStatus: SubmitStatus.failure, actionFailure: f)), (_) async {
      emit(state.copyWith(submitStatus: SubmitStatus.success, actionMessage: PureL10n.pHrMappingDeleted()));
      await _onMappingsRequested(HrDeviceMappingsRequested(event.deviceId), emit);
      if (emit.isDone) return;
      await _loadAll(emit, date: state.date, refreshing: true);
    });
  }
}
