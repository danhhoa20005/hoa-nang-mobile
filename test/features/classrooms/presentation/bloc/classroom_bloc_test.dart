import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/classrooms/domain/entities/classroom.dart';
import 'package:hoa_nang_mobile/features/classrooms/domain/repositories/classroom_repository.dart';
import 'package:hoa_nang_mobile/features/classrooms/domain/usecases/get_assigned_classrooms_usecase.dart';
import 'package:hoa_nang_mobile/features/classrooms/domain/usecases/get_classroom_detail_usecase.dart';
import 'package:hoa_nang_mobile/features/classrooms/presentation/bloc/classroom_bloc.dart';
import 'package:hoa_nang_mobile/features/classrooms/presentation/bloc/classroom_event.dart';
import 'package:hoa_nang_mobile/features/classrooms/presentation/bloc/classroom_state.dart';

class _FakeClassroomRepository implements ClassroomRepository {
  List<Classroom> assigned = const [
    Classroom(
      id: 'class_1',
      name: 'Lá 1',
      schoolYear: '2025-2026',
      ageGroup: '5-6',
      maxSize: 25,
      currentStudents: 22,
    ),
    Classroom(
      id: 'class_2',
      name: 'Chồi 2',
      schoolYear: '2025-2026',
      ageGroup: '4-5',
      maxSize: 25,
      currentStudents: 20,
    ),
  ];

  @override
  Future<List<Classroom>> getAssignedClassrooms() async => assigned;

  @override
  Future<Classroom> getClassroomDetail(String classroomId) async {
    return assigned.firstWhere(
      (c) => c.id == classroomId,
      orElse: () => assigned.first,
    );
  }
}

void main() {
  group('ClassroomBloc', () {
    late _FakeClassroomRepository fakeRepo;

    setUp(() {
      fakeRepo = _FakeClassroomRepository();
    });

    blocTest<ClassroomBloc, ClassroomState>(
      'tải danh sách lớp được phân công và chọn lớp đầu tiên mặc định',
      build: () => ClassroomBloc(
        getAssignedClassroomsUseCase: GetAssignedClassroomsUseCase(fakeRepo),
        getClassroomDetailUseCase: GetClassroomDetailUseCase(fakeRepo),
      ),
      act: (bloc) => bloc.add(const AssignedClassroomsRequested()),
      expect: () => [
        isA<ClassroomState>().having(
          (s) => s.status,
          'status',
          ClassroomStatus.loading,
        ),
        isA<ClassroomState>()
            .having((s) => s.status, 'status', ClassroomStatus.success)
            .having((s) => s.classrooms.length, 'count', 2)
            .having(
              (s) => s.selectedClassroom?.id,
              'selectedClassroom.id',
              'class_1',
            ),
      ],
    );

    blocTest<ClassroomBloc, ClassroomState>(
      'đổi lớp học đang chọn qua ActiveClassroomSelected',
      build: () => ClassroomBloc(
        getAssignedClassroomsUseCase: GetAssignedClassroomsUseCase(fakeRepo),
        getClassroomDetailUseCase: GetClassroomDetailUseCase(fakeRepo),
      ),
      act: (bloc) async {
        bloc.add(const AssignedClassroomsRequested());
        await Future<void>.delayed(Duration.zero);
        bloc.add(ActiveClassroomSelected(fakeRepo.assigned[1]));
      },
      verify: (bloc) {
        expect(bloc.state.selectedClassroom?.id, 'class_2');
        expect(bloc.state.selectedClassroom?.name, 'Chồi 2');
      },
    );
  });
}
