import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcement_form_bloc.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';

class _MockAnnouncementsRepo extends Mock implements AnnouncementsRepository {}

const _a1 = Announcement(id: 'a1', classroomId: 'cls1', className: 'Mầm 1', title: 'TB lớp 1', content: 'Nội dung 1');
const _a2 = Announcement(id: 'a2', classroomId: 'cls2', className: 'Chồi 1', title: 'TB lớp 2', content: 'Nội dung 2');

void main() {
  late _MockAnnouncementsRepo repo;

  setUp(() {
    repo = _MockAnnouncementsRepo();
  });

  group('AnnouncementsBloc', () {
    AnnouncementsBloc build() => AnnouncementsBloc(GetAnnouncements(repo));

    blocTest<AnnouncementsBloc, AnnouncementsState>(
      'đổi lớp giữa chừng hủy response cũ, không ghi đè lớp mới (stale scope)',
      build: build,
      act: (b) async {
        final slowCls1 = Completer<Result<List<Announcement>>>();
        when(
          () => repo.getAnnouncements(
            classroomId: 'cls1',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) => slowCls1.future);
        when(
          () => repo.getAnnouncements(
            classroomId: 'cls2',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success([_a2]));

        b.add(const AnnouncementsStarted(classroomId: 'cls1'));
        await Future<void>.delayed(Duration.zero);
        b.add(const AnnouncementsClassroomChanged('cls2'));
        await Future<void>.delayed(Duration.zero);
        slowCls1.complete(const Result.success([_a1]));
      },
      wait: const Duration(milliseconds: 20),
      verify: (b) {
        expect(b.state.classroomId, 'cls2');
        expect(b.state.items, [_a2]);
        expect(b.state.status, LoadStatus.success);
      },
    );

    blocTest<AnnouncementsBloc, AnnouncementsState>(
      'danh sách rỗng → LoadStatus.empty',
      setUp: () =>
          when(() => repo.getAnnouncements(classroomId: null, cancellation: any(named: 'cancellation')))
              .thenAnswer((_) async => const Result.success([])),
      build: build,
      act: (b) => b.add(const AnnouncementsStarted()),
      verify: (b) => expect(b.state.status, LoadStatus.empty),
    );

    blocTest<AnnouncementsBloc, AnnouncementsState>(
      'refresh thất bại khi đã có dữ liệu → giữ items và đặt failure',
      setUp: () => when(
        () => repo.getAnnouncements(
          classroomId: 'cls1',
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.failure(NetworkFailure())),
      build: build,
      seed: () => const AnnouncementsState(status: LoadStatus.success, classroomId: 'cls1', items: [_a1]),
      act: (b) => b.add(const AnnouncementsRefreshed()),
      verify: (b) {
        expect(b.state.status, LoadStatus.success);
        expect(b.state.items, [_a1]);
        expect(b.state.failure, const NetworkFailure());
      },
    );
  });

  group('AnnouncementFormBloc', () {
    AnnouncementFormBloc build() => AnnouncementFormBloc(CreateAnnouncement(repo));

    blocTest<AnnouncementFormBloc, AnnouncementFormState>(
      'tiêu đề vượt 160 ký tự → lỗi validate, không gọi server',
      build: build,
      act: (b) => b.add(AnnouncementSubmitted(classroomId: 'cls1', title: 'A' * 161, content: 'Hợp lệ')),
      expect: () => [
        const AnnouncementFormState(status: SubmitStatus.submitting),
        const AnnouncementFormState(
          status: SubmitStatus.failure,
          failure: ValidationFailure(code: 'TITLE_INVALID'),
        ),
      ],
      verify: (_) => verifyNever(
        () => repo.createAnnouncement(
          classroomId: any(named: 'classroomId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ),
    );

    blocTest<AnnouncementFormBloc, AnnouncementFormState>(
      'bấm gửi liên tiếp chỉ gửi 1 request (droppable)',
      setUp: () =>
          when(() => repo.createAnnouncement(classroomId: 'cls1', title: 'Lịch nghỉ', content: 'Nghỉ lễ'))
              .thenAnswer((_) async {
                await Future<void>.delayed(const Duration(milliseconds: 25));
                return const Result.success(_a1);
              }),
      build: build,
      act: (b) {
        b
          ..add(const AnnouncementSubmitted(classroomId: 'cls1', title: 'Lịch nghỉ', content: 'Nghỉ lễ'))
          ..add(const AnnouncementSubmitted(classroomId: 'cls1', title: 'Lịch nghỉ', content: 'Nghỉ lễ'));
      },
      wait: const Duration(milliseconds: 60),
      verify: (b) {
        expect(b.state.status, SubmitStatus.success);
        verify(() => repo.createAnnouncement(classroomId: 'cls1', title: 'Lịch nghỉ', content: 'Nghỉ lễ')).called(1);
      },
    );

    blocTest<AnnouncementFormBloc, AnnouncementFormState>(
      'STATE-03: bỏ qua submit sau khi đã SubmitStatus.success (chống bấm đúp trước khi pop)',
      build: build,
      seed: () => const AnnouncementFormState(status: SubmitStatus.success, created: _a1),
      act: (b) => b.add(const AnnouncementSubmitted(classroomId: 'cls1', title: 'Lịch nghỉ', content: 'Nghỉ lễ')),
      expect: () => const <AnnouncementFormState>[],
      verify: (_) => verifyNever(
        () => repo.createAnnouncement(
          classroomId: any(named: 'classroomId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ),
    );
  });
}
