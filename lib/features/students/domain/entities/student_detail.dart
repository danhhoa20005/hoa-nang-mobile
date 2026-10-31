import 'package:equatable/equatable.dart';
import 'authorized_picker.dart';
import 'student_health_info.dart';
import 'student_summary.dart';

/// Thực thể Hồ sơ chi tiết học sinh trả về từ `GET /api/students/:id` (`mode = 'detail'`).
///
/// Chứa đầy đủ thông tin cơ bản ([summary]), sức khỏe/dị ứng ([healthInfo]),
/// danh sách người được ủy quyền đón ([authorizedPickers]) và ghi chú ([notes]).
class StudentDetail extends Equatable {
  const StudentDetail({
    required this.summary,
    this.schoolYear = '',
    this.address = '',
    this.nationality = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.notes = '',
    this.healthInfo = const StudentHealthInfo(),
    this.authorizedPickers = const [],
  });

  /// Thông tin tóm tắt cơ bản của học sinh.
  final StudentSummary summary;

  /// Năm học hiện tại (ví dụ: `2025-2026`).
  final String schoolYear;

  /// Địa chỉ cư trú (trả về cho `parent` và `admin`).
  final String address;

  /// Quốc tịch.
  final String nationality;

  /// Dân tộc.
  final String ethnicity;

  /// Nơi sinh.
  final String birthPlace;

  /// Ghi chú chăm sóc/theo dõi của giáo viên.
  final String notes;

  /// Thông tin dị ứng, bệnh lý và liên hệ khẩn cấp.
  final StudentHealthInfo healthInfo;

  /// Danh sách người được phép đón trẻ.
  final List<AuthorizedPicker> authorizedPickers;

  @override
  List<Object?> get props => [
    summary,
    schoolYear,
    address,
    nationality,
    ethnicity,
    birthPlace,
    notes,
    healthInfo,
    authorizedPickers,
  ];
}
