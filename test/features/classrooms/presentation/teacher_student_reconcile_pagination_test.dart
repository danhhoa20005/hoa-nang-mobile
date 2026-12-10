import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _StudentRepository extends Mock implements StudentRepository {}

const _draft = CreateStudentInput(
  classroomId: 'fixture-class-a',
  fullName: 'Fixture student',
  birthDateIso: '2023-05-10',
  gender: 'male',
);
const _codedDraft = CreateStudentInput(
  classroomId: 'fixture-class-a',
  fullName: 'Fixture student',
  birthDateIso: '2023-05-10',
  gender: 'male',
  studentCode: 'FIXTURE-001',
);
const _other = StudentSummary(id: 'fixture-other', fullName: 'Another fixture', classroomId: 'fixture-class-a');
final _candidate = StudentSummary(
  id: 'fixture-created',
  fullName: 'Fixture student',
  studentCode: 'FIXTURE-001',
  classroomId: 'fixture-class-a',
  birthDate: DateTime.utc(2023, 5, 9, 17),
  gender: 'male',
);

TeacherStudentFormState _unknown({CreateStudentInput draft = _draft}) => TeacherStudentFormState(
  mode: TeacherStudentFormMode.create,
  step: TeacherStudentFormStep.preview,
  classroomId: 'fixture-class-a',
  createDraft: draft,
  draftIdempotencyKey: 'fixture-existing-write-key',
  submitStatus: SubmitStatus.failure,
  submitFailure: const TimeoutFailure(isMutation: true),
);
Future<void> _flush() => Future<void>.delayed(Duration.zero);

void main() {
  late _StudentRepository repository;
  late List<int> pages;
  late List<Cancellation?> cancellations;
  late Future<Result<StudentPage>> Function(int page) readPage;

  setUpAll(() {
    registerFallbackValue(_draft);
  });

  setUp(() {
    repository = _StudentRepository();
    pages = [];
    cancellations = [];
    when(
      () => repository.getClassStudents(
        classroomId: 'fixture-class-a',
        search: any(named: 'search'),
        page: any(named: 'page'),
        limit: 100,
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((invocation) {
      final page = invocation.namedArguments[#page] as int;
      pages.add(page);
      cancellations.add(invocation.namedArguments[#cancellation] as Cancellation?);
      return readPage(page);
    });
    when(() => repository.getStudentDetail('fixture-created', cancellation: any(named: 'cancellation')))
        .thenAnswer((_) async => Result.success(StudentDetail(summary: _candidate)));
  });

  TeacherStudentFormBloc build() => TeacherStudentFormBloc(
    createStudent: CreateStudent(repository),
    updateStudent: UpdateStudentByTeacher(repository),
    getClassStudents: GetClassStudents(repository),
    getStudentDetail: GetStudentDetail(repository),
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a domain page with no verified metadata cannot unlock the original draft',
    setUp: () {
      readPage = (_) async => const Result.success(StudentPage(items: [], page: 1, hasMore: false, total: 0));
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isWriteLocked, isTrue);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'reconciliation finds an exact manual code on page 2 without another create',
    setUp: () {
      readPage = (page) async => Result.success(
        StudentPage(
          paginationVerified: true,
          items: page == 1 ? [_other] : [_candidate],
          page: page,
          hasMore: page == 1,
          total: 2,
        ),
      );
    },
    build: build,
    seed: () => _unknown(draft: _codedDraft),
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.submitStatus, SubmitStatus.success);
      expect(bloc.state.savedDetail?.summary.id, 'fixture-created');
      expect(cancellations, everyElement(isNotNull));
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a name/date candidate on a later page stays locked for explicit teacher confirmation',
    setUp: () {
      readPage = (page) async => Result.success(
        StudentPage(
          paginationVerified: true,
          items: page == 1 ? [_other] : [_candidate],
          page: page,
          hasMore: page == 1,
          total: 2,
        ),
      );
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isWriteLocked, isTrue);
      expect(bloc.state.savedDetail, isNull);
      expect(bloc.state.reconcileCandidates, [_candidate]);
      verifyNever(() => repository.getStudentDetail(any(), cancellation: any(named: 'cancellation')));
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a failed later page cannot unlock the write or expose a partial candidate list as complete',
    setUp: () {
      readPage = (page) async => page == 1
          ? Result.success(StudentPage(paginationVerified: true, items: [_candidate], page: 1, hasMore: true, total: 2))
          : const Result.failure(NetworkFailure());
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.submitFailure, const TimeoutFailure(isMutation: true));
      expect(bloc.state.reconcileCandidates, isEmpty);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'no match unlocks only after all pages finish and never automatically submits again',
    setUp: () {
      readPage = (page) async => Result.success(
        StudentPage(
          paginationVerified: true,
          items: page == 1 ? [_other] : const [],
          page: page,
          hasMore: page == 1,
          total: 1,
        ),
      );
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.hasUnknownWrite, isFalse);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      expect(bloc.state.savedDetail, isNull);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'an advertised total that is not fully read keeps the original draft locked',
    setUp: () {
      readPage = (page) async => Result.success(
        StudentPage(
          paginationVerified: true,
          items: page == 1 ? [_other] : const [],
          page: page,
          hasMore: page == 1,
          total: 2,
        ),
      );
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.draftIdempotencyKey, 'fixture-existing-write-key');
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'an unbounded hasMore response reaches a read budget without claiming no match',
    setUp: () {
      readPage = (page) async => Result.success(
        StudentPage(
          paginationVerified: true,
          items: [StudentSummary(id: 'fixture-$page', fullName: 'Another fixture')],
          page: page,
          hasMore: true,
          total: 10001,
        ),
      );
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, orderedEquals(List.generate(100, (index) => index + 1)));
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.reconcileCandidates, isEmpty);
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a failed refresh removes old candidates without allowing a distinct-child bypass',
    setUp: () {
      readPage = (_) async => const Result.failure(NetworkFailure());
    },
    build: build,
    seed: () => _unknown().copyWith(clearSubmitFailure: true, reconcileCandidates: [_candidate]),
    act: (bloc) async {
      bloc.add(const TeacherStudentFormReconcileRequested());
      await _flush();
      bloc.add(const TeacherStudentFormReconcileDistinctConfirmed());
    },
    verify: (bloc) {
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.reconcileCandidates, isEmpty);
      verifyNever(() => repository.createStudent(any()));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'non-progressing page metadata cannot manufacture a no-match result',
    setUp: () {
      readPage = (_) async => const Result.success(
        StudentPage(paginationVerified: true, items: [_other], page: 1, hasMore: true, total: 2),
      );
    },
    build: build,
    seed: _unknown,
    act: (bloc) => bloc.add(const TeacherStudentFormReconcileRequested()),
    verify: (bloc) {
      expect(pages, [1, 2]);
      expect(bloc.state.hasUnknownWrite, isTrue);
      expect(bloc.state.isReconciling, isFalse);
      expect(bloc.state.savedDetail, isNull);
      verifyNever(() => repository.createStudent(any()));
    },
  );

  late Completer<Result<StudentPage>> pendingPage;
  void gateSecondPage() {
    pendingPage = Completer<Result<StudentPage>>();
    readPage = (page) => page == 1
        ? Future.value(
            const Result.success(
              StudentPage(paginationVerified: true, items: [_other], page: 1, hasMore: true, total: 2),
            ),
          )
        : pendingPage.future;
  }

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'a new form scope cancels later-page reads and ignores their late result',
    setUp: gateSecondPage,
    build: build,
    seed: () => _unknown(draft: _codedDraft),
    act: (bloc) async {
      bloc.add(const TeacherStudentFormReconcileRequested());
      await _flush();
      expect(pages, [1, 2]);
      bloc.add(const TeacherStudentFormCreateStarted(classroomId: 'fixture-class-b'));
      await _flush();
      expect(cancellations.last!.isCancelled, isTrue);
      pendingPage.complete(
        Result.success(StudentPage(paginationVerified: true, items: [_candidate], page: 2, hasMore: false, total: 2)),
      );
      await _flush();
    },
    verify: (bloc) {
      expect(bloc.state.classroomId, 'fixture-class-b');
      expect(bloc.state.savedDetail, isNull);
      expect(bloc.state.submitStatus, SubmitStatus.idle);
      verifyNever(() => repository.getStudentDetail(any(), cancellation: any(named: 'cancellation')));
    },
  );

  blocTest<TeacherStudentFormBloc, TeacherStudentFormState>(
    'closing the form cancels paged reconciliation without emitting a late success',
    setUp: gateSecondPage,
    build: build,
    seed: () => _unknown(draft: _codedDraft),
    act: (bloc) async {
      bloc.add(const TeacherStudentFormReconcileRequested());
      await _flush();
      expect(pages, [1, 2]);
      final closing = bloc.close();
      expect(cancellations.last!.isCancelled, isTrue);
      pendingPage.complete(
        Result.success(StudentPage(paginationVerified: true, items: [_candidate], page: 2, hasMore: false, total: 2)),
      );
      await closing;
    },
    verify: (bloc) {
      expect(bloc.state.savedDetail, isNull);
      expect(bloc.state.submitStatus, isNot(SubmitStatus.success));
      verifyNever(() => repository.createStudent(any()));
    },
  );
}
