import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/profile_requests/domain/entities/profile_change_request.dart';
import 'package:school_mobile/features/profile_requests/domain/repositories/profile_request_repository.dart';
import 'package:school_mobile/features/profile_requests/domain/usecases/profile_request_usecases.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_request_form_bloc.dart';
import 'package:school_mobile/features/profile_requests/presentation/bloc/profile_requests_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockProfileRepo extends Mock implements ProfileRequestRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

final _now = DateTime(2026, 11, 30, 10, 0);

const _req = ProfileChangeRequest(
  id: 'r1',
  studentId: 's1',
  studentName: 'Bé A',
  changes: [ProfileChangeEntry(field: 'address', displayValue: 'Mới')],
  status: 'pending',
);

const _baseline = StudentDetail(
  summary: StudentSummary(id: 's1', fullName: 'Bé A'),
  address: 'Cũ',
  bloodType: 'O+',
);

const _baselineB = StudentDetail(
  summary: StudentSummary(id: 's2', fullName: 'Bé B'),
  address: 'Nhà Bé B',
  bloodType: 'A+',
);

void main() {
  late _MockProfileRepo profileRepo;
  late _MockStudentRepo studentRepo;

  setUp(() {
    profileRepo = _MockProfileRepo();
    studentRepo = _MockStudentRepo();
  });

  group('ProfileRequestsBloc', () {
    ProfileRequestsBloc build() => ProfileRequestsBloc(GetProfileChangeRequests(profileRepo), clock: () => _now);

    blocTest<ProfileRequestsBloc, ProfileRequestsState>(
      'tải danh sách thành công và lọc đúng con',
      setUp: () => when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_req])),
      build: build,
      act: (b) => b.add(const ProfileRequestsLoaded('s1')),
      expect: () => [
        const ProfileRequestsState(status: LoadStatus.loading, studentId: 's1'),
        ProfileRequestsState(status: LoadStatus.success, studentId: 's1', requests: const [_req], lastUpdated: _now),
      ],
    );

    blocTest<ProfileRequestsBloc, ProfileRequestsState>(
      'rỗng → empty',
      setUp: () => when(
        () => profileRepo.getRequests(
          studentId: 's1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const ProfileRequestsLoaded('s1')),
      expect: () => [
        const ProfileRequestsState(status: LoadStatus.loading, studentId: 's1'),
        ProfileRequestsState(status: LoadStatus.empty, studentId: 's1', lastUpdated: _now),
      ],
    );

    blocTest<ProfileRequestsBloc, ProfileRequestsState>(
      'STT 19.2: tải kèm currentStudent từ GetStudentDetail để đối chiếu cũ/mới',
      setUp: () {
        when(
          () => profileRepo.getRequests(
            studentId: 's1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_req]));
        when(
          () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success(_baseline));
      },
      build: () => ProfileRequestsBloc(
        GetProfileChangeRequests(profileRepo),
        getStudentDetail: GetStudentDetail(studentRepo),
        clock: () => _now,
      ),
      act: (b) => b.add(const ProfileRequestsLoaded('s1')),
      expect: () => [
        const ProfileRequestsState(status: LoadStatus.loading, studentId: 's1'),
        ProfileRequestsState(
          status: LoadStatus.success,
          studentId: 's1',
          requests: const [_req],
          currentStudent: _baseline,
          lastUpdated: _now,
        ),
      ],
    );
  });

  group('ProfileRequestFormBloc', () {
    ProfileRequestFormBloc build() => ProfileRequestFormBloc(
      getStudentDetail: GetStudentDetail(studentRepo),
      createRequest: CreateProfileChangeRequest(profileRepo),
    );

    blocTest<ProfileRequestFormBloc, ProfileRequestFormState>(
      'không đổi trường nào → lỗi NO_CHANGES và không gọi API',
      build: build,
      seed: () =>
          const ProfileRequestFormState(prefillStatus: LoadStatus.success, studentId: 's1', baseline: _baseline),
      act: (b) => b.add(
        const ProfileRequestFormSubmitted(
          studentId: 's1',
          input: ProfileChangeFormInput(
            address: 'Cũ',
            bloodType: 'O+',
            allergiesRaw: '',
            diseaseNote: '',
            emergencyName: '',
            emergencyPhone: '',
            authorizedPickers: [],
          ),
        ),
      ),
      expect: () => [
        const ProfileRequestFormState(
          prefillStatus: LoadStatus.success,
          studentId: 's1',
          baseline: _baseline,
          submitStatus: SubmitStatus.submitting,
        ),
        const ProfileRequestFormState(
          prefillStatus: LoadStatus.success,
          studentId: 's1',
          baseline: _baseline,
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(code: 'NO_CHANGES'),
        ),
      ],
      verify: (_) => verifyNever(
        () => profileRepo.createRequest(
          studentId: any(named: 'studentId'),
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ),
    );

    blocTest<ProfileRequestFormBloc, ProfileRequestFormState>(
      'bấm gửi liên tục chỉ gọi createRequest 1 lần (droppable) và chỉ gửi trường thay đổi',
      setUp: () =>
          when(
            () => profileRepo.createRequest(
              studentId: 's1',
              changes: {'address': 'Địa chỉ mới'},
              cancellation: any(named: 'cancellation'),
            ),
          ).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 25));
            return const Result.success(_req);
          }),
      build: build,
      seed: () =>
          const ProfileRequestFormState(prefillStatus: LoadStatus.success, studentId: 's1', baseline: _baseline),
      act: (b) {
        const ev = ProfileRequestFormSubmitted(
          studentId: 's1',
          input: ProfileChangeFormInput(
            address: 'Địa chỉ mới',
            bloodType: 'O+',
            allergiesRaw: '',
            diseaseNote: '',
            emergencyName: '',
            emergencyPhone: '',
            authorizedPickers: [],
          ),
        );
        b
          ..add(ev)
          ..add(ev);
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: {'address': 'Địa chỉ mới'},
          cancellation: any(named: 'cancellation'),
        ),
      ).called(1),
    );

    test('P1-11 SECURITY: đổi sang trẻ B khi submit trẻ A đang bay → không phát success lên trẻ B', () async {
      final submitCompleter = Completer<Result<ProfileChangeRequest>>();
      when(
        () => profileRepo.createRequest(
          studentId: 's1',
          changes: {'address': 'Địa chỉ mới A'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => submitCompleter.future);
      when(
        () => studentRepo.getStudentDetail('s2', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_baselineB));
      when(
        () => studentRepo.getStudentDetail('s1', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success(_baseline));

      final bloc = build();
      bloc.add(const ProfileRequestFormStarted('s1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.studentId, 's1');

      bloc.add(
        const ProfileRequestFormSubmitted(
          studentId: 's1',
          input: ProfileChangeFormInput(
            address: 'Địa chỉ mới A',
            bloodType: 'O+',
            allergiesRaw: '',
            diseaseNote: '',
            emergencyName: '',
            emergencyPhone: '',
            authorizedPickers: [],
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      // Chuyển sang trẻ B trước khi API submit trẻ A trả về.
      bloc.add(const ProfileRequestFormStarted('s2'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.studentId, 's2');
      expect(bloc.state.submitStatus, SubmitStatus.idle);

      // API submit trẻ A trả về muộn -> tuyệt đối không chuyển submitStatus của trẻ B thành success.
      submitCompleter.complete(const Result.success(_req));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.studentId, 's2');
      expect(bloc.state.baseline, _baselineB);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      await bloc.close();
    });

    blocTest<ProfileRequestFormBloc, ProfileRequestFormState>(
      'P1-01: từ chối biển số vượt quá 20 ký tự với INVALID_PICKERS',
      build: build,
      seed: () =>
          const ProfileRequestFormState(prefillStatus: LoadStatus.success, studentId: 's1', baseline: _baseline),
      act: (b) => b.add(
        const ProfileRequestFormSubmitted(
          studentId: 's1',
          input: ProfileChangeFormInput(
            address: 'Cũ',
            bloodType: 'O+',
            allergiesRaw: '',
            diseaseNote: '',
            emergencyName: '',
            emergencyPhone: '',
            authorizedPickers: [EditablePickerInput(fullName: 'Ông Nội', vehiclePlate: '123456789012345678901')],
          ),
        ),
      ),
      expect: () => [
        const ProfileRequestFormState(
          prefillStatus: LoadStatus.success,
          studentId: 's1',
          baseline: _baseline,
          submitStatus: SubmitStatus.submitting,
        ),
        const ProfileRequestFormState(
          prefillStatus: LoadStatus.success,
          studentId: 's1',
          baseline: _baseline,
          submitStatus: SubmitStatus.failure,
          submitFailure: ValidationFailure(code: 'INVALID_PICKERS'),
        ),
      ],
    );

    blocTest<ProfileRequestFormBloc, ProfileRequestFormState>(
      'STATE-03: bỏ qua submit sau khi đã SubmitStatus.success',
      build: build,
      seed: () => const ProfileRequestFormState(
        prefillStatus: LoadStatus.success,
        studentId: 's1',
        baseline: _baseline,
        submitStatus: SubmitStatus.success,
      ),
      act: (b) => b.add(
        const ProfileRequestFormSubmitted(
          studentId: 's1',
          input: ProfileChangeFormInput(
            address: 'Địa chỉ mới',
            bloodType: 'O+',
            allergiesRaw: '',
            diseaseNote: '',
            emergencyName: '',
            emergencyPhone: '',
            authorizedPickers: [],
          ),
        ),
      ),
      expect: () => const <ProfileRequestFormState>[],
      verify: (_) => verifyNever(
        () => profileRepo.createRequest(
          studentId: any(named: 'studentId'),
          changes: any(named: 'changes'),
          cancellation: any(named: 'cancellation'),
        ),
      ),
    );
  });
}
