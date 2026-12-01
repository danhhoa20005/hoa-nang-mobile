import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_form_bloc.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';

class _MockLeaveRepo extends Mock implements LeaveRequestRepository {}

final _fixedNow = DateTime.utc(2026, 11, 30, 3);

const _lrPending = LeaveRequest(
  id: 'lr-1',
  studentId: 'stu-1',
  studentName: 'Bé Gia Hân',
  classroomId: 'cls-1',
  startDate: '2026-12-01',
  endDate: '2026-12-01',
  reason: 'Bé đi khám răng',
  status: 'pending',
);

const _lrApproved = LeaveRequest(
  id: 'lr-2',
  studentId: 'stu-2',
  studentName: 'Bé Minh Khôi',
  classroomId: 'cls-1',
  startDate: '2026-12-02',
  endDate: '2026-12-03',
  reason: 'Về quê thăm ông bà',
  status: 'approved',
);

final _validDraft = LeaveRequestDraft(
  studentId: 'stu-1',
  startDate: DateTime(2026, 12, 1),
  endDate: DateTime(2026, 12, 1),
  reason: 'Bé bị cảm nhẹ xin nghỉ',
);

void main() {
  late _MockLeaveRepo repo;

  setUpAll(() => registerFallbackValue(_validDraft));
  setUp(() => repo = _MockLeaveRepo());

  group('LeaveRequestListBloc', () {
    LeaveRequestListBloc build() => LeaveRequestListBloc(GetLeaveRequests(repo), clock: () => _fixedNow);

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'lọc đơn theo lớp giáo viên và lọc tiếp bằng chip trạng thái',
      setUp: () => when(
        () => repo.getLeaveRequests(
          status: any(named: 'status'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_lrPending, _lrApproved])),
      build: build,
      act: (b) async {
        b.add(const LeaveRequestListStarted(classroomId: 'cls-1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const LeaveRequestStatusFilterChanged('rejected'));
        b.add(const LeaveRequestStatusFilterChanged('approved'));
      },
      expect: () => [
        const LeaveRequestListState(status: LoadStatus.loading, classroomId: 'cls-1'),
        LeaveRequestListState(
          status: LoadStatus.success,
          classroomId: 'cls-1',
          allItems: const [_lrPending, _lrApproved],
          lastUpdated: _fixedNow,
        ),
        LeaveRequestListState(
          status: LoadStatus.empty,
          classroomId: 'cls-1',
          allItems: const [_lrPending, _lrApproved],
          statusFilter: 'rejected',
          lastUpdated: _fixedNow,
        ),
        LeaveRequestListState(
          status: LoadStatus.success,
          classroomId: 'cls-1',
          allItems: const [_lrPending, _lrApproved],
          statusFilter: 'approved',
          lastUpdated: _fixedNow,
        ),
      ],
    );

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'đổi bé hủy request cũ và bỏ qua response trễ (stale scope)',
      setUp: () {
        final slow = Completer<Result<List<LeaveRequest>>>();
        Cancellation? firstCancel;
        var calls = 0;
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          calls++;
          if (calls == 1) {
            firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
            return slow.future;
          }
          expect(firstCancel?.isCancelled, isTrue);
          if (!slow.isCompleted) slow.complete(const Result.success([_lrPending]));
          return Future.value(const Result.success([_lrApproved]));
        });
      },
      build: build,
      act: (b) async {
        b.add(const LeaveRequestListStarted(studentId: 'stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const LeaveRequestListStarted(studentId: 'stu-2'));
      },
      wait: const Duration(milliseconds: 40),
      expect: () => [
        const LeaveRequestListState(status: LoadStatus.loading, studentId: 'stu-1'),
        const LeaveRequestListState(status: LoadStatus.loading, studentId: 'stu-2'),
        LeaveRequestListState(
          status: LoadStatus.success,
          studentId: 'stu-2',
          allItems: const [_lrApproved],
          lastUpdated: _fixedNow,
        ),
      ],
    );

    blocTest<LeaveRequestListBloc, LeaveRequestListState>(
      'đổi chip lọc trong lúc đang tải không bị ghi đè khi response về',
      build: build,
      act: (b) async {
        final completer = Completer<Result<List<LeaveRequest>>>();
        when(
          () => repo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => completer.future);

        b.add(const LeaveRequestListStarted(classroomId: 'cls-1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const LeaveRequestStatusFilterChanged('pending'));
        await Future<void>.delayed(Duration.zero);
        completer.complete(const Result.success([_lrPending, _lrApproved]));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.statusFilter, 'pending');
        expect(b.state.visibleItems, const [_lrPending]);
      },
    );
  });

  group('LeaveRequestFormBloc', () {
    LeaveRequestFormBloc build() => LeaveRequestFormBloc(SubmitLeaveRequest(repo, clock: () => _fixedNow));

    blocTest<LeaveRequestFormBloc, LeaveRequestFormState>(
      '409 trùng ngày → failure giữ nguyên thông điệp server',
      setUp: () => when(() => repo.submitLeaveRequest(any())).thenAnswer(
        (_) async => const Result.failure(ConflictFailure(message: 'Đã có đơn chờ duyệt trong khoảng ngày này')),
      ),
      build: build,
      act: (b) => b.add(LeaveRequestSubmitted(_validDraft)),
      expect: () => [
        const LeaveRequestFormState(status: SubmitStatus.submitting),
        const LeaveRequestFormState(
          status: SubmitStatus.failure,
          failure: ConflictFailure(message: 'Đã có đơn chờ duyệt trong khoảng ngày này'),
        ),
      ],
    );

    blocTest<LeaveRequestFormBloc, LeaveRequestFormState>(
      'bấm gửi liên tiếp bị chặn bởi droppable',
      setUp: () => when(() => repo.submitLeaveRequest(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 25));
        return const Result.success(_lrPending);
      }),
      build: build,
      act: (b) {
        b
          ..add(LeaveRequestSubmitted(_validDraft))
          ..add(LeaveRequestSubmitted(_validDraft));
      },
      wait: const Duration(milliseconds: 70),
      verify: (_) => verify(() => repo.submitLeaveRequest(any())).called(1),
    );
  });
}
