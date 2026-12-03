import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/staff_tasks/data/mappers/staff_tasks_mapper.dart';
import 'package:school_mobile/features/staff_tasks/domain/entities/principal_task.dart';
import 'package:school_mobile/features/staff_tasks/domain/repositories/staff_tasks_repository.dart';
import 'package:school_mobile/features/staff_tasks/presentation/bloc/staff_tasks_bloc.dart';

class _MockStaffTasksRepo extends Mock implements StaffTasksRepository {}

void main() {
  group('StaffTasksMapper', () {
    test('ánh xạ đầy đủ DTO PrincipalTask và DepartmentStaffOption', () {
      final task = StaffTasksMapper.task({
        '_id': 't1',
        'title': 'Kiểm tra kho bếp cuối tuần',
        'description': 'Đối chiếu lô thực phẩm sắp hết hạn',
        'department': 'chef',
        'status': 'in_progress',
        'priority': 'urgent',
        'assignedTo': 'u2',
        'assignedToName': 'Bếp trưởng Minh',
        'assignedByName': 'Hiệu trưởng Lan',
        'resultNote': 'Đã đối chiếu 100%',
        'dueDate': '2026-12-05T00:00:00.000Z',
        'isOverdue': true,
      });
      expect(task.id, 't1');
      expect(task.department, 'chef');
      expect(task.status, PrincipalTaskStatus.inProgress);
      expect(task.priority, PrincipalTaskPriority.urgent);
      expect(task.isOverdue, isTrue);

      final opt = StaffTasksMapper.staffOption({'_id': 'u2', 'name': 'Bếp trưởng Minh', 'role': 'chef'});
      expect(opt.id, 'u2');
      expect(opt.name, 'Bếp trưởng Minh');
    });
  });

  group('StaffTasksBloc', () {
    late _MockStaffTasksRepo repo;
    const sampleTask = PrincipalTask(
      id: 't1',
      title: 'Rà soát học phí tháng 12',
      description: 'Báo cáo trước 16h',
      department: 'accountant',
      status: PrincipalTaskStatus.pendingAcceptance,
      priority: PrincipalTaskPriority.high,
    );

    setUp(() {
      repo = _MockStaffTasksRepo();
    });

    blocTest<StaffTasksBloc, StaffTasksState>(
      'tải danh sách nhiệm vụ thành công',
      build: () {
        when(
          () => repo.listTasks(
            status: any(named: 'status'),
            department: any(named: 'department'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([sampleTask]));
        return StaffTasksBloc(repo);
      },
      act: (bloc) => bloc.add(const StaffTasksLoaded()),
      expect: () => [
        isA<StaffTasksState>().having((s) => s.status, 'status', LoadStatus.loading),
        isA<StaffTasksState>()
            .having((s) => s.status, 'status', LoadStatus.success)
            .having((s) => s.tasks.length, 'tasks', 1),
      ],
    );

    blocTest<StaffTasksBloc, StaffTasksState>(
      'cập nhật trạng thái hoàn tất nhiệm vụ và tải lại danh sách',
      build: () {
        const completed = PrincipalTask(
          id: 't1',
          title: 'Rà soát học phí tháng 12',
          description: 'Báo cáo trước 16h',
          department: 'accountant',
          status: PrincipalTaskStatus.completed,
          priority: PrincipalTaskPriority.high,
          resultNote: 'Đã chốt sổ 100%',
        );
        when(
          () => repo.updateTaskStatus(
            taskId: 't1',
            status: PrincipalTaskStatus.completed,
            note: '',
            resultNote: 'Đã chốt sổ 100%',
          ),
        ).thenAnswer((_) async => const Result.success(completed));
        when(
          () => repo.listTasks(
            status: any(named: 'status'),
            department: any(named: 'department'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([completed]));
        return StaffTasksBloc(repo);
      },
      act: (bloc) => bloc.add(
        const StaffTaskStatusUpdated(
          taskId: 't1',
          status: PrincipalTaskStatus.completed,
          resultNote: 'Đã chốt sổ 100%',
        ),
      ),
      expect: () => [
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.submitting),
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.success),
        isA<StaffTasksState>().having((s) => s.tasks.first.status, 'status', PrincipalTaskStatus.completed),
        isA<StaffTasksState>().having((s) => s.submitStatus, 'submitStatus', SubmitStatus.idle),
      ],
    );
  });
}
