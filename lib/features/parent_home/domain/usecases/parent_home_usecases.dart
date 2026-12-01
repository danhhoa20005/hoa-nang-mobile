import '../../../../core/result/cancellation.dart';
import '../../../../core/result/result.dart';
import '../entities/parent_home_entities.dart';
import '../repositories/parent_home_repository.dart';

class GetUnreadNotifications {
  const GetUnreadNotifications(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<int>> call({Cancellation? cancellation}) =>
      _repository.getUnreadNotifications(cancellation: cancellation);
}

class GetTodayAttendance {
  const GetTodayAttendance(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<TodayAttendance?>> call({
    required String studentId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _repository.getTodayAttendance(studentId: studentId, todayKey: todayKey, cancellation: cancellation);
}

class GetTodayCareReport {
  const GetTodayCareReport(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<TodayCareSummary?>> call({
    required String studentId,
    String? classroomId,
    required String todayKey,
    Cancellation? cancellation,
  }) => _repository.getTodayCareReport(
    studentId: studentId,
    classroomId: classroomId,
    todayKey: todayKey,
    cancellation: cancellation,
  );
}

class GetTodayMenu {
  const GetTodayMenu(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<TodayMenuSummary?>> call({String? classroomId, required DateTime today, Cancellation? cancellation}) =>
      _repository.getTodayMenu(classroomId: classroomId, today: today, cancellation: cancellation);
}

class GetTuitionDue {
  const GetTuitionDue(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<TuitionDueSummary>> call({required String studentId, Cancellation? cancellation}) =>
      _repository.getTuitionDue(studentId: studentId, cancellation: cancellation);
}

class GetRecentAnnouncements {
  const GetRecentAnnouncements(this._repository);

  final ParentHomeRepository _repository;

  Future<Result<List<HomeAnnouncementItem>>> call({String? classroomId, int limit = 2, Cancellation? cancellation}) =>
      _repository.getRecentAnnouncements(classroomId: classroomId, limit: limit, cancellation: cancellation);
}
