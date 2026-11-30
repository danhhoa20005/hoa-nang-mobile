import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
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
    setUp: () => when(
      () => repo.getMyChildren(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_a, _b])),
    build: build,
    act: (b) => b.add(const ChildSelectorStarted()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.loading),
      const ChildSelectorState(status: LoadStatus.success, children: [_a, _b], selectedId: 'a'),
    ],
  );

  blocTest<ChildSelectorBloc, ChildSelectorState>(
    'chưa liên kết con → empty',
    setUp: () => when(
      () => repo.getMyChildren(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([])),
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
    setUp: () => when(
      () => repo.getMyChildren(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.success([_a])),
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
    setUp: () => when(
      () => repo.getMyChildren(cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
    build: build,
    act: (b) => b.add(const ChildSelectorStarted()),
    expect: () => [
      const ChildSelectorState(status: LoadStatus.loading),
      const ChildSelectorState(status: LoadStatus.failure, failure: NetworkFailure()),
    ],
  );
}
