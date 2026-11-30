import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/staff_timekeeping_entities.dart';
import '../repositories/staff_timekeeping_repository.dart';

class GetMyTimekeeping {
  const GetMyTimekeeping(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<MyTimekeepingData>> call({Cancellation? cancellation}) =>
      _repository.getMyTimekeeping(cancellation: cancellation);
}

class SubmitTimekeepingCorrection {
  const SubmitTimekeepingCorrection(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<TimekeepingCorrection>> call(CorrectionRequestInput input, {Cancellation? cancellation}) =>
      _repository.submitCorrection(input, cancellation: cancellation);
}

class GetMyStaffing {
  const GetMyStaffing(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<MyStaffingData>> call({String? date, Cancellation? cancellation}) =>
      _repository.getMyStaffing(date: date, cancellation: cancellation);
}

class GetMyTimesheets {
  const GetMyTimesheets(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<TimesheetPage>> call({int page = 1, Cancellation? cancellation}) =>
      _repository.getMyTimesheets(page: page, cancellation: cancellation);
}

class RespondTimesheet {
  const RespondTimesheet(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<MonthlyTimesheet>> call({
    required String id,
    required String status,
    required String note,
    required int version,
    Cancellation? cancellation,
  }) => _repository.respondTimesheet(id: id, status: status, note: note, version: version, cancellation: cancellation);
}

class GetMyInternalNotices {
  const GetMyInternalNotices(this._repository);

  final StaffTimekeepingRepository _repository;

  Future<Result<InternalNoticesPage>> call({int page = 1, Cancellation? cancellation}) =>
      _repository.getMyInternalNotices(page: page, cancellation: cancellation);
}
