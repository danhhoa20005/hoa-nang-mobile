import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_detail.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_health_info.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_summary.dart';
import 'package:hoa_nang_mobile/features/students/domain/entities/student_transfer_record.dart';
import 'package:hoa_nang_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:hoa_nang_mobile/features/students/domain/usecases/get_student_detail_usecase.dart';
import 'package:hoa_nang_mobile/features/students/domain/usecases/get_student_transfer_history_usecase.dart';
import 'package:hoa_nang_mobile/features/students/domain/usecases/update_student_teacher_note_usecase.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_detail/student_detail_bloc.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_detail/student_detail_event.dart';
import 'package:hoa_nang_mobile/features/students/presentation/bloc/student_detail/student_detail_state.dart';
import 'package:hoa_nang_mobile/shared/models/paginated_result.dart';

class _FakeStudentDetailRepository implements StudentRepository {
  StudentDetail? detailResult;
  AppException? detailError;
  AppException? updateNoteError;

  @override
  Future<StudentDetail> getStudentDetail(String studentId) async {
    if (detailError != null) throw detailError!;
    return detailResult!;
  }

  @override
  Future<StudentDetail> updateStudentTeacherNote({
    required String studentId,
    required String notes,
  }) async {
    if (updateNoteError != null) throw updateNoteError!;
    final cur = detailResult!;
    return StudentDetail(
      summary: cur.summary,
      schoolYear: cur.schoolYear,
      notes: notes,
      healthInfo: cur.healthInfo,
      authorizedPickers: cur.authorizedPickers,
    );
  }

  @override
  Future<List<StudentTransferRecord>> getStudentTransferHistory(
    String studentId,
  ) async => const [];

  @override
  Future<PaginatedResult<StudentSummary>> getStudents({
    String? classroomId,
    String? search,
    String? status,
    int page = 1,
    int limit = 20,
  }) => throw UnimplementedError();
}

void main() {
  const sampleSummary = StudentSummary(
    id: 'st_01',
    studentCode: 'HS-2026-0001',
    fullName: 'Bé Nguyễn Minh An',
    birthDate: '2022-05-12',
    gender: 'female',
    classroomId: 'cls_mam_1',
    className: 'Mầm 1',
    status: 'enrolled',
  );

  const sampleDetail = StudentDetail(
    summary: sampleSummary,
    schoolYear: '2025-2026',
    notes: 'Ghi chú ban đầu',
    healthInfo: StudentHealthInfo(),
  );

  group(
    'StudentDetailBloc — Phân quyền hồ sơ & ghi chú giáo viên (M2-02, M2-09)',
    () {
      late _FakeStudentDetailRepository repo;
      late StudentDetailBloc bloc;

      setUp(() {
        repo = _FakeStudentDetailRepository()..detailResult = sampleDetail;
        bloc = StudentDetailBloc(
          getStudentDetailUseCase: GetStudentDetailUseCase(repo),
          getStudentTransferHistoryUseCase: GetStudentTransferHistoryUseCase(
            repo,
          ),
          updateStudentTeacherNoteUseCase: UpdateStudentTeacherNoteUseCase(
            repo,
          ),
        );
      });

      tearDown(() => bloc.close());

      blocTest<StudentDetailBloc, StudentDetailState>(
        'trả về lỗi 403 Forbidden khi truy cập học sinh ngoài phạm vi liên kết/lớp',
        build: () {
          repo.detailError = const AppException(
            code: AppErrorCode.forbidden,
            statusCode: 403,
            userMessage: 'Bạn không có quyền xem hồ sơ học sinh này.',
          );
          return bloc;
        },
        act: (b) => b.add(const StudentDetailRequested('st_other_parent')),
        expect: () => const <StudentDetailState>[
          StudentDetailState(
            status: StudentDetailStatus.loading,
            activeStudentId: 'st_other_parent',
          ),
          StudentDetailState(
            status: StudentDetailStatus.failure,
            activeStudentId: 'st_other_parent',
            errorMessage: 'Bạn không có quyền xem hồ sơ học sinh này.',
          ),
        ],
      );

      blocTest<StudentDetailBloc, StudentDetailState>(
        'báo lỗi 403 đúng quy định nếu Phụ huynh gọi PUT /api/students/:id mà không làm mất hồ sơ',
        build: () {
          repo.updateNoteError = const AppException(
            code: AppErrorCode.forbidden,
            statusCode: 403,
            userMessage: 'Phụ huynh không được sửa trực tiếp hồ sơ học sinh.',
          );
          return bloc;
        },
        act: (b) async {
          b.add(const StudentDetailRequested('st_01'));
          await Future<void>.delayed(Duration.zero);
          b.add(const StudentTeacherNoteSubmitted('Thử sửa ghi chú'));
        },
        expect: () => const <StudentDetailState>[
          StudentDetailState(
            status: StudentDetailStatus.loading,
            activeStudentId: 'st_01',
          ),
          StudentDetailState(
            status: StudentDetailStatus.success,
            activeStudentId: 'st_01',
            detail: sampleDetail,
          ),
          StudentDetailState(
            status: StudentDetailStatus.success,
            activeStudentId: 'st_01',
            detail: sampleDetail,
            isSavingNote: true,
          ),
          StudentDetailState(
            status: StudentDetailStatus.success,
            activeStudentId: 'st_01',
            detail: sampleDetail,
            isSavingNote: false,
            errorMessage: 'Phụ huynh không được sửa trực tiếp hồ sơ học sinh.',
          ),
        ],
      );
    },
  );
}
