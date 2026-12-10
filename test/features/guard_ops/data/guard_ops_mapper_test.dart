import 'package:flutter_test/flutter_test.dart';
import 'package:school_mobile/features/guard_ops/data/mappers/guard_dashboard_mapper.dart';
import 'package:school_mobile/features/guard_ops/data/mappers/guard_gate_mapper.dart';
import 'package:school_mobile/features/guard_ops/data/mappers/guard_logs_mapper.dart';
import 'package:school_mobile/features/guard_ops/domain/entities/guard_dashboard_entities.dart';

void main() {
  group('GuardDashboardMapper', () {
    test('map an toàn DTO tổng quan rút gọn cho guard (không có studentsInside/sĩ số)', () {
      final summary = GuardDashboardMapper.dashboard({
        'date': '2026-12-03',
        'summary': {'visitorsInside': 2, 'openIncidents': 1},
        'visitorsInside': [
          {
            '_id': 'v1',
            'fullName': 'Nguyễn Văn Khách',
            'purpose': 'Giao hồ sơ',
            'hostName': 'Cô Lan',
            'visitDate': '2026-12-03',
            'status': 'inside',
            'identityLast4': '8899',
          },
        ],
        'incidents': [
          {
            '_id': 'i1',
            'incidentDate': '2026-12-03',
            'category': 'unauthorized_person',
            'severity': 'serious',
            'location': 'Cổng phụ',
            'description': 'Phát hiện người lạ đứng gần cổng',
            'status': 'open',
          },
        ],
        'priorityIncidents': [],
        'handovers': [
          {
            '_id': 'h1',
            'handoverDate': '2026-12-03',
            'shiftName': 'morning',
            'receiverId': 'u2',
            'receiverName': 'Anh Hùng',
            'handedOverBy': 'u1',
            'handedOverByName': 'Anh Nam',
            'status': 'pending',
            'visitorsRemaining': 2,
            'openIncidents': 1,
          },
        ],
      });

      expect(summary.dateKey, '2026-12-03');
      expect(summary.visitorsInsideCount, 2);
      expect(summary.openIncidentsCount, 1);
      expect(summary.enrolledCount, isNull);
      expect(summary.arrivedCount, isNull);
      expect(summary.departedCount, isNull);
      expect(summary.remainingCount, isNull);
      expect(summary.pendingHandoversCount, 1);
      expect(summary.handovers.single.childrenRemaining, isNull);
      expect(summary.handovers.single.canAcceptBy('u2'), isTrue);
      expect(summary.handovers.single.canAcceptBy('u1'), isFalse);
    });

    test('map chế độ khẩn cấp null và đang hoạt động', () {
      expect(GuardDashboardMapper.emergencyMode(null), isNull);

      final active = GuardDashboardMapper.emergencyMode({
        '_id': 'em1',
        'level': 'lockdown',
        'title': 'Phong tỏa cổng chính',
        'instructions': 'Đóng cổng ngay và kiểm tra toàn bộ khu vực sân',
        'status': 'active',
        'activatedByName': 'Bảo vệ Minh',
        'activatedAt': '2026-12-03T02:10:00.000Z',
      });

      expect(active, isNotNull);
      expect(active!.isActive, isTrue);
      expect(active.level, GuardEmergencyLevel.lockdown);
      expect(active.activatedByName, 'Bảo vệ Minh');
    });

    test('map sự kiện quét khuôn mặt Hikvision live-events', () {
      final evt = GuardDashboardMapper.liveScanEvent({
        'id': 'evt-1',
        'type': 'STUDENT_GATE_SCAN',
        'tone': 'success',
        'title': 'Bé vào cổng',
        'message': 'Bé Minh Anh vừa quét khuôn mặt tại Cổng chính',
        'subjectType': 'STUDENT',
        'fullName': 'Bé Minh Anh',
        'className': 'Lớp Mầm 1',
        'deviceName': 'Hikvision Cổng 1',
        'occurredAt': '2026-12-03T00:30:00.000Z',
      });

      expect(evt.id, 'evt-1');
      expect(evt.fullName, 'Bé Minh Anh');
      expect(evt.deviceName, 'Hikvision Cổng 1');
      expect(evt.occurredAt, isNotNull);
    });
  });

  group('GuardGateMapper', () {
    test('map học sinh từ /guard/students với phoneLast4, identityCardLast4 và alias idLast4', () {
      final student = GuardGateMapper.studentSummary({
        '_id': 's1',
        'fullName': 'Bé Gia Bảo',
        'studentCode': 'HS001',
        'classroomId': 'c1',
        'className': 'Lớp Chồi 1',
        'emergencyContact': {'name': 'Chị Hương', 'relationship': 'Mẹ', 'phoneLast4': '4321'},
        'authorizedPickers': [
          {
            '_id': 'p1',
            'fullName': 'Anh Tuấn',
            'relationship': 'Bố',
            'phoneLast4': '6789',
            'identityCardLast4': '1122',
            'photoURL': 'https://cdn.kindexa.vn/p1.jpg',
            'vehicleType': 'Xe máy',
            'vehiclePlate': '59X3-12345',
          },
          {'_id': 'p2', 'fullName': 'Bà Hoa', 'relationship': 'Bà ngoại', 'phoneLast4': '0011', 'idLast4': '3344'},
        ],
      });

      expect(student.emergencyPhoneLast4, '4321');
      expect(student.authorizedPickers, hasLength(2));
      expect(student.authorizedPickers[0].phoneLast4, '6789');
      expect(student.authorizedPickers[0].identityCardLast4, '1122');
      expect(student.authorizedPickers[0].hasPhoto, isTrue);
      expect(student.authorizedPickers[0].hasVehiclePlate, isTrue);
      expect(student.authorizedPickers[1].identityCardLast4, '3344');
      expect(student.authorizedPickers[1].hasPhoto, isFalse);
    });

    test('map pickup roster làm giàu photoUrl/vehiclePlate từ scheduledPickup và tính cờ bắt buộc', () {
      final roster = GuardGateMapper.pickupRoster({
        'classroom': {'_id': 'c1', 'name': 'Lớp Mầm 1'},
        'pickupDate': '2026-12-03',
        'summary': {'totalStudents': 1, 'presentCount': 1, 'departedCount': 0, 'waitingCount': 1},
        'roster': [
          {
            'studentId': 's1',
            'studentCode': 'HS001',
            'fullName': 'Bé Minh Anh',
            'attendanceStatus': 'present',
            'isPresentToday': true,
            'pickerOptions': [
              {'key': 'p1', 'pickerId': 'p1', 'fullName': 'Anh Tuấn', 'phone': '0901234567', 'relationship': 'Bố'},
            ],
            'scheduledPickup': {
              '_id': 'rec1',
              'studentId': 's1',
              'pickupDate': '2026-12-03',
              'status': 'scheduled',
              'expectedPickupTime': '16:30',
              'picker': {
                'pickerId': 'p1',
                'fullName': 'Anh Tuấn',
                'relationship': 'Bố',
                'photoURL': 'https://cdn.kindexa.vn/tuan.jpg',
                'vehiclePlate': '51G-99999',
              },
            },
            'departed': false,
          },
        ],
      });

      expect(roster.classroomName, 'Lớp Mầm 1');
      expect(roster.items.single.hasScheduledPickup, isTrue);
      expect(roster.items.single.scheduledPickup!.picker.requiresPhotoComparison, isTrue);
      expect(roster.items.single.scheduledPickup!.picker.requiresVehicleComparison, isTrue);
      expect(roster.items.single.pickerOptions.single.requiresPhotoComparison, isTrue);
      expect(roster.items.single.pickerOptions.single.requiresVehicleComparison, isTrue);
    });

    test('map kết quả giải mã QR cả pickup và student', () {
      final pickupQr = GuardGateMapper.qrResolve({
        'type': 'pickup',
        'pickup': {
          '_id': 'rec9',
          'studentId': 's1',
          'studentName': 'Bé An',
          'pickupDate': '2026-12-03',
          'status': 'scheduled',
          'picker': {'fullName': 'Chị Mai'},
        },
      });
      expect(pickupQr.isPickup, isTrue);
      expect(pickupQr.pickup!.id, 'rec9');

      final studentQr = GuardGateMapper.qrResolve({
        'type': 'student',
        'student': {
          '_id': 's2',
          'fullName': 'Bé Bình',
          'studentCode': 'HS002',
          'className': 'Lớp Lá 1',
          'gateStatus': 'not_recorded',
        },
      });
      expect(studentQr.isStudent, isTrue);
      expect(studentQr.gateStatus, 'not_recorded');
    });

    test('map phản hồi OTP đón hộ (challengeId, phoneLast4, expiresAt, message)', () {
      final challenge = GuardGateMapper.otpChallenge({
        'success': true,
        'message': 'Đã gửi OTP tới phụ huynh',
        'data': {'challengeId': 'otp-ch-1', 'phoneLast4': '5678', 'expiresAt': '2026-12-03T09:40:00.000Z'},
      });
      expect(challenge.challengeId, 'otp-ch-1');
      expect(challenge.phoneLast4, '5678');
      expect(challenge.expiresAt, isNotNull);
      expect(challenge.message, 'Đã gửi OTP tới phụ huynh');
    });
  });

  group('GuardLogsMapper', () {
    test('map biên bản bàn giao ca rút gọn không có childrenSnapshot/childrenRemaining và kiểm tra canAcceptBy', () {
      final pending = GuardDashboardMapper.handover({
        '_id': 'ho-1',
        'handoverDate': '2026-12-03',
        'shiftName': 'afternoon',
        'receiverId': 'u-recv',
        'receiverName': 'Anh Hùng',
        'handedOverBy': 'u-send',
        'handedOverByName': 'Anh Nam',
        'status': 'pending',
        'visitorsRemaining': 1,
        'openIncidents': 2,
        'visitorsSnapshot': [
          {'visitorId': 'v1', 'fullName': 'Anh Khách', 'hostName': 'Phòng kế toán'},
        ],
        'incidentsSnapshot': [
          {'incidentId': 'i1', 'location': 'Cổng chính', 'description': 'Kẹt cổng', 'status': 'in_progress'},
        ],
        'keysAndEquipment': 'Bộ đàm #1, khóa cổng phụ',
      });
      final accepted = GuardDashboardMapper.handover({
        '_id': 'ho-2',
        'handoverDate': '2026-12-03',
        'shiftName': 'morning',
        'receiverId': 'u-recv',
        'receiverName': 'Anh Hùng',
        'handedOverBy': 'u-send',
        'handedOverByName': 'Anh Nam',
        'status': 'accepted',
      });

      expect(pending.childrenRemaining, isNull);
      expect(pending.shiftName, GuardShiftName.afternoon);
      expect(pending.visitorsSnapshot.single.fullName, 'Anh Khách');
      expect(pending.incidentsSnapshot.single.location, 'Cổng chính');
      expect(pending.canAcceptBy('u-recv'), isTrue);
      expect(pending.canAcceptBy('u-send'), isFalse);
      expect(pending.canAcceptBy('u-other'), isFalse);
      expect(accepted.isAccepted, isTrue);
      expect(accepted.canAcceptBy('u-recv'), isFalse);
    });

    test('map sổ khách ra vào với identityLast4 và trạng thái inside/checked_out', () {
      final inside = GuardLogsMapper.visitor({
        '_id': 'v1',
        'fullName': 'Nguyễn Văn A',
        'purpose': 'Bảo trì điện',
        'hostName': 'Ban Giám hiệu',
        'visitDate': '2026-12-03',
        'identityLast4': '9012',
        'badgeNumber': 'K-04',
        'vehiclePlate': '59A-12345',
        'status': 'inside',
      });
      final out = GuardLogsMapper.visitor({
        '_id': 'v2',
        'fullName': 'Trần Thị B',
        'purpose': 'Liên hệ tuyển sinh',
        'hostName': 'Văn phòng',
        'visitDate': '2026-12-03',
        'status': 'checked_out',
        'checkOutAt': '2026-12-03T04:15:00.000Z',
      });

      expect(inside.isInside, isTrue);
      expect(inside.identityLast4, '9012');
      expect(inside.badgeNumber, 'K-04');
      expect(out.isCheckedOut, isTrue);
      expect(out.checkOutAt, isNotNull);
    });

    test('map sự cố, quyền sửa của bảo vệ và chỉ đạo quản lý', () {
      final openInc = GuardLogsMapper.incident({
        '_id': 'i1',
        'incidentDate': '2026-12-03',
        'category': 'equipment',
        'severity': 'normal',
        'location': 'Cổng chính',
        'description': 'Hỏng khóa cổng',
        'status': 'open',
        'managementNotes': [
          {'authorName': 'Hiệu trưởng Lan', 'authorRole': 'principal', 'note': 'Báo kỹ thuật xử lý ngay'},
        ],
      });
      final inProgressInc = GuardLogsMapper.incident({
        '_id': 'i1b',
        'incidentDate': '2026-12-03',
        'category': 'traffic',
        'severity': 'normal',
        'location': 'Cổng chính',
        'description': 'Phân luồng xe',
        'status': 'in_progress',
      });
      final handedOverInc = GuardLogsMapper.incident({
        '_id': 'i2',
        'incidentDate': '2026-12-03',
        'category': 'fire',
        'severity': 'emergency',
        'location': 'Bếp',
        'description': 'Báo khói',
        'status': 'handed_over',
      });
      final closedInc = GuardLogsMapper.incident({
        '_id': 'i3',
        'incidentDate': '2026-12-03',
        'category': 'other',
        'severity': 'normal',
        'location': 'Sân trước',
        'description': 'Đã xử lý xong',
        'status': 'closed',
      });

      expect(openInc.canGuardUpdate, isTrue);
      expect(inProgressInc.canGuardUpdate, isTrue);
      expect(openInc.managementNotes.single.note, 'Báo kỹ thuật xử lý ngay');
      expect(handedOverInc.canGuardUpdate, isFalse);
      expect(closedInc.canGuardUpdate, isFalse);
    });

    test('map đơn PO dự kiến và lượt xe giao hàng nhà cung cấp', () {
      final po = GuardLogsMapper.expectedOrder({
        '_id': 'po1',
        'orderCode': 'PO-2026-01',
        'supplierName': 'Thực phẩm Sạch ABC',
        'items': [
          {'itemName': 'Thịt heo', 'quantity': 10, 'unit': 'kg'},
          {'itemName': 'Rau cải', 'quantity': 5, 'unit': 'kg'},
        ],
      });
      final delivery = GuardLogsMapper.delivery({
        '_id': 'del1',
        'deliveryDate': '2026-12-03',
        'purchaseOrderId': 'po1',
        'orderCode': 'PO-2026-01',
        'supplierName': 'Thực phẩm Sạch ABC',
        'driverName': 'Anh Ba',
        'vehiclePlate': '51C-44556',
        'itemsDescription': 'Thịt heo × 10 kg',
        'recipientName': 'Bếp trưởng',
        'status': 'inside',
      });

      expect(po.itemsSummary, 'Thịt heo × 10 kg, Rau cải × 5 kg');
      expect(delivery.isInside, isTrue);
      expect(delivery.purchaseOrderId, 'po1');
    });
  });
}
