import '../entities/staff_leave_request.dart';
import '../repositories/staff_hr_repository.dart';

/// UseCase tải danh sách đơn xin nghỉ phép cá nhân (`GET /api/hr/my-leave-requests`).
class GetMyStaffLeaveRequestsUseCase {
  const GetMyStaffLeaveRequestsUseCase(this._repository);

  final StaffHrRepository _repository;

  Future<MyStaffLeaveOverview> call() {
    return _repository.getMyLeaveRequests();
  }
}
