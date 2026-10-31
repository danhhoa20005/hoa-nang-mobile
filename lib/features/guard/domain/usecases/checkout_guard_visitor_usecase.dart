import '../entities/guard_visitor.dart';
import '../repositories/guard_repository.dart';

/// Tác vụ nghiệp vụ: Xác nhận khách đã rời khỏi cổng trường (`PATCH /api/guard/visitors/:id/check-out`).
class CheckoutGuardVisitorUseCase {
  const CheckoutGuardVisitorUseCase(this._repository);

  final GuardRepository _repository;

  Future<GuardVisitor> call(String visitorId) {
    return _repository.checkoutVisitor(visitorId);
  }
}
