import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/staff_timekeeping_entities.dart';

/// Hợp đồng truy xuất chấm công, lịch phân công, bảng công tháng và thông báo nội bộ.
abstract interface class StaffTimekeepingRepository {
  Future<Result<MyTimekeepingData>> getMyTimekeeping({Cancellation? cancellation});

  Future<Result<TimekeepingCorrection>> submitCorrection(CorrectionRequestInput input, {Cancellation? cancellation});

  Future<Result<MyStaffingData>> getMyStaffing({String? date, Cancellation? cancellation});

  Future<Result<TimesheetPage>> getMyTimesheets({int page = 1, Cancellation? cancellation});

  Future<Result<MonthlyTimesheet>> respondTimesheet({
    required String id,
    required String status,
    required String note,
    required int version,
    Cancellation? cancellation,
  });

  Future<Result<InternalNoticesPage>> getMyInternalNotices({int page = 1, Cancellation? cancellation});
}
