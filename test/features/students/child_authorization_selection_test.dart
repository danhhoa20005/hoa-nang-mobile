import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';
import 'package:school_mobile/features/students/presentation/bloc/child_selector_bloc.dart';

class _StudentRepository extends Mock implements StudentRepository {}

const _a = StudentSummary(id: 'child-a', fullName: 'Fixture A');
const _b = StudentSummary(id: 'child-b', fullName: 'Fixture B');
const _scope = ChildSelectorAuthorizationChanged(allowedStudentIds: {'child-a', 'child-b'});
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  test('SEC-01: revalidation hides old data and restores the selected child if still authorized', () async {
    final repository = _StudentRepository();
    when(() => repository.getMyChildren(cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => const Result.success([_a, _b]));
    final bloc = ChildSelectorBloc(GetMyChildren(repository));
    addTearDown(bloc.close);
    bloc.add(_scope);
    await _flush();
    bloc.add(const ChildSelected('child-b'));
    await _flush();
    expect(bloc.state.selectedId, 'child-b');
    bloc.add(_scope);
    await _flush();
    expect(bloc.state.selectedId, 'child-b');
  });

  test(
    'SEC-01: failed revalidation retains no child data but a successful explicit retry preserves selection',
    () async {
      final repository = _StudentRepository();
      var calls = 0;
      when(() => repository.getMyChildren(cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
        calls++;
        return calls == 2 ? const Result.failure(NetworkFailure()) : const Result.success([_a, _b]);
      });
      final bloc = ChildSelectorBloc(GetMyChildren(repository));
      addTearDown(bloc.close);
      bloc.add(_scope);
      await _flush();
      bloc.add(const ChildSelected('child-b'));
      await _flush();
      bloc.add(_scope);
      await _flush();
      expect(bloc.state.children, isEmpty);
      expect(bloc.state.selectedId, isNull);
      bloc.add(const ChildSelectorStarted());
      await _flush();
      expect(bloc.state.selectedId, 'child-b');
    },
  );
}
