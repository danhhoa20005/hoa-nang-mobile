import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/core/error/app_exception.dart';
import 'package:hoa_nang_mobile/features/profile_change/domain/entities/profile_change_request.dart';
import 'package:hoa_nang_mobile/features/profile_change/domain/repositories/profile_change_repository.dart';
import 'package:hoa_nang_mobile/features/profile_change/domain/usecases/create_profile_change_request_usecase.dart';
import 'package:hoa_nang_mobile/features/profile_change/domain/usecases/get_profile_change_requests_usecase.dart';
import 'package:hoa_nang_mobile/features/profile_change/presentation/bloc/profile_change_bloc.dart';
import 'package:hoa_nang_mobile/features/profile_change/presentation/bloc/profile_change_event.dart';
import 'package:hoa_nang_mobile/features/profile_change/presentation/bloc/profile_change_state.dart';

class _FakeProfileChangeRepository implements ProfileChangeRepository {
  bool shouldConflict = false;

  @override
  Future<List<ProfileChangeRequest>> getRequests({
    String? studentId,
    String? status,
  }) async {
    return [
      ProfileChangeRequest(
        id: 'req_1',
        studentId: studentId ?? 'stu_1',
        studentName: 'Bé Minh An',
        className: 'Mầm 1',
        status: 'pending',
        changes: const {'allergies': 'Dị ứng hải sản'},
      ),
    ];
  }

  @override
  Future<ProfileChangeRequest> createRequest({
    required String studentId,
    required Map<String, dynamic> changes,
  }) async {
    if (shouldConflict) {
      throw const AppException(
        code: AppErrorCode.conflict,
        statusCode: 409,
        userMessage: 'Hồ sơ này đang có một yêu cầu cập nhật chờ duyệt',
      );
    }
    return ProfileChangeRequest(
      id: 'req_2',
      studentId: studentId,
      studentName: 'Bé Minh An',
      className: 'Mầm 1',
      status: 'pending',
      changes: changes.map((k, v) => MapEntry(k, v.toString())),
    );
  }
}

void main() {
  late _FakeProfileChangeRepository repository;

  setUp(() {
    repository = _FakeProfileChangeRepository();
  });

  group('ProfileChangeBloc (P1-02)', () {
    blocTest<ProfileChangeBloc, ProfileChangeState>(
      'tải danh sách yêu cầu cập nhật hồ sơ và gửi yêu cầu mới thành công',
      build: () => ProfileChangeBloc(
        getRequestsUseCase: GetProfileChangeRequestsUseCase(repository),
        createRequestUseCase: CreateProfileChangeRequestUseCase(repository),
      ),
      act: (bloc) async {
        bloc.add(const ProfileChangeRequestsRequested(studentId: 'stu_1'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(
          const ProfileChangeRequestSubmitted(
            studentId: 'stu_1',
            address: '123 Nguyễn Trãi, Quận 1',
            allergies: '',
            disease: '',
            emergencyContact: '',
          ),
        );
      },
      expect: () => [
        isA<ProfileChangeState>()
            .having((s) => s.status, 'status', ProfileChangeStatus.loading)
            .having((s) => s.activeStudentId, 'activeStudentId', 'stu_1'),
        isA<ProfileChangeState>()
            .having((s) => s.status, 'status', ProfileChangeStatus.success)
            .having((s) => s.requests.length, 'requests.length', 1),
        isA<ProfileChangeState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<ProfileChangeState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.requests.length, 'requests.length', 2)
            .having((s) => s.actionMessage, 'actionMessage', isNotNull),
      ],
    );

    blocTest<ProfileChangeBloc, ProfileChangeState>(
      'báo lỗi 409 khi hồ sơ đang có yêu cầu chờ duyệt',
      build: () {
        repository.shouldConflict = true;
        return ProfileChangeBloc(
          createRequestUseCase: CreateProfileChangeRequestUseCase(repository),
        );
      },
      act: (bloc) => bloc.add(
        const ProfileChangeRequestSubmitted(
          studentId: 'stu_1',
          address: '',
          allergies: 'Dị ứng đậu phộng',
          disease: '',
          emergencyContact: '',
        ),
      ),
      expect: () => [
        isA<ProfileChangeState>().having(
          (s) => s.isSubmitting,
          'isSubmitting',
          true,
        ),
        isA<ProfileChangeState>()
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              contains('chờ duyệt'),
            ),
      ],
    );
  });
}
