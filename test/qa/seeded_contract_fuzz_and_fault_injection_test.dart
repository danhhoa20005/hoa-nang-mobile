import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/allergy_safety_parser.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/chat/domain/entities/chat_entities.dart';
import 'package:school_mobile/features/chat/domain/repositories/chat_repository.dart';
import 'package:school_mobile/features/chat/domain/usecases/chat_usecases.dart';
import 'package:school_mobile/features/chat/presentation/bloc/chat_thread_bloc.dart';
import 'package:school_mobile/features/classrooms/presentation/bloc/teacher_student_form_bloc.dart';
import 'package:school_mobile/features/notifications/domain/usecases/push_payload_parser.dart';
import 'package:school_mobile/features/pickups/data/mappers/pickup_mapper.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/students/data/mappers/student_mapper.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockChatRepo extends Mock implements ChatRepository, ChatSafetyModerationRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      const CreateStudentInput(classroomId: 'c1', fullName: 'Bé Kiểm Thử', birthDateIso: '2022-05-10', gender: 'male'),
    );
    registerFallbackValue(const UpdateStudentTeacherInput(notes: ''));
    registerFallbackValue(const DirectHandoverParams(studentId: 's1', pickupDate: '2026-12-09', pickerKey: 'p1'));
  });

  group('T059 / C08 / C16 — Deterministic Seeded Contract Fuzzing (600 Malformed / Mixed / N-1 Payloads)', () {
    test('200 seeded fuzz payloads on AllergySafetyParser & StudentMapper never silently swallow corrupted allergies into safe []', () {
      final rng = Random(20261209);
      final corruptedValues = <Object?>[
        42,
        true,
        false,
        'not-a-list',
        {'allergen': 'Sữa bò'},
        [''],
        ['   '],
        [123],
        [null],
        [
          {'allergen': '', 'severity': 'mild'},
        ],
        [
          {'allergen': 999, 'severity': 'severe'},
        ],
        [
          {'allergen': 'Đậu phộng', 'severity': 'unknown_level'},
        ],
        [
          {'allergen': 'Hải sản', 'severity': 5},
        ],
        [
          {
            'allergen': 'Trứng',
            'note': ['bad-note-type'],
          },
        ],
      ];

      var rejectedCount = 0;
      var validCount = 0;

      for (var i = 0; i < 200; i++) {
        final injectCorruption = i % 4 != 0;
        final rawAllergies = injectCorruption
            ? corruptedValues[rng.nextInt(corruptedValues.length)]
            : <Object?>[
                if (rng.nextBool()) 'Đậu phộng',
                {
                  'allergen': 'Hải sản #${rng.nextInt(99)}',
                  'severity': const ['mild', 'moderate', 'severe'][rng.nextInt(3)],
                  'note': 'Theo dõi kỹ',
                },
              ];

        if (injectCorruption) {
          expect(
            () => AllergySafetyParser.parseStrictAllergyEntries(rawAllergies),
            throwsA(isA<AppException>().having((e) => e.failure, 'failure', isA<MalformedResponseFailure>())),
            reason: 'Seed iteration $i must fail-closed on corrupted allergies: $rawAllergies',
          );
          expect(
            () => StudentMapper.detail({
              '_id': '65f0c9b7e4b0a1c2d3e4f5a6',
              'fullName': 'Bé Fuzz #$i',
              'allergies': rawAllergies,
            }),
            throwsA(isA<AppException>()),
            reason: 'StudentMapper.detail iteration $i must fail-closed',
          );
          rejectedCount++;
        } else {
          final parsed = AllergySafetyParser.parseStrictAllergyEntries(rawAllergies);
          expect(parsed, isNotEmpty);
          final detail = StudentMapper.detail({
            '_id': '65f0c9b7e4b0a1c2d3e4f5a6',
            'fullName': 'Bé Fuzz #$i',
            'allergies': rawAllergies,
          });
          expect(detail.allergies.length, parsed.length);
          validCount++;
        }
      }

      expect(rejectedCount + validCount, 200);
      expect(rejectedCount, 150);
      expect(validCount, 50);
    });

    test('200 seeded fuzz payloads on PickupMapper reject missing IDs, cross-date/cross-student linkage, and duplicate roster entries', () {
      final rng = Random(9102026);
      var rejectedCount = 0;
      var validCount = 0;

      for (var i = 0; i < 200; i++) {
        final mode = i % 5;
        const expectedDate = '2026-12-09';
        const expectedClass = '65f0c9b7e4b0a1c2d3e4f501';
        final studentId = '65f0c9b7e4b0a1c2d3e4${(1000 + i).toString().padLeft(4, '0')}';

        Map<String, Object?> payload;
        switch (mode) {
          case 0:
            // Valid roster payload
            payload = {
              'classroom': {'_id': expectedClass, 'name': 'Lớp Mầm 1'},
              'pickupDate': expectedDate,
              'summary': {'totalStudents': 1, 'presentCount': 1, 'departedCount': 0, 'waitingCount': 1},
              'roster': [
                {
                  'studentId': studentId,
                  'fullName': 'Bé Hợp Lệ #$i',
                  'isPresentToday': true,
                  'pickerOptions': [
                    {'key': 'p-$i', 'fullName': 'Mẹ Bé', 'relationship': 'Mẹ'},
                  ],
                },
              ],
            };
          case 1:
            // Duplicate studentId in roster
            payload = {
              'classroom': {'_id': expectedClass, 'name': 'Lớp Mầm 1'},
              'pickupDate': expectedDate,
              'roster': [
                {'studentId': studentId, 'fullName': 'Bé A'},
                {'studentId': studentId, 'fullName': 'Bé A Trùng'},
              ],
            };
          case 2:
            // Cross-student scheduledPickup linkage mismatch
            payload = {
              'classroom': {'_id': expectedClass, 'name': 'Lớp Mầm 1'},
              'pickupDate': expectedDate,
              'roster': [
                {
                  'studentId': studentId,
                  'fullName': 'Bé B',
                  'scheduledPickup': {
                    '_id': '65f0c9b7e4b0a1c2d3e49999',
                    'studentId': '65f0c9b7e4b0a1c2d3e48888',
                    'pickupDate': expectedDate,
                  },
                },
              ],
            };
          case 3:
            // Invalid calendar date (e.g. Feb 30 or malformed date)
            final badDates = ['2026-02-30', '2026-13-01', '', 'not-a-date', '2026/12/09'];
            payload = {
              'classroom': {'_id': expectedClass, 'name': 'Lớp Mầm 1'},
              'pickupDate': badDates[rng.nextInt(badDates.length)],
              'roster': <Object?>[],
            };
          default:
            // Non-list pickerOptions or missing studentId
            payload = {
              'classroom': {'_id': expectedClass, 'name': 'Lớp Mầm 1'},
              'pickupDate': expectedDate,
              'roster': [
                rng.nextBool()
                    ? {'fullName': 'Thiếu studentId'}
                    : {'studentId': studentId, 'pickerOptions': 'corrupted-not-a-list'},
              ],
            };
        }

        if (mode == 0) {
          final roster = PickupMapper.classRoster(
            payload,
            expectedClassroomId: expectedClass,
            expectedPickupDate: expectedDate,
          );
          expect(roster.roster, hasLength(1));
          expect(roster.roster.first.studentId, studentId);
          validCount++;
        } else {
          expect(
            () =>
                PickupMapper.classRoster(payload, expectedClassroomId: expectedClass, expectedPickupDate: expectedDate),
            throwsA(isA<AppException>()),
            reason: 'PickupMapper mode=$mode iteration=$i must fail-closed',
          );
          rejectedCount++;
        }
      }

      expect(validCount, 40);
      expect(rejectedCount, 160);
    });

    test('200 seeded fuzz payloads on PushPayloadParser reject traversal, external schemes, expired TTL, bad version, and missing tenant scope', () {
      final rng = Random(34793137);
      final fixedNow = DateTime.utc(2026, 12, 9, 8);
      final evilLinks = [
        'https://evil.example/steal',
        'http://10.0.2.2/internal',
        '//evil.example/bypass',
        '/parent/../../admin/users',
        '/%2e%2e/secret',
        'javascript:alert(1)',
        'file:///etc/passwd',
        '/admin/dashboard',
        '/superadmin/tenants',
      ];

      var rejectedCount = 0;
      var validCount = 0;

      for (var i = 0; i < 200; i++) {
        final bucket = i % 5;
        Map<String, String> raw;
        switch (bucket) {
          case 0:
            raw = {
              'v': '1',
              'type': 'chat.message.created',
              'eventId': 'evt_seed_valid_${1000 + i}',
              'tenantId': '65f0c9b7e4b0a1c2d3e4f501',
              'recipientUserId': '65f0c9b7e4b0a1c2d3e4f502',
              'conversationId': '65f0c9b7e4b0a1c2d3e4f503',
              'expiresAt': fixedNow.add(const Duration(minutes: 15)).toIso8601String(),
            };
          case 1:
            raw = {'v': rng.nextBool() ? '2' : '', 'type': 'notification.refresh', 'eventId': 'evt_bad_ver_$i'};
          case 2:
            raw = {
              'v': '1',
              'type': 'notification.refresh',
              'eventId': 'evt_evil_link_$i',
              'route': evilLinks[rng.nextInt(evilLinks.length)],
            };
          case 3:
            raw = {
              'v': '1',
              'type': 'pickup.updated',
              'eventId': 'evt_missing_tenant_$i',
              'studentId': '65f0c9b7e4b0a1c2d3e4f509',
            };
          default:
            raw = {
              'v': '1',
              'type': 'notification.refresh',
              'eventId': 'evt_expired_$i',
              'expiresAt': fixedNow.subtract(Duration(seconds: 1 + rng.nextInt(3600))).toIso8601String(),
            };
        }

        final parsed = PushPayloadParser.parse(raw, now: fixedNow);
        if (bucket == 0) {
          expect(parsed.isValid, isTrue);
          validCount++;
        } else {
          expect(parsed.isValid, isFalse, reason: 'Bucket $bucket iteration $i must be rejected: $raw');
          rejectedCount++;
        }
      }

      expect(validCount, 40);
      expect(rejectedCount, 160);
    });
  });

  group('T059 / C07 / C16 — Multi-Event Fault Injection, Unknown-Write Lock & Rapid-Close Stress', () {
    test('TeacherPickupBloc: timeout during handover locks duplicate mutations until fresh server GET roster reconciles, and survives rapid close mid-flight', () async {
      final repo = _MockPickupRepo();
      const rosterBefore = PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: '2026-12-09',
        summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 0, waitingCount: 1),
        roster: [
          PickupRosterItem(
            studentId: 's1',
            studentCode: '201',
            fullName: 'Bé Gia Hân',
            className: 'Lớp Mầm 1',
            attendanceStatus: 'present',
            isPresentToday: true,
            pickerOptions: [PickupOption(key: 'p1', fullName: 'Mẹ Gia Hân', relationship: 'Mẹ')],
          ),
        ],
      );

      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(rosterBefore));

      var handoverCalls = 0;
      when(() => repo.directHandover(any())).thenAnswer((_) async {
        handoverCalls++;
        return const Result.failure(TimeoutFailure(isMutation: true));
      });

      const handoverReq = TeacherHandoverRequest(
        studentId: 's1',
        studentName: 'Bé Gia Hân',
        identityVerified: true,
        pickerKey: 'p1',
      );

      var simulatedToday = '2026-12-09';
      final bloc = TeacherPickupBloc(
        getRoster: GetPickupClassRoster(repo),
        confirmPickup: ConfirmPickup(repo),
        directHandover: DirectHandover(repo),
        undoHandover: UndoHandover(repo),
        today: () => simulatedToday,
        now: () => DateTime.utc(2026, 12, 9, 9),
      )..add(const TeacherPickupClassChanged('c1'));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.canMutate('2026-12-09'), isTrue);

      // 1. Trigger timeout -> unknown-write lock engages immediately
      bloc.add(const TeacherPickupHandoverSubmitted(handoverReq));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(handoverCalls, 1);
      expect(bloc.state.needsVerificationReload, isTrue);
      expect(bloc.state.canMutate('2026-12-09'), isFalse);

      // 2. Burst of 5 duplicate handover attempts while locked -> 0 network calls!
      for (var i = 0; i < 5; i++) {
        bloc.add(const TeacherPickupHandoverSubmitted(handoverReq));
      }
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(handoverCalls, 1);

      // 3. Negative control (KX-02/KX-14): GET roster still showing waiting MUST keep unknown-write lock active
      bloc.add(const TeacherPickupRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.needsVerificationReload, isTrue);
      expect(bloc.state.hasPendingWrite, isTrue);
      expect(bloc.state.canMutate('2026-12-09'), isFalse);

      // Once server GET roster reflects the departed target state, lock reconciles cleanly; cross-midnight blocks stale roster
      const rosterDeparted = PickupClassRoster(
        classroomId: 'c1',
        classroomName: 'Lớp Mầm 1',
        pickupDate: '2026-12-09',
        summary: PickupRosterSummary(totalStudents: 1, presentCount: 1, departedCount: 1, waitingCount: 0),
        roster: [
          PickupRosterItem(
            studentId: 's1',
            studentCode: '201',
            fullName: 'Bé Gia Hân',
            className: 'Lớp Mầm 1',
            attendanceStatus: 'present',
            isPresentToday: true,
            departed: true,
            confirmedPickupId: 'cp-s1',
            pickerOptions: [PickupOption(key: 'p1', fullName: 'Mẹ Gia Hân', relationship: 'Mẹ')],
          ),
        ],
      );
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) async => const Result.success(rosterDeparted));

      bloc.add(const TeacherPickupRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(bloc.state.needsVerificationReload, isFalse);

      simulatedToday = '2026-12-10'; // Step across midnight 00:05 UTC+7 while roster is still 2026-12-09!
      expect(bloc.state.canMutate(simulatedToday), isFalse);
      bloc.add(const TeacherPickupHandoverSubmitted(handoverReq));
      await Future<void>.delayed(const Duration(milliseconds: 25));
      expect(handoverCalls, 1);

      // 4. Rapid close while refresh is in-flight -> zero unhandled StateError
      final slowCompleter = Completer<Result<PickupClassRoster>>();
      when(
        () => repo.getClassRoster(
          classroomId: 'c1',
          pickupDate: any(named: 'pickupDate'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => slowCompleter.future);

      bloc.add(const TeacherPickupRefreshed());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await bloc.close();
      slowCompleter.complete(const Result.success(rosterBefore));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    });

    test('TeacherStudentFormBloc & ChatThreadBloc: survive 20 rapid interleaved events + mid-flight close without duplicate writes or unhandled exceptions', () async {
      final studentRepo = _MockStudentRepo();
      final slowCreate = Completer<Result<StudentDetail>>();
      var createCalls = 0;
      when(() => studentRepo.createStudent(any())).thenAnswer((_) {
        createCalls++;
        return slowCreate.future;
      });

      final formBloc =
          TeacherStudentFormBloc(
              createStudent: CreateStudent(studentRepo),
              updateStudent: UpdateStudentByTeacher(studentRepo),
              getStudentDetail: GetStudentDetail(studentRepo),
              getClassStudents: GetClassStudents(studentRepo),
            )
            ..add(const TeacherStudentFormCreateStarted(classroomId: 'c1', classroomName: 'Mầm 1'))
            ..add(
              const TeacherStudentFormCreatePreviewRequested(
                input: CreateStudentInput(
                  classroomId: 'c1',
                  fullName: 'Bé Stress Test',
                  birthDateIso: '2022-04-12',
                  gender: 'female',
                ),
              ),
            );
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Fire 10 concurrent TeacherStudentFormSubmitted bursts -> droppable() ensures exactly 1 call!
      for (var i = 0; i < 10; i++) {
        formBloc.add(const TeacherStudentFormSubmitted());
      }
      await Future<void>.delayed(const Duration(milliseconds: 15));
      expect(createCalls, 1);

      // Close mid-flight before completer resolves -> zero unhandled emit-after-close
      await formBloc.close();
      slowCreate.complete(const Result.failure(NetworkFailure()));
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // ChatThreadBloc rapid thread-switch + visibility toggle + close mid-flight
      final chatRepo = _MockChatRepo();
      final slowMessages = Completer<Result<MessageBatch>>();
      when(() => chatRepo.getConversation(any(), cancellation: any(named: 'cancellation'))).thenAnswer(
        (_) async => const Result.success(
          Conversation(
            id: '65f0c9b7e4b0a1c2d3e4f5a6',
            otherUserId: 'u2',
            otherName: 'Cô Giáo',
            studentId: 's1',
            studentName: 'Bé An',
            className: 'Mầm 1',
            lastMessageText: '',
            unreadCount: 0,
          ),
        ),
      );
      when(() => chatRepo.getBlockedUserIds(cancellation: any(named: 'cancellation')))
          .thenAnswer((_) async => const Result.success(<String>{}));
      when(
        () => chatRepo.getMessages(
          any(),
          before: any(named: 'before'),
          limit: any(named: 'limit'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer((_) => slowMessages.future);

      final chatBloc = ChatThreadBloc(
        getConversation: GetConversation(chatRepo),
        getMessages: GetMessages(chatRepo),
        sendMessage: SendMessage(chatRepo),
        editMessage: EditMessage(chatRepo),
        deleteMessage: DeleteMessage(chatRepo),
        markRead: MarkConversationRead(chatRepo),
        chatRepository: chatRepo,
      );

      for (var i = 0; i < 6; i++) {
        chatBloc
          ..add(ChatThreadStarted(conversationId: '65f0c9b7e4b0a1c2d3e4f5a$i', myUserId: 'u1'))
          ..add(ChatThreadVisibilityChanged(visible: i.isEven));
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await chatBloc.close();
      slowMessages.complete(const Result.success(MessageBatch(items: [], hasMore: false)));
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(chatBloc.state.status, LoadStatus.loading);
    });
  });
}
