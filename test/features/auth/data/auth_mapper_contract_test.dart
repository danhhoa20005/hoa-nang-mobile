import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/core/errors/app_exception.dart';
import 'package:school_mobile/core/errors/failure.dart';
import 'package:school_mobile/features/auth/data/mappers/auth_mapper.dart';

void main() {
  group('AuthMapper — HN-027-M1 & HN-027-M7 API Contract Fixes', () {
    test(
      'HN-027-M1: đọc employeeCode ưu tiên từ employeeInfo.employeeId (hợp đồng backend) và fallback employeeCode',
      () {
        final fromEmployeeId = AuthMapper.user({
          '_id': 'u-1',
          'username': 'gv_lan',
          'role': 'teacher',
          'profile': {'fullName': 'Cô Lan'},
          'employeeInfo': {'employeeId': 'NV-2026-01', 'campus': 'Cơ sở 1', 'position': 'teacher'},
        });
        expect(fromEmployeeId.employeeCode, 'NV-2026-01');

        final prefersEmployeeIdOverLegacy = AuthMapper.user({
          '_id': 'u-2',
          'username': 'gv_mai',
          'role': 'teacher',
          'employeeInfo': {'employeeId': 'NV-PRIMARY', 'employeeCode': 'NV-LEGACY'},
        });
        expect(prefersEmployeeIdOverLegacy.employeeCode, 'NV-PRIMARY');

        final fallsBackWhenMissingOrEmpty = AuthMapper.user({
          '_id': 'u-3',
          'username': 'kt_hoa',
          'role': 'accountant',
          'employeeInfo': {'employeeId': '', 'employeeCode': 'KT-09'},
        });
        expect(fallsBackWhenMissingOrEmpty.employeeCode, 'KT-09');
      },
    );

    test('HN-027-M7: chặn phiên đăng nhập khi tenant.status là terminated (không phân biệt hoa/thường)', () {
      const userMap = <String, Object?>{'_id': 'u-1', 'username': 'parent_a', 'role': 'parent'};

      for (final status in const ['terminated', 'TERMINATED', 'suspended', 'locked', 'inactive', 'disabled']) {
        expect(
          () => AuthMapper.session(
            userMap: userMap,
            tenantMap: {'_id': 't-1', 'code': 'HN01', 'name': 'Hoa Nắng', 'status': status},
          ),
          throwsA(
            isA<AppException>().having((e) => e.failure, 'failure', const ForbiddenFailure(code: 'TENANT_SUSPENDED')),
          ),
          reason: 'Trạng thái tenant "$status" phải bị chặn fail-closed',
        );
      }

      final activeSession = AuthMapper.session(
        userMap: userMap,
        tenantMap: const {'_id': 't-1', 'code': 'HN01', 'name': 'Hoa Nắng', 'status': 'active'},
      );
      expect(activeSession.tenant.status, 'active');
    });
  });
}
