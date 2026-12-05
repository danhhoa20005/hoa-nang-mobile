import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/bloc/load_status.dart';
import 'package:school_mobile/core/result/result.dart';
import 'package:school_mobile/features/announcements/domain/entities/announcement.dart';
import 'package:school_mobile/features/announcements/domain/repositories/announcements_repository.dart';
import 'package:school_mobile/features/announcements/domain/usecases/announcements_usecases.dart';
import 'package:school_mobile/features/announcements/presentation/bloc/announcements_bloc.dart';
import 'package:school_mobile/features/daily_care/domain/entities/care_entities.dart';
import 'package:school_mobile/features/daily_care/domain/repositories/daily_care_repository.dart';
import 'package:school_mobile/features/daily_care/domain/usecases/daily_care_usecases.dart';
import 'package:school_mobile/features/daily_care/presentation/bloc/parent_care_bloc.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/repositories/leave_request_repository.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';
import 'package:school_mobile/features/leave_requests/presentation/bloc/leave_request_list_bloc.dart';
import 'package:school_mobile/features/pickups/domain/entities/pickup_entities.dart';
import 'package:school_mobile/features/pickups/domain/repositories/pickup_repository.dart';
import 'package:school_mobile/features/pickups/domain/usecases/pickup_usecases.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/parent_pickup_bloc.dart';
import 'package:school_mobile/features/pickups/presentation/bloc/teacher_pickup_bloc.dart';
import 'package:school_mobile/features/students/domain/entities/student.dart';
import 'package:school_mobile/features/students/domain/repositories/student_repository.dart';
import 'package:school_mobile/features/students/domain/usecases/student_usecases.dart';

class _MockCareRepo extends Mock implements DailyCareRepository {}

class _MockLeaveRepo extends Mock implements LeaveRequestRepository {}

class _MockPickupRepo extends Mock implements PickupRepository {}

class _MockStudentRepo extends Mock implements StudentRepository {}

class _MockAnnRepo extends Mock implements AnnouncementsRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(const ConfirmPickupParams(pickupId: 'pu-1'));
    registerFallbackValue(const DirectHandoverParams(studentId: 'stu-1', pickupDate: '2026-12-05'));
  });

  group('STT 109 & 110: Kiểm thử luồng liên kết hai chiều Phụ huynh <-> Giáo viên', () {
    test(
      'STT 109.1 & 109.2: Đơn xin nghỉ Phụ huynh gửi đồng bộ sang Giáo viên kèm đối chiếu điểm danh & hủy đơn',
      () async {
        final leaveRepo = _MockLeaveRepo();
        final store = <LeaveRequest>[
          const LeaveRequest(
            id: 'lr-1',
            studentId: 'stu-1',
            studentName: 'Nguyễn Minh Anh',
            classroomId: 'cls-3c',
            className: 'MGB3C',
            requesterId: 'u-p1',
            startDate: '2026-12-05',
            endDate: '2026-12-05',
            reason: 'Bé đi khám dị ứng định kỳ',
            status: 'pending',
          ),
        ];

        when(
          () => leaveRepo.getLeaveRequests(
            status: any(named: 'status'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => Result.success(List<LeaveRequest>.unmodifiable(store)));
        when(
          () => leaveRepo.getClassAttendanceStatuses(
            classroomId: 'cls-3c',
            dateKey: '2026-12-05',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success({'stu-1': 'absent_permission'}));
        when(() => leaveRepo.cancelLeaveRequest('lr-1')).thenAnswer((_) async {
          final old = store.single;
          store[0] = LeaveRequest(
            id: old.id,
            studentId: old.studentId,
            studentName: old.studentName,
            classroomId: old.classroomId,
            className: old.className,
            requesterId: old.requesterId,
            startDate: old.startDate,
            endDate: old.endDate,
            reason: old.reason,
            status: 'cancelled',
          );
          return const Result.success(null);
        });

        // 1. Giáo viên mở danh sách đơn nghỉ lớp MGB3C -> thấy đơn pending + đối chiếu "absent_permission".
        final teacherBloc = LeaveRequestListBloc(
          GetLeaveRequests(leaveRepo),
          repository: leaveRepo,
          clock: () => DateTime.utc(2026, 12, 5, 1),
        )..add(const LeaveRequestListStarted(classroomId: 'cls-3c'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(teacherBloc.state.visibleItems.single.status, 'pending');
        expect(teacherBloc.state.attendanceByStudent['stu-1'], 'absent_permission');

        // 2. Phụ huynh hủy đơn đang chờ -> trạng thái chuyển sang cancelled ở cả Phụ huynh lẫn Giáo viên khi làm mới.
        final parentBloc = LeaveRequestListBloc(
          GetLeaveRequests(leaveRepo),
          cancelLeaveRequest: CancelLeaveRequest(leaveRepo),
          clock: () => DateTime.utc(2026, 12, 5, 2),
        )..add(const LeaveRequestListStarted(studentId: 'stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 20));

        parentBloc.add(const LeaveRequestCancelRequested('lr-1'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        teacherBloc.add(const LeaveRequestListRefreshed());
        await Future<void>.delayed(const Duration(milliseconds: 25));

        expect(parentBloc.state.visibleItems.single.status, 'cancelled');
        expect(teacherBloc.state.visibleItems.single.status, 'cancelled');
        await parentBloc.close();
        await teacherBloc.close();
      },
    );

    test('STT 109.3: Sổ chăm sóc lớp + ghi chú riêng chỉ hiển thị cho đúng Phụ huynh của bé đó', () async {
      final careRepo = _MockCareRepo();
      const sharedClassReport = ClassCareReport(
        id: 'cr-1',
        classroomId: 'cls-3c',
        className: 'MGB3C',
        dateKey: '2026-12-05',
        content: CareContent(
          activities: 'Xếp hình gỗ & hát múa',
          meals: 'Ăn hết suất trưa',
          sleep: 'Ngủ sâu 120 phút',
          health: 'Cả lớp khỏe mạnh',
        ),
        studentNotes: [
          StudentCareNote(
            studentId: 'stu-1',
            studentName: 'Nguyễn Minh Anh',
            note: 'Bé dị ứng tôm nên bếp chuẩn bị cháo thịt bằm riêng',
          ),
          StudentCareNote(studentId: 'stu-3', studentName: 'Trần Bảo An', note: 'Bé hơi sổ mũi nhẹ cuối giờ chiều'),
        ],
      );

      when(
        () => careRepo.getClassCareReports('cls-3c', cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([sharedClassReport]));
      when(
        () => careRepo.getStudentDailyReports(any(), cancellation: any(named: 'cancellation')),
      ).thenAnswer((_) async => const Result.success([]));

      // Phụ huynh 1 (stu-1) chỉ trích xuất đúng noteFor('stu-1'), tuyệt đối không thấy note của stu-3!
      final parent1Bloc = ParentCareBloc(
        getClassReports: GetClassCareReports(careRepo),
        getDailyReports: GetStudentDailyReports(careRepo),
      )..add(const ParentCareStudentChanged(studentId: 'stu-1', classroomId: 'cls-3c'));

      final parent2Bloc = ParentCareBloc(
        getClassReports: GetClassCareReports(careRepo),
        getDailyReports: GetStudentDailyReports(careRepo),
      )..add(const ParentCareStudentChanged(studentId: 'stu-3', classroomId: 'cls-3c'));

      await Future<void>.delayed(const Duration(milliseconds: 25));

      final p1Day = parent1Bloc.state.timeline.single;
      final p2Day = parent2Bloc.state.timeline.single;

      expect(p1Day.classReport?.noteFor('stu-1')?.note, contains('cháo thịt bằm riêng'));
      expect(p1Day.classReport?.noteFor('stu-1')?.note, isNot(contains('sổ mũi')));
      expect(p2Day.classReport?.noteFor('stu-3')?.note, contains('sổ mũi nhẹ'));
      expect(p2Day.classReport?.noteFor('stu-3')?.note, isNot(contains('cháo thịt bằm')));

      await parent1Bloc.close();
      await parent2Bloc.close();
    });

    test(
      'STT 110.1 & 110.2: Đón trả Phụ huynh -> Giáo viên bàn giao & Thông báo lớp liên kết Sổ bé cùng ngày',
      () async {
        final pickupRepo = _MockPickupRepo();
        final studentRepo = _MockStudentRepo();
        final annRepo = _MockAnnRepo();
        var handedOver = false;

        when(() => studentRepo.getStudentDetail('stu-1', cancellation: any(named: 'cancellation'))).thenAnswer(
          (_) async => const Result.success(
            StudentDetail(
              summary: StudentSummary(id: 'stu-1', fullName: 'Nguyễn Minh Anh', classroomId: 'cls-3c'),
              authorizedPickers: [AuthorizedPicker(id: 'pk-1', fullName: 'Trần Văn Minh', relationship: 'father')],
            ),
          ),
        );
        when(
          () => pickupRepo.getPickups(
            studentId: 'stu-1',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success([
            PickupRecord(
              id: 'pu-1',
              studentId: 'stu-1',
              studentName: 'Nguyễn Minh Anh',
              pickupDate: '2026-12-05',
              status: handedOver ? 'completed' : 'scheduled',
              picker: const PickerInfo(pickerId: 'pk-1', fullName: 'Trần Văn Minh', relationship: 'father'),
            ),
          ]),
        );
        when(
          () => pickupRepo.getClassRoster(
            classroomId: 'cls-3c',
            pickupDate: any(named: 'pickupDate'),
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success(
            PickupClassRoster(
              classroomId: 'cls-3c',
              classroomName: 'MGB3C',
              pickupDate: '2026-12-05',
              summary: PickupRosterSummary(
                totalStudents: 1,
                presentCount: 1,
                departedCount: handedOver ? 1 : 0,
                waitingCount: handedOver ? 0 : 1,
              ),
              roster: [
                PickupRosterItem(
                  studentId: 'stu-1',
                  fullName: 'Nguyễn Minh Anh',
                  attendanceStatus: 'present',
                  isPresentToday: true,
                  departed: handedOver,
                  confirmedPickupId: handedOver ? 'pu-1' : null,
                  scheduledPickup: PickupRecord(
                    id: 'pu-1',
                    studentId: 'stu-1',
                    pickupDate: '2026-12-05',
                    status: handedOver ? 'completed' : 'scheduled',
                    picker: const PickerInfo(pickerId: 'pk-1', fullName: 'Trần Văn Minh', relationship: 'father'),
                  ),
                ),
              ],
            ),
          ),
        );
        when(() => pickupRepo.confirmPickup(any())).thenAnswer((_) async {
          handedOver = true;
          return const Result.success('Đã bàn giao trẻ');
        });

        final teacherPickupBloc = TeacherPickupBloc(
          getRoster: GetPickupClassRoster(pickupRepo),
          confirmPickup: ConfirmPickup(pickupRepo),
          directHandover: DirectHandover(pickupRepo),
          undoHandover: UndoHandover(pickupRepo),
          today: () => '2026-12-05',
        )..add(const TeacherPickupClassChanged('cls-3c'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(teacherPickupBloc.state.waitingCount, 1);

        teacherPickupBloc.add(
          const TeacherPickupHandoverSubmitted(
            TeacherHandoverRequest(
              studentId: 'stu-1',
              studentName: 'Nguyễn Minh Anh',
              identityVerified: true,
              scheduledPickupId: 'pu-1',
              pickerId: 'pk-1',
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(teacherPickupBloc.state.departedCount, 1);

        final parentPickupBloc = ParentPickupBloc(
          getPickups: GetStudentPickups(pickupRepo),
          getStudentDetail: GetStudentDetail(studentRepo),
          cancelPickup: CancelPickup(pickupRepo),
          today: () => '2026-12-05',
        )..add(const ParentPickupStudentChanged(studentId: 'stu-1'));
        await Future<void>.delayed(const Duration(milliseconds: 25));
        expect(parentPickupBloc.state.records.single.status, 'completed');

        // Thông báo lớp ngày 2026-12-05 khớp Sổ bé ngày 2026-12-05.
        when(
          () => annRepo.getAnnouncements(
            classroomId: 'cls-3c',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer(
          (_) async => Result.success([
            Announcement(
              id: 'ann-1',
              classroomId: 'cls-3c',
              className: 'MGB3C',
              title: 'Hoạt động ngoại khóa sáng thứ Bảy',
              content: 'Các bé tham gia trồng cây tại vườn trường',
              publishedAt: DateTime.utc(2026, 12, 5, 2),
            ),
          ]),
        );
        when(
          () => annRepo.getCareReportDateKeys(
            classroomId: 'cls-3c',
            cancellation: any(named: 'cancellation'),
          ),
        ).thenAnswer((_) async => const Result.success({'2026-12-05'}));

        final parentAnnBloc = AnnouncementsBloc(GetAnnouncements(annRepo), repository: annRepo)
          ..add(const AnnouncementsStarted(classroomId: 'cls-3c', childClassroomId: 'cls-3c'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(parentAnnBloc.state.status, LoadStatus.success);
        expect(parentAnnBloc.state.careReportDateKeys, contains('2026-12-05'));

        await teacherPickupBloc.close();
        await parentPickupBloc.close();
        await parentAnnBloc.close();
      },
    );
  });
}
