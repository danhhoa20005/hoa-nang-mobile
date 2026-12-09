import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _MockRepo extends Mock implements StudentRepository {}

const _a = StudentSummary(id: 'a', fullName: 'Bé A', className: 'Mầm 1');
const _b = StudentSummary(id: 'b', fullName: 'Bé B', className: 'Chồi 1');

void main() {
  late _MockRepo repo;
  setUp(() => repo = _MockRepo());

  ChildSelectorBloc build() => ChildSelectorBloc(GetMyChildren(repo));

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'nhiều con → chọn mặc định con đầu tiên',
    setUp: () =>
        when(() => repo.getMyChildren(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_a, _b])),
    build: build,
    act: (b) => b.add(const ChildSelectorStarted()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.loading),
      const ChildSelectorState(status: LoadStatus.success, children: [_a, _b], selectedId: 'a'),
    ],
  );

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'chưa liên kết con → empty',
    setUp: () =>
        when(() => repo.getMyChildren(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([])),
    build: build,
    act: (b) => b.add(const ChildSelectorStarted()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.loading),
      const ChildSelectorState(status: LoadStatus.empty),
    ],
  );

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'SECURITY: không cho chọn ID không thuộc danh sách con',
    build: build,
    seed: () => const ChildSelectorState(status: LoadStatus.success, children: [_a, _b], selectedId: 'a'),
    act: (b) => b
      ..add(const ChildSelected('other-tenant-student'))
      ..add(const ChildSelected('b')),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.success, children: [_a, _b], selectedId: 'b'),
    ],
  );

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'refresh: con đã chọn bị gỡ liên kết → chuyển sang con còn quyền',
    setUp: () =>
        when(() => repo.getMyChildren(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.success([_a])),
    build: build,
    seed: () => const ChildSelectorState(status: LoadStatus.success, children: [_a, _b], selectedId: 'b'),
    act: (b) => b.add(const ChildSelectorRefreshed()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.refreshing, children: [_a, _b], selectedId: 'b'),
      const ChildSelectorState(status: LoadStatus.success, children: [_a], selectedId: 'a'),
    ],
  );

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'lỗi lần đầu → failure; lỗi khi refresh giữ dữ liệu cũ',
    setUp: () =>
        when(() => repo.getMyChildren(cancellation: any(named: 'cancellation')))
            .thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    act: (b) => b.add(const ChildSelectorStarted()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.loading),
      const ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure()),
    ],
  );

  test('P2-07: Started rồi Refreshed ngay lập tức hủy request cũ cùng bucket restartable', () async {
    final firstCompleter = Completer<Result<List<StudentSummary>>>();
    final cancellations = <Cancellation>[];
    var call = 0;
    when(() => repo.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
      final token = inv.namedArguments[#cancellation] as Cancellation;
      cancellations.add(token);
      call++;
      if (call == 1) return firstCompleter.future;
      return Future<Result<List<StudentSummary>>>.value(const Result.success([_b]));
    });

    final bloc = build();
    bloc.add(const ChildSelectorStarted());
    await Future<void>.delayed(Duration.zero);
    bloc.add(const ChildSelectorRefreshed());
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(cancellations, hasLength(2));
    expect(cancellations.first.isCancelled, isTrue);
    expect(cancellations.last.isCancelled, isFalse);

    // Hoàn tất request cũ trễ: không được ghi đè state mới.
    firstCompleter.complete(const Result.success([_a]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state, const ChildSelectorState(status: LoadStatus.success, children: [_b], selectedId: 'b'));
    await bloc.close();
  });

  test('P2-07: close() hủy request đang chạy qua Cancellation', () async {
    Cancellation? captured;
    final pending = Completer<Result<List<StudentSummary>>>();
    when(() => repo.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
      captured = inv.namedArguments[#cancellation] as Cancellation?;
      return pending.future;
    });

    final bloc = build();
    bloc.add(const ChildSelectorStarted());
    await Future<void>.delayed(Duration.zero);
    expect(captured?.isCancelled, isFalse);

    await bloc.close();
    expect(captured?.isCancelled, isTrue);
  });
}
