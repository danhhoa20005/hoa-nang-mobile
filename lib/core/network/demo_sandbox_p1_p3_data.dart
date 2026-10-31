/// Dữ liệu giả lập cho các phân hệ P0 bổ sung (Đón trẻ, Thông báo lớp, Sổ chăm sóc lớp)
/// và toàn bộ các phân hệ P1, P2, P3 (Chat, Đổi hồ sơ, Góp ý, Đánh giá GV, Chấm công, Nhân sự)
/// phục vụ trải nghiệm trực tiếp trên Máy ảo iPhone 17 Pro.
abstract final class DemoSandboxP1P3Data {
  static const List<Map<String, dynamic>> pickups = [
    {
      '_id': 'pk_rec_01',
      'studentId': {'_id': 'st_demo_01', 'fullName': 'Nguyễn An Nhiên'},
      'classroomId': {'_id': 'cls_mam_01', 'name': 'Lớp Mầm Hoa Hướng Dương'},
      'pickerId': 'pk_01',
      'pickerFullName': 'Nguyễn Thị Minh Anh',
      'pickerRelationship': 'Mẹ ruột',
      'pickerPhone': '0909123456',
      'pickupDate': '2026-10-30',
      'expectedPickupTime': '16:45',
      'status': 'scheduled',
      'note': 'Mẹ đón bé sớm 15 phút để đi học vẽ.',
      'pickupQrPayload': 'HOANANG:PICKUP:pk_rec_01:st_demo_01',
    },
  ];

  static const List<Map<String, dynamic>> classAnnouncements = [
    {
      '_id': 'ann_01',
      'classroomId': 'cls_mam_01',
      'title': 'Lịch dã ngoại Thảo Cầm Viên thứ Sáu tuần này',
      'content':
          'Quý phụ huynh vui lòng chuẩn bị mũ rộng vành, bình nước cá nhân và áo đồng phục cam cho các bé trước 07:30 sáng thứ Sáu.',
      'authorName': 'Cô Trần Thu Hà',
      'createdAt': '2026-10-30T07:00:00.000Z',
    },
  ];

  static const List<Map<String, dynamic>> classCareReports = [
    {
      '_id': 'ccr_01',
      'classroomId': 'cls_mam_01',
      'reportDate': '2026-10-30',
      'activities':
          'Cả lớp học nhận biết màu sắc và vận động theo nhạc bài "Bé khỏe bé ngoan".',
      'meals': 'Thực đơn trưa: Cá hồi sốt cam, canh cải ngọt nấu tôm.',
      'sleep': '22/22 bé ngủ trưa ngoan từ 11:45 đến 14:00.',
      'health': 'Sĩ số 22/22 bé khỏe mạnh, không có ca sốt.',
      'studentNotes': [
        {
          'studentId': 'st_demo_01',
          'studentName': 'Nguyễn An Nhiên',
          'note': 'Bé ăn phần thịt heo riêng do dị ứng tôm.',
        },
      ],
    },
  ];

  static const List<Map<String, dynamic>> chatContacts = [
    {
      '_id': 'usr_teacher_01',
      'fullName': 'Cô Trần Thu Hà (GV Chủ nhiệm)',
      'role': 'teacher',
      'studentId': 'st_demo_01',
      'studentName': 'Nguyễn An Nhiên',
      'className': 'Lớp Mầm Hoa Hướng Dương',
    },
  ];

  static const List<Map<String, dynamic>> chatConversations = [
    {
      '_id': 'conv_demo_01',
      'otherUser': {
        '_id': 'usr_teacher_01',
        'fullName': 'Cô Trần Thu Hà (GV Chủ nhiệm)',
        'role': 'teacher',
      },
      'student': {'_id': 'st_demo_01', 'fullName': 'Nguyễn An Nhiên'},
      'classroom': {'_id': 'cls_mam_01', 'name': 'Lớp Mầm Hoa Hướng Dương'},
      'lastMessageText':
          'Dạ vâng cô, chiều nay 16:45 mẹ ghé đón bé An Nhiên ạ!',
      'lastMessageAt': '2026-10-30T08:30:00.000Z',
      'unreadCount': 1,
    },
  ];

  static const List<Map<String, dynamic>> chatMessages = [
    {
      '_id': 'msg_01',
      'conversationId': 'conv_demo_01',
      'senderId': 'usr_teacher_01',
      'body':
          'Chào mẹ, sáng nay bé An Nhiên vào lớp rất vui vẻ và ăn sáng hết suất ạ.',
      'createdAt': '2026-10-30T08:15:00.000Z',
    },
    {
      '_id': 'msg_02',
      'conversationId': 'conv_demo_01',
      'senderId': 'usr_parent_01',
      'body': 'Dạ vâng cô, chiều nay 16:45 mẹ ghé đón bé An Nhiên ạ!',
      'createdAt': '2026-10-30T08:30:00.000Z',
    },
  ];

  static const Map<String, dynamic> evaluationContext = {
    'period': '10-2026',
    'targets': [
      {
        'studentId': 'st_demo_01',
        'studentName': 'Nguyễn An Nhiên',
        'classroomId': 'cls_mam_01',
        'className': 'Lớp Mầm Hoa Hướng Dương',
        'teacherId': 'usr_teacher_01',
        'teacherName': 'Cô Trần Thu Hà',
        'alreadyEvaluated': false,
      },
    ],
    'history': <Map<String, dynamic>>[],
  };

  static const Map<String, dynamic> staffPayroll = {
    '_id': 'pay_slip_10_2026',
    'employeeId': 'emp_teacher_01',
    'period': '10-2026',
    'workingDays': 22,
    'standardDays': 22,
    'baseSalary': 9500000,
    'allowance': 2000000,
    'bonus': 1000000,
    'deduction': 450000,
    'netSalary': 12050000,
    'status': 'confirmed',
  };
}
