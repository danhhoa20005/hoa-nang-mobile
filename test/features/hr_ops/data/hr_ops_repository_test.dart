import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/core/network/api_client.dart';
import 'package:school_mobile/core/network/api_endpoints.dart';
import 'package:school_mobile/features/hr_ops/data/repositories/hr_ops_repository_impl.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_directory_entities.dart';
import 'package:school_mobile/features/hr_ops/domain/entities/hr_payroll_comms_entities.dart';

class _MockApiClient extends Mock implements ApiClient {}

void main() {
  late _MockApiClient client;
  late HrOpsRepositoryImpl repo;

  setUp(() {
    client = _MockApiClient();
    repo = HrOpsRepositoryImpl(client);
  });

  group('HrOpsRepositoryImpl — Backend Security & Contract Guards', () {
    test('resignEmployee luôn gọi PUT /hr/employees/:id với status=resigned và KHÔNG BAO GIỜ gọi DELETE', () async {
      when(
        () => client.put(
          ApiEndpoints.hrEmployee('emp-1'),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          cancellation: any(named: 'cancellation'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'emp-1',
            'employeeCode': 'GV01',
            'fullName': 'Cô Hoa',
            'position': 'teacher',
            'payrollRole': 'teacher',
            'status': 'resigned',
          },
        },
      );

      final result = await repo.resignEmployee('emp-1', reason: 'Nghỉ việc theo nguyện vọng');
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull?.status, 'resigned');

      final captured =
          verify(() => client.put(ApiEndpoints.hrEmployee('emp-1'), body: captureAny(named: 'body'))).captured.single
              as Map<String, Object?>;
      expect(captured['status'], 'resigned');
      expect(captured['notes'], 'Nghỉ việc theo nguyện vọng');

      verifyNever(() => client.delete(any()));
    });

    test('transferStudent bắt buộc gửi header Idempotency-Key hợp lệ (16-128 ký tự)', () async {
      when(
        () => client.post(
          ApiEndpoints.studentTransfer('st-1'),
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          cancellation: any(named: 'cancellation'),
          skipAuth: any(named: 'skipAuth'),
        ),
      ).thenAnswer((_) async => {'success': true});

      final result = await repo.transferStudent(
        'st-1',
        toClassroomId: 'cls-2',
        reason: 'Chuyển sang lớp đúng độ tuổi',
        effectiveDate: '2026-12-03',
      );
      expect(result.isSuccess, isTrue);

      final verification = verify(
        () => client.post(
          ApiEndpoints.studentTransfer('st-1'),
          headers: captureAny(named: 'headers'),
          body: captureAny(named: 'body'),
        ),
      );
      final headers = verification.captured[0] as Map<String, String>;
      final body = verification.captured[1] as Map<String, Object?>;

      expect(headers.containsKey('Idempotency-Key'), isTrue);
      expect(RegExp(r'^[A-Za-z0-9_-]{16,128}$').hasMatch(headers['Idempotency-Key']!), isTrue);
      expect(body['toClassroomId'], 'cls-2');
      expect(body['reason'], 'Chuyển sang lớp đúng độ tuổi');
    });

    test('Hierarchy Guard chặn tạo tài khoản admin hoặc Hiệu trưởng, cho phép Phó Hiệu trưởng', () async {
      final adminRes = await repo.createInternalAccount(
        const InternalAccountCreateInput(
          username: 'new_admin',
          password: 'Password123',
          fullName: 'Quản trị',
          role: 'admin',
          position: 'admin',
        ),
      );
      expect(adminRes.failureOrNull, isA<ForbiddenFailure>());

      final principalHeadRes = await repo.createInternalAccount(
        const InternalAccountCreateInput(
          username: 'new_ht',
          password: 'Password123',
          fullName: 'Hiệu trưởng',
          role: 'principal',
          position: 'principal',
        ),
      );
      expect(principalHeadRes.failureOrNull, isA<ForbiddenFailure>());

      final empPrincipalRes = await repo.createEmployee(
        const EmployeeDraftInput(fullName: 'Hiệu trưởng mới', position: 'principal'),
      );
      expect(empPrincipalRes.failureOrNull, isA<ForbiddenFailure>());

      verifyNever(() => client.post(any(), body: any(named: 'body')));

      when(
        () => client.post(
          ApiEndpoints.systemAccounts,
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          cancellation: any(named: 'cancellation'),
          skipAuth: any(named: 'skipAuth'),
        ),
      ).thenAnswer(
        (_) async => {
          'data': {
            '_id': 'acc-vp',
            'username': 'pho_ht',
            'role': 'principal',
            'position': 'vice_principal',
            'status': 'active',
            'profile': {'fullName': 'Phó Hiệu trưởng'},
          },
        },
      );

      final vicePrincipalRes = await repo.createInternalAccount(
        const InternalAccountCreateInput(
          username: 'pho_ht',
          password: 'Password123',
          fullName: 'Phó Hiệu trưởng',
          role: 'principal',
          position: 'vice_principal',
        ),
      );
      expect(vicePrincipalRes.isSuccess, isTrue);
      expect(vicePrincipalRes.valueOrNull?.position, 'vice_principal');
    });

    test('Announcement Guard chặn category=directive và priority=high/urgent, gửi normal + requestId', () async {
      final directiveRes = await repo.sendInternalAnnouncement(
        const InternalAnnouncementInput(
          category: 'directive',
          priority: 'normal',
          title: 'Chỉ đạo',
          message: 'Nội dung',
          roles: ['teacher'],
        ),
      );
      expect(directiveRes.failureOrNull, isA<ForbiddenFailure>());

      final urgentRes = await repo.sendInternalAnnouncement(
        const InternalAnnouncementInput(
          category: 'general',
          priority: 'urgent',
          title: 'Khẩn cấp',
          message: 'Nội dung',
          roles: ['teacher'],
        ),
      );
      expect(urgentRes.failureOrNull, isA<ForbiddenFailure>());

      final highRes = await repo.sendInternalAnnouncement(
        const InternalAnnouncementInput(
          category: 'general',
          priority: 'high',
          title: 'Quan trọng',
          message: 'Nội dung',
          roles: ['teacher'],
        ),
      );
      expect(highRes.failureOrNull, isA<ForbiddenFailure>());

      verifyNever(() => client.post(any(), body: any(named: 'body')));

      when(
        () => client.post(
          ApiEndpoints.hrInternalAnnouncements,
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          cancellation: any(named: 'cancellation'),
          skipAuth: any(named: 'skipAuth'),
        ),
      ).thenAnswer((_) async => {'message': 'Đã gửi thông báo tới 10 nhân viên'});

      final okRes = await repo.sendInternalAnnouncement(
        const InternalAnnouncementInput(
          category: 'general',
          priority: 'normal',
          title: 'Lịch tập huấn',
          message: 'Toàn trường tham dự sáng thứ 6',
          roles: ['teacher', 'chef'],
        ),
      );
      expect(okRes.isSuccess, isTrue);

      final body =
          verify(
                () => client.post(ApiEndpoints.hrInternalAnnouncements, body: captureAny(named: 'body')),
              ).captured.single
              as Map<String, Object?>;
      expect(body['category'], 'general');
      expect(body['priority'], 'normal');
      expect((body['requestId']! as String).isNotEmpty, isTrue);
    });

    test('F-26 P1-3: sendInternalAnnouncement giữ nguyên requestId cố định từ input qua các lần thử lại', () async {
      when(
        () => client.post(
          ApiEndpoints.hrInternalAnnouncements,
          body: any(named: 'body'),
          headers: any(named: 'headers'),
          cancellation: any(named: 'cancellation'),
          skipAuth: any(named: 'skipAuth'),
        ),
      ).thenAnswer((_) async => {'message': 'Đã gửi thông báo'});

      const input = InternalAnnouncementInput(
        category: 'general',
        priority: 'normal',
        title: 'Nhắc họp tổ',
        message: 'Họp 16h30',
        roles: ['teacher'],
        requestId: 'fixed_req_key_1234567890',
      );
      await repo.sendInternalAnnouncement(input);
      await repo.sendInternalAnnouncement(input);

      final bodies = verify(
        () => client.post(ApiEndpoints.hrInternalAnnouncements, body: captureAny(named: 'body')),
      ).captured;
      expect(bodies.length, 2);
      expect((bodies[0] as Map<String, Object?>)['requestId'], 'fixed_req_key_1234567890');
      expect((bodies[1] as Map<String, Object?>)['requestId'], 'fixed_req_key_1234567890');
    });
  });
}
