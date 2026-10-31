import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_detail.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_summary.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_transfer_record.dart';
import 'package:hoa_nang_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:hoa_nang_mobile/features/students/domain/usecases/get_students_usecase.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_list/student_list_bloc.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_list/student_list_event.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_list/student_list_state.dart';
import 'package:hoa_nang_mobile/shared/models/paginated_result.dart';

class _DelayedStudentRepository implements StudentRepository {
  final Map<String, Completer<PaginatedResult<StudentSummary>>> completers = {};

  @override
  Future<PaginatedResult<StudentSummary>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  }) {
    final key = classroomId ?? 'default';
    final completer = Completer<PaginatedResult<StudentSummary>>();
    completers[key] = completer;
    return completer.future;
  }

  @override
  Future<StudentDetail> getStudentDetail(String studentId) =>
      throw UnimplementedError();

  @override
  Future<StudentDetail> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  }) => throw UnimplementedError();

  @override
  Future<List<StudentTransferRecord>> getStudentTransferHistory(
    String studentId,
  ) => throw UnimplementedError();
}

void main() {
  const childClassA = StudentSummary(
    id: 'st_a',
    studentCode: 'HS-2026-0001',
    fullName: 'Bé Lớp Mầm A',
    birthDate: '2022-01-01',
    gender: 'male',
    classroomId: 'cls_a',
    className: 'Mầm A',
    status: 'enrolled',
  );

  const childClassB = StudentSummary(
    id: 'st_b',
    studentCode: 'HS-2026-0002',
    fullName: 'Bé Lớp Chồi B',
    birthDate: '2021-06-15',
    gender: 'female',
    classroomId: 'cls_b',
    className: 'Chồi B',
    status: 'enrolled',
  );

  group('StudentListBloc — Chống rò rỉ dữ liệu khi đổi lớp/đổi con (R06)', () {
    test(
      'bỏ qua response đến muộn của lớp cũ khi đã chuyển sang lớp mới',
      () async {
        final repo = _DelayedStudentRepository();
        final bloc = StudentListBloc(
          getStudentsUseCase: GetStudentsUseCase(repo),
        );

        // Yêu cầu tải Lớp A trước
        bloc.add(const StudentListRequested(classroomId: 'cls_a'));
        await Future<void>.delayed(Duration.zero);

        // Đổi ngay sang Lớp B trước khi Lớp A kịp phản hồi
        bloc.add(const StudentListRequested(classroomId: 'cls_b'));
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.activeClassroomId, 'cls_b');
        expect(bloc.state.students, isEmpty);

        // Lớp B phản hồi trước
        repo.completers['cls_b']!.complete(
          const PaginatedResult<StudentSummary>(
            items: [childClassB],
            page: 1,
            limit: 20,
            total: 1,
            totalPages: 1,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.status, StudentListStatus.success);
        expect(bloc.state.students, const [childClassB]);
        expect(bloc.state.selectedStudent, childClassB);

        // Lớp A phản hồi muộn -> bắt buộc bị bỏ qua, không được ghi đè Lớp B!
        repo.completers['cls_a']!.complete(
          const PaginatedResult<StudentSummary>(
            items: [childClassA],
            page: 1,
            limit: 20,
            total: 1,
            totalPages: 1,
          ),
        );
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.activeClassroomId, 'cls_b');
        expect(bloc.state.students, const [childClassB]);
        expect(bloc.state.selectedStudent, childClassB);

        await bloc.close();
      },
    );
  });
}
