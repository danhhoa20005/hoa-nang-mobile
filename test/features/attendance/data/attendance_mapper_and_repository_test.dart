import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/attendance/data/mappers/attendance_mapper.dart';
import 'package:school_mobile/features/attendance/data/repositories/attendance_repository_impl.dart';
import 'package:school_mobile/features/attendance/domain/entities/attendance_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  group('AttendanceMapper', () {
    test('đọc đầy đủ trường, ID populate và giữ rawStatus lạ không ép enum', () {
      final record = AttendanceMapper.record({
        '_id': 'att1',
        'studentId': {'_id': 's1', 'fullName': 'Bé Gia Hân'},
        'attendanceDateKey': '2026-11-30',
        'status': 'present',
        'checkInTime': '2026-11-30T00:45:00.000Z',
        'checkOutTime': '2026-11-30T09:30:00.000Z',
        'pickerName': 'Nguyễn Văn Bố',
        'note': 'Đến đúng giờ',
        'recordedByName': 'Cô Lan',
      });
      expect(record.id, 'att1');
      expect(record.studentId, 's1');
      expect(record.studentName, 'Bé Gia Hân');
      expect(record.dateKey, '2026-11-30');
      expect(record.status, AttendanceStatus.present);
      expect(record.checkInTime, DateTime.parse('2026-11-30T00:45:00.000Z'));
      expect(record.pickerName, 'Nguyễn Văn Bố');
      expect(record.recordedByName, 'Cô Lan');

      final unknown = AttendanceMapper.record({
        '_id': 'att2',
        'studentId': 's2',
        'attendDate': '2026-11-29T17:00:00.000Z',
        'status': 'excused_future_enum',
        'note': null,
      });
      // NOTE: 2026-11-29T17:00Z + 7h VN = 2026-11-30.
      expect(unknown.dateKey, '2026-11-30');
      expect(unknown.rawStatus, 'excused_future_enum');
      expect(unknown.status, isNull);
      expect(unknown.note, '');
    });

    test('tạo bulkBody và updateBody trim ghi chú và dùng apiValue hợp lệ', () {
      final body = AttendanceMapper.bulkBody('c1', '2026-11-30', const [
        AttendanceChange(studentId: 's1', status: AttendanceStatus.absentPermission, note: '  Nghỉ ốm  '),
      ]);
      expect(body, {
        'classroomId': 'c1',
        'attendDate': '2026-11-30',
        'records': [
          {'studentId': 's1', 'status': 'absent_permission', 'note': 'Nghỉ ốm'},
        ],
      });
      expect(AttendanceMapper.updateBody(AttendanceStatus.late, ' Trễ 10 phút '), {
        'status': 'late',
        'note': 'Trễ 10 phút',
      });
    });
  });

  group('AttendanceRepositoryImpl', () {
    late _MockApiClient client;
    late AttendanceRepositoryImpl repo;

    setUp(() {
      client = _MockApiClient();
      repo = AttendanceRepositoryImpl(client);
    });

    test('getStudentAttendance trả danh sách bản ghi hợp lệ', () async {
      when(
        () => client.get(
          ApiEndpoints.attendanceByStudent('s1'),
          query: {'startDate': '2026-11-01', 'endDate': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': [
            {'_id': 'a1', 'studentId': 's1', 'attendanceDateKey': '2026-11-30', 'status': 'present'},
          ],
        },
      );

      final result = await repo.getStudentAttendance('s1', startDateKey: '2026-11-01', endDateKey: '2026-11-30');
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, hasLength(1));
      expect(result.valueOrNull!.first.id, 'a1');
    });

    test('createBulk chấp nhận 200 với data rỗng khi học sinh đã có bản ghi', () async {
      when(
        () => client.post(
          ApiEndpoints.attendanceBulk,
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {'message': 'Các học sinh này đã có bản ghi điểm danh trong ngày', 'data': <Object?>[]},
      );

      final result = await repo.createBulk(
        classroomId: 'c1',
        dateKey: '2026-11-30',
        changes: const [AttendanceChange(studentId: 's1', status: AttendanceStatus.present)],
      );
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, isEmpty);
    });

    test('update chuyển AppException thành Result.failure đúng loại', () async {
      when(
        () => client.put(
          ApiEndpoints.attendance('a1'),
          body: any(named: 'body'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenThrow(const AppException(TimeoutFailure(isMutation: true)));

      final result = await repo.update('a1', status: AttendanceStatus.late, note: 'Muộn');
      expect(result.failureOrNull, const TimeoutFailure(isMutation: true));
    });

    test('getClassAttendance lỗi 403 trả ForbiddenFailure (không quy về rỗng)', () async {
      when(
        () => client.get(
          ApiEndpoints.attendanceByClass('c2'),
          query: {'date': '2026-11-30'},
          cancellation: any(named: 'cancellation'),
        ),
      ).thenThrow(const AppException(ForbiddenFailure(message: 'Ngoài lớp phụ trách')));

      final result = await repo.getClassAttendance('c2', dateKey: '2026-11-30');
      expect(result.failureOrNull, isA<ForbiddenFailure>());
    });
  });
}
