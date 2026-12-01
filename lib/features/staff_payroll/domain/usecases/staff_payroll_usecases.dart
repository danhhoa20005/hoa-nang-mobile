import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/staff_payroll_entities.dart';
import '../repositories/staff_payroll_repository.dart';

class GetMyPayroll {
  const GetMyPayroll(this._repository);

  final StaffPayrollRepository _repository;

  Future<Result<MyPayrollData>> call({required int month, required int year, Cancellation? cancellation}) =>
      _repository.getMyPayroll(month: month, year: year, cancellation: cancellation);
}

class GetMyStaffLeaveRequests {
  const GetMyStaffLeaveRequests(this._repository);

  final StaffPayrollRepository _repository;

  Future<Result<MyStaffLeaveData>> call({Cancellation? cancellation}) =>
      _repository.getMyLeaveRequests(cancellation: cancellation);
}

class CreateStaffLeaveRequest {
  const CreateStaffLeaveRequest(this._repository);

  final StaffPayrollRepository _repository;

  Future<Result<StaffLeaveRequest>> call(CreateStaffLeaveInput input, {Cancellation? cancellation}) =>
      _repository.createLeaveRequest(input, cancellation: cancellation);
}
