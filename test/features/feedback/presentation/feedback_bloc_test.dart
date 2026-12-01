import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/feedback/domain/entities/parent_feedback.dart';
import 'package:school_mobile/features/feedback/domain/repositories/feedback_repository.dart';
import 'package:school_mobile/features/feedback/domain/usecases/feedback_usecases.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_form_bloc.dart';
import 'package:school_mobile/features/feedback/presentation/bloc/feedback_list_bloc.dart';

class _MockFeedbackRepo extends Mock implements FeedbackRepository {}

const _item1 = ParentFeedback(
  id: 'fb-1',
  studentId: 'stu-1',
  subject: 'Tiêu đề 1',
  message: 'Nội dung góp ý số một hợp lệ.',
  category: FeedbackCategory.general,
  status: 'pending',
);

const _item2 = ParentFeedback(
  id: 'fb-2',
  studentId: 'stu-2',
  subject: 'Tiêu đề bé 2',
  message: 'Nội dung góp ý của bé thứ hai.',
  category: FeedbackCategory.service,
  status: 'responded',
  response: 'Đã phản hồi',
);

const _validDraft = FeedbackDraft(
  studentId: 'stu-1',
  category: FeedbackCategory.general,
  subject: 'Đề xuất mới',
  message: 'Nội dung góp ý đủ mười ký tự trở lên.',
);

void main() {
  late _MockFeedbackRepo repo;

  setUpAll(() => registerFallbackValue(_validDraft));

  setUp(() => repo = _MockFeedbackRepo());

  group('FeedbackListBloc', () {
    FeedbackListBloc build() => FeedbackListBloc(GetFeedback(repo));

    blocTest<FeedbackListBloc, FeedbackListState>(
      'tải thành công có dữ liệu → loading → success',
      setUp: () => when(
        () => repo.getFeedback(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([_item1])),
      build: build,
      act: (b) => b.add(const FeedbackListStarted('stu-1')),
      expect: () => [
        const FeedbackListState(status: LoadStatus.loading, studentId: 'stu-1'),
        isA<FeedbackListState>()
            .having((s) => s.status, 'status', LoadStatus.success)
            .having((s) => s.studentId, 'studentId', 'stu-1')
            .having((s) => s.items, 'items', [_item1])
            .having((s) => s.lastUpdated, 'lastUpdated', isNotNull),
      ],
    );

    blocTest<FeedbackListBloc, FeedbackListState>(
      'danh sách rỗng → loading → empty',
      setUp: () => when(
        () => repo.getFeedback(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const FeedbackListStarted('stu-1')),
      expect: () => [
        const FeedbackListState(status: LoadStatus.loading, studentId: 'stu-1'),
        isA<FeedbackListState>().having((s) => s.status, 'status', LoadStatus.empty),
      ],
    );

    blocTest<FeedbackListBloc, FeedbackListState>(
      'lỗi lần đầu → failure',
      setUp: () => when(
        () => repo.getFeedback(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      act: (b) => b.add(const FeedbackListStarted('stu-1')),
      expect: () => [
        const FeedbackListState(status: LoadStatus.loading, studentId: 'stu-1'),
        const FeedbackListState(status: LoadStatus.failure, studentId: 'stu-1', failure: NetworkFailure()),
      ],
    );

    blocTest<FeedbackListBloc, FeedbackListState>(
      'lỗi khi refresh giữ dữ liệu cũ và gắn failure cho SnackBar',
      setUp: () => when(
        () => repo.getFeedback(
          studentId: 'stu-1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const FeedbackListState(status: LoadStatus.success, studentId: 'stu-1', items: [_item1]),
      act: (b) => b.add(const FeedbackListRefreshed()),
      expect: () => [
        const FeedbackListState(status: LoadStatus.refreshing, studentId: 'stu-1', items: [_item1]),
        const FeedbackListState(
          status: LoadStatus.success,
          studentId: 'stu-1',
          items: [_item1],
          failure: NetworkFailure(),
        ),
      ],
    );

    blocTest<FeedbackListBloc, FeedbackListState>(
      'đổi con hủy request cũ (restartable + Cancellation) và không ghi đè dữ liệu bé cũ',
      setUp: () {
        final slowChild1 = Completer<Result<List<ParentFeedback>>>();
        Cancellation? firstCancel;
        when(
          () => repo.getFeedback(
            studentId: 'stu-1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((inv) {
          firstCancel = inv.namedArguments[#cancellation] as Cancellation?;
          return slowChild1.future;
        });
        when(
          () => repo.getFeedback(
            studentId: 'stu-2',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async {
          expect(firstCancel?.isCancelled, isTrue);
          // Hoàn tất request cũ sau khi request mới bắt đầu → phải bị bỏ qua.
          if (!slowChild1.isCompleted) slowChild1.complete(const Result.success([_item1]));
          return const Result.success([_item2]);
        });
      },
      build: build,
      act: (b) async {
        b.add(const FeedbackListStarted('stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const FeedbackListStarted('stu-2'));
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [
        const FeedbackListState(status: LoadStatus.loading, studentId: 'stu-1'),
        const FeedbackListState(status: LoadStatus.loading, studentId: 'stu-2'),
        isA<FeedbackListState>()
            .having((s) => s.status, 'status', LoadStatus.success)
            .having((s) => s.studentId, 'studentId', 'stu-2')
            .having((s) => s.items, 'items', [_item2]),
      ],
    );
  });

  group('FeedbackFormBloc', () {
    FeedbackFormBloc build() => FeedbackFormBloc(SubmitFeedback(repo));

    blocTest<FeedbackFormBloc, FeedbackFormState>(
      'gửi hợp lệ → submitting → success',
      setUp: () => when(() => repo.submitFeedback(any())).thenAnswer((_) async => const Result.success(_item1)),
      build: build,
      act: (b) => b.add(const FeedbackSubmitted(_validDraft)),
      expect: () => [
        const FeedbackFormState(status: SubmitStatus.submitting),
        const FeedbackFormState(status: SubmitStatus.success),
      ],
    );

    blocTest<FeedbackFormBloc, FeedbackFormState>(
      'gửi thất bại → submitting → failure',
      setUp: () =>
          when(() => repo.submitFeedback(any())).thenAnswer((_) async => const Result.failure(ServerFailure())),
      build: build,
      act: (b) => b.add(const FeedbackSubmitted(_validDraft)),
      expect: () => [
        const FeedbackFormState(status: SubmitStatus.submitting),
        const FeedbackFormState(status: SubmitStatus.failure, failure: ServerFailure()),
      ],
    );

    blocTest<FeedbackFormBloc, FeedbackFormState>(
      'bấm gửi liên tiếp chỉ gọi repository một lần (droppable)',
      setUp: () => when(() => repo.submitFeedback(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        return const Result.success(_item1);
      }),
      build: build,
      act: (b) {
        b
          ..add(const FeedbackSubmitted(_validDraft))
          ..add(const FeedbackSubmitted(_validDraft));
      },
      wait: const Duration(milliseconds: 80),
      verify: (_) => verify(() => repo.submitFeedback(any())).called(1),
    );
  });
}
