import '../../../../core/network/api_response.dart';
import '../../domain/entities/principal_task.dart';

/// Ánh xạ DTO `/reports/principal-tasks` sang entity thuần Dart.
abstract final class StaffTasksMapper {
  static PrincipalTask task(JsonMap json) => PrincipalTask(
    id: (json.id('_id') ?? json.strOr('id')).trim(),
    title: json.strOr('title'),
    description: json.strOr('description'),
    department: json.strOr('department'),
    status: PrincipalTaskStatus.fromApi(json.str('status')),
    priority: PrincipalTaskPriority.fromApi(json.str('priority')),
    assignedTo: json.id('assignedTo') ?? '',
    assignedToName: json.strOr('assignedToName'),
    assignedByName: json.strOr('assignedByName'),
    resultNote: json.strOr('resultNote'),
    dueDate: json.dateTime('dueDate'),
    createdAt: json.dateTime('createdAt'),
    isOverdue: json.boolOr('isOverdue'),
  );

  static DepartmentStaffOption staffOption(JsonMap json) => DepartmentStaffOption(
    id: (json.id('_id') ?? json.strOr('id')).trim(),
    name: json.strOr('name'),
    role: json.strOr('role'),
  );
}
