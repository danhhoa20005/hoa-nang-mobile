import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/teacher_home_entities.dart';
import '../repositories/teacher_home_repository.dart';

class GetTeacherUnreadNotifications {
  const GetTeacherUnreadNotifications(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<int>> call({Cancellation? cancellation}) =>
      _repository.getUnreadNotificationCount(cancellation: cancellation);
}

class GetTeacherClassOverview {
  const GetTeacherClassOverview(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<ClassOverview>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getClassOverview(classroomId, cancellation: cancellation);
}

class GetTeacherPickupOverview {
  const GetTeacherPickupOverview(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<PickupOverview>> call(String classroomId, {required String dateKey, Cancellation? cancellation}) =>
      _repository.getPickupOverview(classroomId, dateKey: dateKey, cancellation: cancellation);
}

class GetClassPendingLeaves {
  const GetClassPendingLeaves(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<List<PendingLeaveItem>>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getPendingLeaves(classroomId, cancellation: cancellation);
}

class GetClassDietaryAlerts {
  const GetClassDietaryAlerts(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<DietaryAlertsOverview>> call(String classroomId, {Cancellation? cancellation}) =>
      _repository.getDietaryAlerts(classroomId, cancellation: cancellation);
}

class GetTeacherOperationalAlerts {
  const GetTeacherOperationalAlerts(this._repository);

  final TeacherHomeRepository _repository;

  Future<Result<List<OperationalAlert>>> call({Cancellation? cancellation}) =>
      _repository.getOperationalAlerts(cancellation: cancellation);
}
