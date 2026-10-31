import '../entities/staff_payroll.dart';
import '../repositories/staff_hr_repository.dart';

/// UseCase tải phiếu lương cá nhân chỉ đọc theo tháng và năm (`GET /api/hr/my-payroll`).
class GetMyPayrollUseCase {
  const GetMyPayrollUseCase(this._repository);

  final StaffHrRepository _repository;

  Future<StaffPayrollSlip?> call({required int month, required int year}) {
    return _repository.getMyPayroll(month: month, year: year);
  }
}
