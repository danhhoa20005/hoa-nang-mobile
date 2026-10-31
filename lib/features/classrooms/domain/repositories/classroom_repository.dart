import '../entities/classroom.dart';

/// Hợp đồng trừu tượng của kho dữ liệu Lớp học (`classrooms`).
abstract interface class ClassroomRepository {
  /// Lấy danh sách các lớp được phân công cho Giáo viên (`GET /api/classrooms`).
  Future<List<Classroom>> getAssignedClassrooms();

  /// Lấy thông tin chi tiết một lớp học (`GET /api/classrooms/:id`).
  Future<Classroom> getClassroomDetail(String classroomId);
}
