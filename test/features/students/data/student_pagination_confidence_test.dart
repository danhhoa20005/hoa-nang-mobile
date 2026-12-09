import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/students/data/repositories/student_repository_impl.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _ApiClient extends Mock implements ApiClient {}

const _draft = CreateStudentInput(
  classroomId: 'fixture-class',
  fullName: 'Fixture child',
  birthDateIso: '2023-05-10',
  gender: 'male',
);
const _other = {'_id': 'fixture-other', 'fullName': 'Another child', 'classroomId': 'fixture-class'};
const _candidate = {
  '_id': 'fixture-created',
  'fullName': 'Fixture child',
  'classroomId': 'fixture-class',
  'birthDate': '2023-05-09T17:00:00.000Z',
  'gender': 'male',
};
const _unknown = TeacherStudentFormState(
  mode: TeacherStudentFormMode.create,
  step: TeacherStudentFormStep.preview,
  classroomId: 'fixture-class',
  createDraft: _draft,
  draftIdempotencyKey: 'fixture-existing-write-key',
  submitStatus: SubmitStatus.failure,
  submitFailure: TimeoutFailure(isMutation: true),
);

void main() {
  late _ApiClient client;
  late StudentRepositoryImpl repository;
  late Map<String, Object?> Function(int page) responseForPage;
  late List<int> requestedPages;
  late List<Cancellation?> cancellations;

  setUp(() {
    client = _ApiClient();
    repository = StudentRepositoryImpl(client);
    requestedPages = [];
    cancellations = [];
    when(
      () => client.get(
        ApiEndpoints.students,
        query: any(named: 'query'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) async {
      final query = invocation.namedArguments[#query] as Map<String, Object?>;
      final page = query['page']! as int;
      requestedPages.add(page);
      cancellations.add(invocation.namedArguments[#cancellation] as Cancellation?);
      return responseForPage(page);
    });
  });

  TeacherStudentFormBloc build() => TeacherStudentFormBloc(
    createStudent: CreateStudent(repository),
    updateStudent: UpdateStudentByTeacher(repository),
    getClassStudents: GetClassStudents(repository),
    getStudentDetail: GetStudentDetail(repository),
  );

  void expectNoCreate() {
    verifyNever(
      () => client.post(
        ApiEndpoints.students,
        body: any(named: 'body'),
        headers: any(named: 'headers'),
      ),
    );
  }

  final unverifiedResponses = <String, Map<String, Object?>>{
    'missing metadata': {
      'data': [_other],
    },
    'null metadata': {
      'data': [_other],
      'pagination': null,
    },
    'metadata of the wrong type': {
      'data': [_other],
      'pagination': 'complete',
    },
    'partial metadata': {
      'data': [_other],
      'pagination': {'page': 1, 'total': 1, 'totalPages': 1},
    },
    'fractional page metadata': {
      'data': [_other],
      'pagination': {'page': 1.5, 'limit': 100, 'total': 1, 'totalPages': 1},
    },
    'negative page metadata': {
      'data': [_other],
      'pagination': {'page': -1, 'limit': 100, 'total': 1, 'totalPages': 1},
    },
    'zero total contradicting returned items': {
      'data': [_other],
      'pagination': {'page': 1, 'limit': 100, 'total': 0, 'totalPages': 7},
    },
    'zero page size': {
      'data': [_other],
      'pagination': {'page': 1, 'limit': 0, 'total': 1, 'totalPages': 1},
    },
    'negative total pages': {
      'data': [_other],
      'pagination': {'page': 1, 'limit': 100, 'total': 1, 'totalPages': -1},
    },
    'non-numeric total': {
      'data': [_other],
      'pagination': {'page': 1, 'limit': 100, 'total': 'unknown', 'totalPages': 1},
    },
  };

  for (final entry in unverifiedResponses.entries) {
    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      '${entry.key} preserves list content but cannot unlock create reconciliation',
      setUp: () => responseForPage = (_) => entry.value,
      build: build,
      seed: () => _unknown,
      act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
      verify: (bloc) async {
        expect(bloc.state.hasUnknownWrite, isTrue);
        expect(bloc.state.isWriteLocked, isTrue);
        expect(bloc.state.isReconciling, isFalse);
        expect(bloc.state.submitFailure, const TimeoutFailure(isMutation: true));
        expect(bloc.state.reconcileCandidates, isEmpty);
        expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
        expect(requestedPages, [1]);
        expect(cancellations.single, isNotNull);
        // Ordinary list rendering keeps its existing tolerant mapping.
        final rendered = await repository.getClassStudents(classroomId: 'fixture-class', limit: 100);
        expect(rendered.isSuccess, isTrue);
        expect(rendered.valueOrNull!.items.single.id, 'fixture-other');
        expect(rendered.valueOrNull!.paginationVerified, isFalse);
        expectNoCreate();
      },
    );
  }

  for (final totalPages in [0, 1]) {
    blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
      'explicit empty pagination with totalPages $totalPages permits a same-key manual retry',
      setUp: () {
        responseForPage = (_) => {
          'data': <Object?>[],
          'pagination': {'page': 1, 'limit': 100, 'total': 0, 'totalPages': totalPages},
        };
      },
      build: build,
      seed: () => _unknown,
      act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
      verify: (bloc) async {
        expect(bloc.state.hasUnknownWrite, isFalse);
        expect(bloc.state.submitStatus, SubmitStatus.idle);
        expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
        expect(bloc.state.savedDetail, isNull);
        expect(requestedPages, [1]);
        final page = await repository.getClassStudents(classroomId: 'fixture-class', limit: 100);
        expect(page.valueOrNull!.paginationVerified, isTrue);
        expectNoCreate();
      },
    );
  }

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'explicit metadata on both pages finds a later candidate and keeps manual confirmation',
    setUp: () {
      responseForPage = (page) => {
        'data': [if (page == 1) _other else _candidate],
        'pagination': {'page': page, 'limit': 1, 'total': 2, 'totalPages': 2},
      };
    },
    build: build,
    seed: () => _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(requestedPages, [1, 2]);
      expect(cancellations, everyElement(isNotNull));
      expect(identical(cancellations[0], cancellations[1]), isTrue);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.reconcileCandidates.single.id, 'fixture-created');
      expect(bloc.state.savedDetail, isNull);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      expectNoCreate();
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a malformed terminal-page metadata cannot expose partial candidates',
    setUp: () {
      responseForPage = (page) => {
        'data': [if (page == 1) _candidate else _other],
        'pagination': {'page': page, 'limit': 1, 'total': 2, if (page == 1) 'totalPages': 2},
      };
    },
    build: build,
    seed: () => _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(requestedPages, [1, 2]);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.reconcileCandidates, isEmpty);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      expectNoCreate();
    },
  );
}
