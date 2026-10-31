import '../entities/guard_visitor.dart';
import '../repositories/guard_repository.dart';

/// Tác vụ nghiệp vụ: Tải danh sách khách đến trường theo ngày (`GET /api/guard/visitors`).
class GetGuardVisitorsUseCase {
  const GetGuardVisitorsUseCase(this._repository);

  final GuardRepository _repository;

  Future<List<GuardVisitor>> call({String? date}) {
    return _repository.getVisitors(date: date);
  }
}
