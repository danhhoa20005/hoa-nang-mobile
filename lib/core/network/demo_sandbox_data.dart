/// Dữ liệu giả lập chuẩn hợp đồng JSON nhánh `feature/teacher-student-import`
/// phục vụ trải nghiệm trực tiếp trên Máy ảo (Simulator/Emulator) cho 3 vai trò
/// (`phuhuynh.demo`, `giaovien.demo`, `baove.demo`) thuộc giai đoạn P0.
abstract final class DemoSandboxData {
  static const Map<String, Map<String, dynamic>> usersByRole = {
    'parent': {
      '_id': 'usr_parent_01',
      'username': 'phuhuynh.demo',
      'fullName': 'Nguyễn Thị Minh Anh (Phụ huynh)',
      'email': 'minhanh.ph@hoanang.edu.vn',
      'phone': '0909123456',
      'role': 'parent',
      'studentIds': ['st_demo_01', 'st_demo_02'],
      'permissions': ['students:read', 'attendance:read', 'tuition:read'],
    },
    'teacher': {
      '_id': 'usr_teacher_01',
      'username': 'giaovien.demo',
      'fullName': 'Cô Trần Thu Hà (GV Chủ nhiệm)',
      'email': 'thuha.gv@hoanang.edu.vn',
      'phone': '0912345678',
      'role': 'teacher',
      'employeeId': 'emp_teacher_01',
      'permissions': ['classrooms:read', 'attendance:write', 'care:write'],
    },
    'guard': {
      '_id': 'usr_guard_01',
      'username': 'baove.demo',
      'fullName': 'Chú Lê Văn Hùng (Bảo vệ trực cổng)',
      'email': 'vanhung.bv@hoanang.edu.vn',
      'phone': '0987654321',
      'role': 'guard',
      'employeeId': 'emp_guard_01',
      'permissions': ['guard:read', 'guard:write'],
    },
  };

  static const List<Map<String, dynamic>> students = [
    {
      '_id': 'st_demo_01',
      'studentCode': 'HS-2026-000101',
      'fullName': 'Nguyễn An Nhiên',
      'dateOfBirth': '2022-04-15',
      'gender': 'female',
      'status': 'studying',
      'classroomId': {'_id': 'cls_mam_01', 'name': 'Lớp Mầm Hoa Hướng Dương'},
      'allergies': ['Hải sản có vỏ', 'Đậu phộng'],
      'disease': 'Viêm mũi dị ứng khi trời lạnh',
      'notes': 'Bé ngoan, thích vẽ tranh và múa hát.',
      'emergencyContact': {
        'name': 'Nguyễn Văn Khoa (Bố)',
        'phone': '0909888777',
        'relationship': 'Bố ruột',
      },
      'authorizedPickers': [
        {
          '_id': 'pk_01',
          'fullName': 'Nguyễn Thị Minh Anh',
          'relationship': 'Mẹ ruột',
          'phone': '0909123456',
          'idCardNumber': '079192001234',
          'vehicleType': 'Xe máy Honda Lead',
          'vehiclePlate': '59P1-889.99',
        },
        {
          '_id': 'pk_02',
          'fullName': 'Trần Thị Mai',
          'relationship': 'Bà ngoại',
          'phone': '0903456789',
          'idCardNumber': '079065004567',
        },
      ],
    },
    {
      '_id': 'st_demo_02',
      'studentCode': 'HS-2026-000102',
      'fullName': 'Nguyễn Minh Khôi',
      'dateOfBirth': '2021-09-20',
      'gender': 'male',
      'status': 'studying',
      'classroomId': {'_id': 'cls_choi_02', 'name': 'Lớp Chồi Hoa Sen'},
      'allergies': <String>[],
      'disease': 'Sức khỏe bình thường',
      'notes': 'Bé năng động, ăn giỏi và thích lắp ráp Lego.',
      'emergencyContact': {
        'name': 'Nguyễn Thị Minh Anh (Mẹ)',
        'phone': '0909123456',
        'relationship': 'Mẹ ruột',
      },
      'authorizedPickers': [
        {
          '_id': 'pk_01',
          'fullName': 'Nguyễn Thị Minh Anh',
          'relationship': 'Mẹ ruột',
          'phone': '0909123456',
          'vehiclePlate': '59P1-889.99',
        },
      ],
    },
  ];

  static const List<Map<String, dynamic>> classrooms = [
    {
      '_id': 'cls_mam_01',
      'name': 'Lớp Mầm Hoa Hướng Dương',
      'grade': 'Mầm (3-4 tuổi)',
      'schoolYear': '2026-2027',
      'roomNumber': 'P.102 - Khu A',
      'maxSize': 25,
      'status': 'active',
      'statistics': {'currentStudents': 22},
      'teachers': [
        {
          '_id': 'usr_teacher_01',
          'fullName': 'Cô Trần Thu Hà',
          'role': 'homeroom',
          'phone': '0912345678',
        },
      ],
    },
    {
      '_id': 'cls_choi_02',
      'name': 'Lớp Chồi Hoa Sen',
      'grade': 'Chồi (4-5 tuổi)',
      'schoolYear': '2026-2027',
      'roomNumber': 'P.201 - Khu B',
      'maxSize': 28,
      'status': 'active',
      'statistics': {'currentStudents': 26},
      'teachers': [
        {
          '_id': 'usr_teacher_01',
          'fullName': 'Cô Trần Thu Hà',
          'role': 'assistant',
          'phone': '0912345678',
        },
      ],
    },
  ];
}
