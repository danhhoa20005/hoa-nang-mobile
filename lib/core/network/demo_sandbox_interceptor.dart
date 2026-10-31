import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import 'demo_sandbox_data.dart';
import 'demo_sandbox_ext_data.dart';
import 'demo_sandbox_p1_p3_data.dart';

/// Interceptor hỗ trợ Chế độ Trải nghiệm Nhanh trên Máy ảo (`Demo Sandbox`)
/// cho 3 tài khoản mẫu (`phuhuynh.demo`, `giaovien.demo`, `baove.demo`).
class DemoSandboxInterceptor extends Interceptor {
  static const Map<String, String> _demoUsernameToRole = {
    'phuhuynh.demo': 'parent',
    'giaovien.demo': 'teacher',
    'baove.demo': 'guard',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (path == ApiEndpoints.login && method == 'POST') {
      final body = options.data;
      final username = body is Map
          ? (body['username'] ?? '').toString().trim().toLowerCase()
          : '';
      final role = _demoUsernameToRole[username];
      if (role != null) {
        return handler.resolve(
          _ok(options, {
            'message': 'Đăng nhập chế độ trải nghiệm thành công.',
            'token': 'demo-jwt-$role',
            'user': DemoSandboxData.usersByRole[role]!,
          }),
        );
      }
    }

    final authHeader = (options.headers['Authorization'] ?? '').toString();
    if (!authHeader.startsWith('Bearer demo-jwt-')) {
      return handler.next(options);
    }

    final role = authHeader.replaceFirst('Bearer demo-jwt-', '').trim();
    return handler.resolve(
      _ok(options, _buildSandboxResponse(role, method, path)),
    );
  }

  Response<dynamic> _ok(RequestOptions options, dynamic data) =>
      Response<dynamic>(requestOptions: options, statusCode: 200, data: data);

  dynamic _buildSandboxResponse(String role, String method, String path) {
    if (path == ApiEndpoints.me) {
      return DemoSandboxData.usersByRole[role] ??
          DemoSandboxData.usersByRole['parent'];
    }
    if (path == ApiEndpoints.students) {
      return {
        'data': DemoSandboxData.students,
        'pagination': {'page': 1, 'limit': 20, 'total': 2, 'totalPages': 1},
      };
    }
    if (path.startsWith('${ApiEndpoints.students}/')) {
      if (path.endsWith('/daily-reports')) {
        return {'data': DemoSandboxExtData.dailyReports};
      }
      if (path.endsWith('/transfer-history')) {
        return {'data': const <Map<String, dynamic>>[]};
      }
      final id = path.split('/').last;
      final found = DemoSandboxData.students.firstWhere(
        (s) => s['_id'] == id,
        orElse: () => DemoSandboxData.students.first,
      );
      return {'data': found};
    }
    if (path == ApiEndpoints.classrooms) {
      return {'data': DemoSandboxData.classrooms};
    }
    if (path.startsWith('${ApiEndpoints.classrooms}/')) {
      final id = path.split('/').last;
      final found = DemoSandboxData.classrooms.firstWhere(
        (c) => c['_id'] == id,
        orElse: () => DemoSandboxData.classrooms.first,
      );
      return {'data': found};
    }
    if (path.startsWith('/api/attendance')) {
      return {
        'data': path == ApiEndpoints.leaveRequests
            ? DemoSandboxExtData.leaveRequests
            : DemoSandboxExtData.attendanceRecords,
      };
    }
    if (path == ApiEndpoints.classAnnouncements) {
      return {'data': DemoSandboxP1P3Data.classAnnouncements};
    }
    if (path == ApiEndpoints.classCareReports) {
      return {'data': DemoSandboxP1P3Data.classCareReports};
    }
    if (path.startsWith(ApiEndpoints.pickups)) {
      return {'data': DemoSandboxP1P3Data.pickups};
    }
    if (path.startsWith('/api/finance/tuition/student/')) {
      return {'data': DemoSandboxExtData.tuitionInvoices};
    }
    if (path.startsWith('/api/finance/payment/invoice/')) {
      return {'data': DemoSandboxExtData.invoicePayments};
    }
    if (path.startsWith('/api/finance/receipt/')) {
      return {
        'data': {
          '_id': 'pay_demo_01',
          'receiptNumber': 'BL-2026-000889',
          'amount': 2500000,
          'studentName': 'Nguyễn An Nhiên',
          'period': '10-2026',
          'paymentMethod': 'bank_transfer',
          'paidAt': '2026-10-08T09:15:00.000Z',
          'collectedByName': 'Kế toán Lê Thu Trang',
          'note': 'Biên lai thu học phí điện tử kỳ 10-2026',
        },
      };
    }
    if (path.startsWith('/api/notifications')) {
      return {
        'data': DemoSandboxExtData.notifications,
        'unread': 1,
        'pagination': {'page': 1, 'limit': 20, 'total': 2, 'totalPages': 1},
      };
    }
    if (path == ApiEndpoints.chatContacts) {
      return {'data': DemoSandboxP1P3Data.chatContacts};
    }
    if (path == ApiEndpoints.chatConversations) {
      return method == 'POST'
          ? {'data': DemoSandboxP1P3Data.chatConversations.first}
          : {'data': DemoSandboxP1P3Data.chatConversations};
    }
    if (path.endsWith('/messages')) {
      return {'data': DemoSandboxP1P3Data.chatMessages};
    }
    if (path == ApiEndpoints.parentTeacherEvaluationContext) {
      return {'data': DemoSandboxP1P3Data.evaluationContext};
    }
    if (path == ApiEndpoints.guardDashboard) {
      return {'data': DemoSandboxExtData.guardDashboard};
    }
    if (path == ApiEndpoints.myTimekeeping) {
      return {
        'records': [
          {
            '_id': 'tk_01',
            'workDate': '2026-10-30',
            'status': 'present',
            'checkInTime': '07:05',
            'shiftName': 'Ca hành chính (07:00 - 17:00)',
          },
        ],
        'corrections': const <Map<String, dynamic>>[],
      };
    }
    if (path == ApiEndpoints.myPayroll) {
      return {
        'data': [DemoSandboxP1P3Data.staffPayroll],
      };
    }
    if (path.startsWith('/api/nutrition/menus')) {
      return {'data': DemoSandboxExtData.weeklyMenus};
    }
    if (path.startsWith('/api/nutrition/classrooms/')) {
      return {
        'data': {
          'classroomId': 'cls_mam_01',
          'className': 'Lớp Mầm Hoa Hướng Dương',
          'allergicStudentsCount': 1,
          'students': [
            {
              'studentId': 'st_demo_01',
              'studentName': 'Nguyễn An Nhiên',
              'allergies': ['Hải sản có vỏ', 'Đậu phộng'],
              'dietaryNote': 'Thay tôm bằng thịt heo nạc trong bữa trưa.',
            },
          ],
        },
      };
    }
    return {'data': const <dynamic>[]};
  }
}
