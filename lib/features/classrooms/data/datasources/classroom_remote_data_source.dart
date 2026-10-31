import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../models/classroom_model.dart';

/// Hợp đồng nguồn dữ liệu từ xa cho phân hệ Lớp học (`classrooms`).
abstract interface class ClassroomRemoteDataSource {
  Future<List<ClassroomModel>> getAssignedClassrooms();

  Future<ClassroomModel> getClassroomDetail(String classroomId);
}

/// Triển khai [ClassroomRemoteDataSource] gọi [ApiClient].
class ClassroomRemoteDataSourceImpl implements ClassroomRemoteDataSource {
  const ClassroomRemoteDataSourceImpl(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<List<ClassroomModel>> getAssignedClassrooms() async {
    final response = await _apiClient.get(ApiEndpoints.classrooms);
    if (response is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi danh sách lớp học không hợp lệ.',
      );
    }
    final rawList = response['data'];
    final items = <ClassroomModel>[];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          items.add(ClassroomModel.fromJson(item));
        }
      }
    }
    return items;
  }

  @override
  Future<ClassroomModel> getClassroomDetail(String classroomId) async {
    final response = await _apiClient.get(
      ApiEndpoints.classroomById(classroomId),
    );
    if (response is! Map<String, dynamic> ||
        response['data'] is! Map<String, dynamic>) {
      throw const AppException(
        code: AppErrorCode.server,
        userMessage: 'Phản hồi chi tiết lớp học không hợp lệ.',
      );
    }
    return ClassroomModel.fromJson(response['data'] as Map<String, dynamic>);
  }
}
