import 'package:flutter_test/flutter_test.dart';
import 'package:hoa_nang_mobile/features/auth/data/models/user_model.dart';
import 'package:hoa_nang_mobile/features/auth/domain/entities/user.dart';

void main() {
  group('UserModel', () {
    test('giải mã chính xác tài khoản Phụ huynh và danh sách studentIds', () {
      final json = <String, dynamic>{
        '_id': 'u_parent_01',
        'username': 'phuhuynh01',
        'role': 'parent',
        'status': 'active',
        'profile': <String, dynamic>{
          'fullName': 'Nguyễn Thị Lan',
          'phone': '0901234567',
          'email': 'lan.nguyen@example.com',
        },
        'parentInfo': <String, dynamic>{
          'studentIds': <dynamic>[
            'st_01',
            <String, dynamic>{'_id': 'st_02'},
          ],
        },
      };

      final entity = UserModel.fromJson(json).toEntity();

      expect(entity.id, 'u_parent_01');
      expect(entity.role, UserRole.parent);
      expect(entity.isParent, isTrue);
      expect(entity.isTeacher, isFalse);
      expect(entity.isAdminOrStaff, isFalse);
      expect(entity.fullName, 'Nguyễn Thị Lan');
      expect(entity.linkedStudentIds, const ['st_01', 'st_02']);
    });

    test('nhận diện đúng vai trò admin/staff thuộc nhóm quản trị web', () {
      final json = <String, dynamic>{
        '_id': 'u_admin_01',
        'username': 'admin01',
        'role': 'admin',
      };

      final entity = UserModel.fromJson(json).toEntity();

      expect(entity.role, UserRole.admin);
      expect(entity.isAdminOrStaff, isTrue);
      expect(entity.isParent, isFalse);
    });
  });
}
