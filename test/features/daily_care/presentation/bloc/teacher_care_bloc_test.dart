import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/cancellation.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/teacher_care_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

const _today = '2026-11-30';
final _now = DateTime(2026, 11, 30, 15, 0);

const _students = [
  StudentSummary(id: 's1', fullName: 'Bé Gia Hân', classroomId: 'c1', className: 'Mầm 1'),
  StudentSummary(id: 's2', fullName: 'Bé Minh Khang', classroomId: 'c1', className: 'Mầm 1'),
];

const _studentPage = StudentPage(items: _students, page: 1, hasMore: false, total: 2);

void main() {
  late _MockCareRepo careRepo;
  late _MockStudentRepo studentRepo;

  setUpAll(() {
    registerFallbackValue(const CareReportDraft(classroomId: 'c1', dateKey: _today));
  });

  setUp(() {
    careRepo = _MockCareRepo();
    studentRepo = _MockStudentRepo();
  });

  TeacherCareBloc build() => TeacherCareBloc(
    getReports: GetClassCareReports(careRepo),
    saveReport: SaveClassCareReport(careRepo, today: () => _today),
    getStudents: GetClassStudents(studentRepo),
    today: () => _today,
    now: () => _now,
  );

  void stubLoadClass(String cid, {List<ClassCareReport> reports = const []}) {
    when(
      () => careRepo.getClassCareReports(cid, cancellation: any(named: 'cancellation')),
    ).thenAnswer((_) async => Result.success(reports));
    when(
      () => studentRepo.getClassStudents(
        classroomId: cid,
        search: any(named: 'search'),
        page: any(named: 'page'),
        cancellation: any(named: 'cancellation'),
      ),
    ).thenAnswer((_) async => const Result.success(_studentPage));
  }

  group('TeacherCareBloc', () {
    blocTest<TeacherCareBloc, TeacherCareState>(
      'lưu ý riêng gắn đúng studentId thuộc lớp và bỏ qua studentId ngoài lớp',
      setUp: () {
        stubLoadClass('c1');
        when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) async => const Result.success('Đã gửi'));
      },
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b
          ..add(const TeacherCareFieldChanged(CareField.activities, 'Vẽ tranh'))
          ..add(const TeacherCareNoteChanged('s1', 'Uống đủ nước'))
          ..add(const TeacherCareNoteChanged('other_class_student', 'Không được gửi'))
          ..add(const TeacherCareSubmitted());
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        final captured = verify(() => careRepo.saveClassCareReport(captureAny())).captured.single as CareReportDraft;
        expect(captured.notes, {'s1': 'Uống đủ nước'});
        expect(captured.nonEmptyNotes.single.studentId, 's1');
        expect(captured.nonEmptyNotes.single.note, 'Uống đủ nước');
      },
    );

    blocTest<TeacherCareBloc, TeacherCareState>(
      'server trả 500 → submitStatus=failure, KHÔNG báo thành công và giữ trạng thái chưa lưu',
      setUp: () {
        stubLoadClass('c1');
        when(
          () => careRepo.saveClassCareReport(any()),
        ).thenAnswer((_) async => const Result.failure(ServerFailure(statusCode: 500, message: 'Lỗi server')));
      },
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b
          ..add(const TeacherCareFieldChanged(CareField.meals, 'Ăn hết'))
          ..add(const TeacherCareSubmitted());
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.failure);
        expect(b.state.submitFailure, isA<ServerFailure>());
        expect(b.state.isDirty, isTrue);
      },
    );

    blocTest<TeacherCareBloc, TeacherCareState>(
      'bấm gửi liên tục bị chặn bởi droppable (chỉ gọi saveClassCareReport 1 lần)',
      setUp: () {
        stubLoadClass('c1');
        when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
          return const Result.success('OK');
        });
      },
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b
          ..add(const TeacherCareFieldChanged(CareField.health, 'Tốt'))
          ..add(const TeacherCareSubmitted())
          ..add(const TeacherCareSubmitted());
      },
      wait: const Duration(milliseconds: 80),
      verify: (_) => verify(() => careRepo.saveClassCareReport(any())).called(1),
    );

    blocTest<TeacherCareBloc, TeacherCareState>(
      'đổi lớp hủy request cũ và bỏ qua response của lớp cũ',
      setUp: () {
        final slow = Completer<Result<List<ClassCareReport>>>();
        when(() => careRepo.getClassCareReports('c1', cancellation: any(named: 'cancellation'))).thenAnswer((inv) {
          final c = inv.namedArguments[#cancellation] as Cancellation?;
          c?.whenCancelled.then((_) {
            if (!slow.isCompleted) {
              slow.complete(
                const Result.success([
                  ClassCareReport(
                    id: 'old',
                    classroomId: 'c1',
                    dateKey: _today,
                    content: CareContent(meals: 'Cũ'),
                  ),
                ]),
              );
            }
          });
          return slow.future;
        });
        when(
          () => studentRepo.getClassStudents(
            classroomId: any(named: 'classroomId'),
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_studentPage));
        when(
          () => careRepo.getClassCareReports('c2', cancellation: any(named: 'cancellation')),
        ).thenAnswer((_) async => const Result.success([]));
      },
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 10));
        b.add(const TeacherCareClassChanged('c2'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.classroomId, 'c2');
        expect(b.state.reports, isEmpty);
      },
    );

    blocTest<TeacherCareBloc, TeacherCareState>(
      'không cho chọn ngày tương lai và giữ bản nháp trong bộ nhớ khi đổi ngày',
      setUp: () => stubLoadClass('c1'),
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b
          ..add(const TeacherCareFieldChanged(CareField.activities, 'Nháp hôm nay'))
          ..add(const TeacherCareDateChanged('2026-12-01')) // tương lai → bỏ qua
          ..add(const TeacherCareDateChanged('2026-11-29'))
          ..add(const TeacherCareDateChanged(_today));
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        expect(b.state.dateKey, _today);
        expect(b.state.draft?.content.activities, 'Nháp hôm nay');
        expect(b.state.isDirty, isTrue);
      },
    );

    test('P1-08: đóng TeacherCareBloc giữa lúc gửi sổ không ném StateError', () async {
      final saveCompleter = Completer<Result<String?>>();
      stubLoadClass('c1');
      when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) => saveCompleter.future);

      final bloc = build();
      bloc.add(const TeacherCareClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc
        ..add(const TeacherCareFieldChanged(CareField.activities, 'Vẽ tranh'))
        ..add(const TeacherCareSubmitted());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      final closeFuture = bloc.close();
      saveCompleter.complete(const Result.success('Đã gửi'));
      await expectLater(closeFuture, completes);
    });

    test('STATE-03: khóa chỉnh sửa trường, ghi chú, đổi ngày và hủy nháp khi đang submitting', () async {
      final saveCompleter = Completer<Result<String?>>();
      stubLoadClass('c1');
      when(() => careRepo.saveClassCareReport(any())).thenAnswer((_) => saveCompleter.future);

      final bloc = build();
      bloc.add(const TeacherCareClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      bloc
        ..add(const TeacherCareFieldChanged(CareField.activities, 'Bản đang gửi'))
        ..add(const TeacherCareSubmitted());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.submitStatus, SubmitStatus.submitting);

      bloc
        ..add(const TeacherCareFieldChanged(CareField.activities, 'Sửa khi đang gửi'))
        ..add(const TeacherCareNoteChanged('s1', 'Ghi chú khi đang gửi'))
        ..add(const TeacherCareDateChanged('2026-11-29'))
        ..add(const TeacherCareDraftDiscarded());
      await Future<void>.delayed(const Duration(milliseconds: 10));

      expect(bloc.state.draft?.content.activities, 'Bản đang gửi');
      expect(bloc.state.draft?.notes['s1'], isNull);
      expect(bloc.state.dateKey, _today);
      expect(bloc.state.submitStatus, SubmitStatus.submitting);

      saveCompleter.complete(const Result.success('OK'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await bloc.close();
    });

    blocTest<TeacherCareBloc, TeacherCareState>(
      '63.4: đối soát sau TimeoutFailure(isMutation: true) xóa submitFailure và đồng bộ lại dữ liệu server',
      setUp: () {
        var loadCalls = 0;
        when(() => careRepo.getClassCareReports('c1', cancellation: any(named: 'cancellation'))).thenAnswer((_) async {
          loadCalls++;
          if (loadCalls == 1) return const Result.success([]);
          return const Result.success([
            ClassCareReport(
              id: 'r1',
              classroomId: 'c1',
              dateKey: _today,
              content: CareContent(meals: 'Đã lưu trên máy chủ'),
            ),
          ]);
        });
        when(
          () => studentRepo.getClassStudents(
            classroomId: 'c1',
            search: any(named: 'search'),
            page: any(named: 'page'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success(_studentPage));
        when(
          () => careRepo.saveClassCareReport(any()),
        ).thenAnswer((_) async => const Result.failure(TimeoutFailure(isMutation: true)));
      },
      build: build,
      act: (b) async {
        b.add(const TeacherCareClassChanged('c1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        b
          ..add(const TeacherCareFieldChanged(CareField.meals, 'Đã lưu trên máy chủ'))
          ..add(const TeacherCareSubmitted());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(b.state.submitFailure, isA<TimeoutFailure>());
        b.add(const TeacherCareRefreshed());
      },
      wait: const Duration(milliseconds: 40),
      verify: (b) {
        expect(b.state.submitStatus, SubmitStatus.idle);
        expect(b.state.submitFailure, isNull);
        expect(b.state.isDirty, isFalse);
        expect(b.state.draft?.content.meals, 'Đã lưu trên máy chủ');
      },
    );
  });
}
