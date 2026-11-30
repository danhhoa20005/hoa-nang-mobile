import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/leave_requests/data/mappers/leave_request_mapper.dart';
import 'package:school_mobile/features/leave_requests/data/repositories/leave_request_repository_impl.dart';
import 'package:school_mobile/features/leave_requests/domain/entities/leave_request.dart';
import 'package:school_mobile/features/leave_requests/domain/usecases/leave_request_usecases.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('LeaveRequestMapper & Draft validation', () {
    test('fromJson map đầy đủ kể cả studentId/classroomId dạng populate', () {
      final item = LeaveRequestMapper.fromJson({
        '_id': 'lr-1',
        'studentId': {'_id': 'stu-1', 'fullName': 'Bé Gia Hân'},
        'classroomId': {'_id': 'cls-1', 'name': 'Lớp Mầm 1'},
        'requesterName': 'Chị Ngọc',
        'startDate': '2026-12-01',
        'endDate': '2026-12-02',
        'reason': 'Bé đi khám răng',
        'status': 'approved',
        'reviewerName': 'Cô Hiệu Trưởng',
        'reviewNote': 'Đã duyệt đơn nghỉ',
      });

      expect(item.id, 'lr-1');
      expect(item.studentId, 'stu-1');
      expect(item.studentName, 'Bé Gia Hân');
      expect(item.classroomId, 'cls-1');
      expect(item.className, 'Lớp Mầm 1');
      expect(item.startDate, '2026-12-01');
      expect(item.endDate, '2026-12-02');
      expect(item.hasReview, isTrue);
    });

    test('toJson xuất đúng format yyyy-MM-dd', () {
      final draft = LeaveRequestDraft(
        studentId: 'stu-1',
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 3),
        reason: 'Bé bị cảm nhẹ',
      );
      expect(LeaveRequestMapper.toJson(draft), {
        'studentId': 'stu-1',
        'startDate': '2026-12-01',
        'endDate': '2026-12-03',
        'reason': 'Bé bị cảm nhẹ',
      });
    });

    test('hasSchoolWeekday chặn khoảng chỉ gồm Thứ Bảy – Chủ Nhật', () {
      // 2026-12-05 là Thứ Bảy, 2026-12-06 là Chủ Nhật
      expect(LeaveRequestDraft.hasSchoolWeekday(DateTime(2026, 12, 5), DateTime(2026, 12, 6)), isFalse);
      expect(LeaveRequestDraft.hasSchoolWeekday(DateTime(2026, 12, 5), DateTime(2026, 12, 7)), isTrue);
      expect(LeaveRequestDraft.defaultSchoolDay(DateTime(2026, 12, 5)), DateTime(2026, 12, 7));
    });
  });

  group('LeaveRequestRepositoryImpl & UseCases', () {
    late _MockApiClient client;
    late LeaveRequestRepositoryImpl repository;

    setUp(() {
      client = _MockApiClient();
      repository = LeaveRequestRepositoryImpl(client);
    });

    test('GetLeaveRequests lọc đúng theo studentId hoặc classroomId phía client', () async {
      when(
        () => client.get(
          ApiEndpoints.leaveRequests,
          query: {'status': null},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'success': true,
          'data': [
            {
              '_id': 'lr-1',
              'studentId': 'stu-1',
              'studentName': 'Bé A',
              'classroomId': 'cls-1',
              'startDate': '2026-12-01',
              'endDate': '2026-12-01',
              'reason': 'Khám sức khỏe',
              'status': 'pending',
            },
            {
              '_id': 'lr-2',
              'studentId': 'stu-2',
              'studentName': 'Bé B',
              'classroomId': 'cls-2',
              'startDate': '2026-12-01',
              'endDate': '2026-12-01',
              'reason': 'Về quê',
              'status': 'approved',
            },
          ],
        },
      );

      final byStudent = await GetLeaveRequests(repository)(studentId: 'stu-1');
      expect(byStudent.valueOrNull?.map((e) => e.id), ['lr-1']);

      final byClass = await GetLeaveRequests(repository)(classroomId: 'cls-2');
      expect(byClass.valueOrNull?.map((e) => e.id), ['lr-2']);
    });

    test('SubmitLeaveRequest chặn ngày quá khứ và chuyển lỗi 409 từ server', () async {
      final usecase = SubmitLeaveRequest(repository, clock: () => DateTime.utc(2026, 11, 30, 3));

      final pastRes = await usecase(
        LeaveRequestDraft(
          studentId: 'stu-1',
          startDate: DateTime(2026, 11, 29),
          endDate: DateTime(2026, 11, 29),
          reason: 'Lý do hợp lệ dài hơn 5 ký tự',
        ),
      );
      expect(pastRes.failureOrNull, isA<ValidationFailure>());
      verifyNever(() => client.post(any(), body: any(named: 'body')));

      when(() => client.post(ApiEndpoints.leaveRequests, body: any(named: 'body'))).thenThrow(
        const AppException(ConflictFailure(message: 'Đã có đơn chờ duyệt hoặc được duyệt trong khoảng ngày này')),
      );

      final conflictRes = await usecase(
        LeaveRequestDraft(
          studentId: 'stu-1',
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 1),
          reason: 'Bé đi khám định kỳ',
        ),
      );
      expect(
        conflictRes.failureOrNull,
        const ConflictFailure(message: 'Đã có đơn chờ duyệt hoặc được duyệt trong khoảng ngày này'),
      );
    });
  });
}
