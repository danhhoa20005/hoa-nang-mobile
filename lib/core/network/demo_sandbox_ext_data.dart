/// Dữ liệu giả lập mở rộng cho các phân hệ P0 (Điểm danh, Học phí, Sổ chăm sóc, Thông báo)
/// và P1, P2, P3 phục vụ chạy thử trực tiếp trên Máy ảo (Simulator/Emulator).
abstract final class DemoSandboxExtData {
  static const List<Map<String, dynamic>> attendanceRecords = [
    {
      '_id': 'att_01',
      'studentId': {'_id': 'st_demo_01', 'fullName': 'Nguyễn An Nhiên'},
      'classroomId': 'cls_mam_01',
      'attendDate': '2026-10-30',
      'status': 'present',
      'checkInTime': '07:35',
      'note': 'Bé đến lớp đúng giờ, vui vẻ.',
    },
    {
      '_id': 'att_02',
      'studentId': {'_id': 'st_demo_02', 'fullName': 'Nguyễn Minh Khôi'},
      'classroomId': 'cls_choi_02',
      'attendDate': '2026-10-30',
      'status': 'present',
      'checkInTime': '07:40',
      'note': 'Sức khỏe tốt.',
    },
  ];

  static const List<Map<String, dynamic>> dailyReports = [
    {
      '_id': 'dr_01',
      'studentId': 'st_demo_01',
      'reportDate': '2026-10-30',
      'activities': 'Bé tham gia giờ học vẽ hoa hướng dương rất hào hứng.',
      'meals': 'Ăn hết 100% suất trưa và uống hết sữa chiều.',
      'sleep': 'Ngủ trưa sâu giấc từ 11:45 đến 14:00.',
      'health': 'Thân nhiệt 36.6°C, sức khỏe bình thường.',
    },
  ];

  static const List<Map<String, dynamic>> leaveRequests = [
    {
      '_id': 'lv_01',
      'studentId': {'_id': 'st_demo_01', 'fullName': 'Nguyễn An Nhiên'},
      'startDate': '2026-10-28',
      'endDate': '2026-10-28',
      'reason': 'Gia đình đưa bé đi khám răng định kỳ.',
      'status': 'approved',
      'reviewNote': 'Cô giáo đã ghi nhận.',
    },
  ];

  static const List<Map<String, dynamic>> tuitionInvoices = [
    {
      '_id': 'inv_10_2026',
      'studentId': 'st_demo_01',
      'period': '10-2026',
      'tuitionBase': 2200000,
      'mealFee': 950000,
      'busFee': 450000,
      'extraFee': 200000,
      'discount': 100000,
      'totalAmount': 3700000,
      'paidAmount': 2500000,
      'status': 'partial',
      'dueDate': '2026-10-15T00:00:00.000Z',
      'note': 'Học phí tháng 10/2026',
    },
  ];

  static const List<Map<String, dynamic>> invoicePayments = [
    {
      '_id': 'pay_demo_01',
      'invoiceId': 'inv_10_2026',
      'amount': 2500000,
      'paymentMethod': 'bank_transfer',
      'paidAt': '2026-10-08T09:15:00.000Z',
      'collectedByName': 'Kế toán Lê Thu Trang',
      'note': 'Chuyển khoản đợt 1 kỳ 10-2026',
    },
  ];

  static const List<Map<String, dynamic>> notifications = [
    {
      '_id': 'ntf_01',
      'title': 'Thông báo thực đơn dinh dưỡng tuần mới',
      'message':
          'Nhà trường đã cập nhật thực đơn tuần 44 với các món giàu vitamin C tăng đề kháng cho bé.',
      'type': 'announcement',
      'isRead': false,
      'createdAt': '2026-10-30T08:00:00.000Z',
    },
    {
      '_id': 'ntf_02',
      'title': 'Xác nhận điểm danh sáng nay',
      'message': 'Bé Nguyễn An Nhiên đã vào lớp lúc 07:35 cùng Cô Trần Thu Hà.',
      'type': 'attendance',
      'isRead': true,
      'createdAt': '2026-10-30T07:36:00.000Z',
    },
  ];

  static const Map<String, dynamic> guardDashboard = {
    'date': '2026-10-30',
    'visitorsInsideCount': 1,
    'openIncidentsCount': 1,
    'visitorsInside': [
      {
        '_id': 'vis_01',
        'fullName': 'Phạm Quốc Tuấn',
        'phone': '0938112233',
        'organization': 'Công ty Thực phẩm Sạch GreenFood',
        'purpose': 'Giao thực phẩm tươi sống bếp ăn bán trú',
        'hostName': 'Cô Nguyễn Bếp Trưởng',
        'vehiclePlate': '51C-456.78',
        'status': 'inside',
        'checkInAt': '2026-10-30T06:45:00.000Z',
      },
    ],
    'incidents': [
      {
        '_id': 'inc_01',
        'category': 'facility',
        'severity': 'minor',
        'location': 'Cổng phụ khu B',
        'description': 'Đèn chiếu sáng bảng hiệu cổng phụ nhấp nháy.',
        'actionTaken': 'Đã báo bộ phận kỹ thuật kiểm tra bóng đèn.',
        'status': 'open',
        'occurredAt': '2026-10-30T06:30:00.000Z',
      },
    ],
  };

  static const List<Map<String, dynamic>> weeklyMenus = [
    {
      '_id': 'menu_w44',
      'title': 'Thực đơn Tuần 44 (26/10 - 30/10/2026)',
      'weekStartDate': '2026-10-26',
      'weekEndDate': '2026-10-30',
      'classroomId': 'cls_mam_01',
      'status': 'published',
      'nutritionNote':
          'Đảm bảo 680 kcal/ngày tại trường, không dùng hải sản có vỏ cho trẻ dị ứng.',
      'days': [
        {
          'dayOfWeek': 'Thứ Hai',
          'date': '2026-10-26',
          'breakfast': 'Cháo thịt bằm bí đỏ + Sữa tươi',
          'lunch': 'Cơm mềm, Cá hồi áp chảo sốt cam, Canh cải ngọt nấu tôm',
          'afternoonSnack': 'Sữa chua trái cây + Bánh flan',
          'totalCalories': 690,
          'allergens': ['Hải sản có vỏ', 'Sữa'],
        },
        {
          'dayOfWeek': 'Thứ Ba',
          'date': '2026-10-27',
          'breakfast': 'Nui nấu xương gà rau củ',
          'lunch': 'Cơm mềm, Thịt viên sốt cà chua, Canh bí đao',
          'afternoonSnack': 'Sinh tố bơ + Bánh quy bơ',
          'totalCalories': 675,
          'allergens': ['Trứng'],
        },
      ],
    },
  ];
}
