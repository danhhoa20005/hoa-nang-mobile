import 'package:equatable/equatable.dart';
import '../entities/guard_visitor.dart';
import '../repositories/guard_repository.dart';

/// Tham số ghi nhận khách vào trường [CreateGuardVisitorUseCase].
class CreateGuardVisitorParams extends Equatable {
  const CreateGuardVisitorParams({
    required this.fullName,
    required this.purpose,
    required this.hostName,
    this.phone = '',
    this.organization = '',
    this.vehiclePlate = '',
    this.note = '',
  });

  final String fullName;
  final String purpose;
  final String hostName;
  final String phone;
  final String organization;
  final String vehiclePlate;
  final String note;

  @override
  List<Object?> get props => [
    fullName,
    purpose,
    hostName,
    phone,
    organization,
    vehiclePlate,
    note,
  ];
}

/// Tác vụ nghiệp vụ: Ghi nhận khách vào cổng trường (`POST /api/guard/visitors`).
class CreateGuardVisitorUseCase {
  const CreateGuardVisitorUseCase(this._repository);

  final GuardRepository _repository;

  Future<GuardVisitor> call(CreateGuardVisitorParams params) {
    return _repository.createVisitor(
      fullName: params.fullName,
      purpose: params.purpose,
      hostName: params.hostName,
      phone: params.phone,
      organization: params.organization,
      vehiclePlate: params.vehiclePlate,
      note: params.note,
    );
  }
}
