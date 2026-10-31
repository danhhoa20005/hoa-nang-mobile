import 'package:equatable/equatable.dart';

/// Thực thể tóm tắt Học sinh trả về từ `GET /api/students` (`mode = 'list'`).
///
/// Tuân thủ đúng hàm `serializeStudent(student, role, 'list')` ở máy chủ:
/// chỉ chứa các trường định danh, lớp học và trạng thái theo học cơ bản.
class StudentSummary extends Equatable {
  const StudentSummary({
    required this.id,
    required this.studentCode,
    required this.fullName,
    required this.birthDate,
    required this.gender,
    required this.classroomId,
    required this.className,
    required this.status,
    this.admissionDate,
    this.exitDate,
    this.avatar = '',
  });

  /// Mã `_id` của học sinh trên MongoDB.
  final String id;

  /// Mã học sinh chuẩn `HS-YYYY-XXXXXX`.
  final String studentCode;

  /// Họ và tên đầy đủ của trẻ.
  final String fullName;

  /// Ngày sinh (chuỗi ISO từ máy chủ).
  final String birthDate;

  /// Giới tính (`male` hoặc `female`).
  final String gender;

  /// Mã `_id` của lớp học hiện tại.
  final String classroomId;

  /// Tên lớp học hiện tại.
  final String className;

  /// Trạng thái học tập (`enrolled`, `temporarily_absent`, `withdrawn`...).
  final String status;

  /// Ngày nhập học.
  final String? admissionDate;

  /// Ngày thôi học/ra trường (nếu có).
  final String? exitDate;

  /// Đường dẫn ảnh đại diện (nếu có).
  final String avatar;

  /// Kiểm tra học sinh đang ở trạng thái theo học (`enrolled`).
  bool get isEnrolled => status == 'enrolled';

  /// Nhãn giới tính tiếng Việt hiển thị trên giao diện.
  String get genderLabel => gender == 'female' ? 'Bé gái' : 'Bé trai';

  /// Nhãn trạng thái học tập tiếng Việt.
  String get statusLabel => switch (status) {
    'enrolled' => 'Đang theo học',
    'temporarily_absent' => 'Tạm nghỉ',
    'pending_admission' => 'Chờ nhập học',
    'withdrawn' => 'Đã thôi học',
    'transferred' => 'Đã chuyển trường',
    'graduated' => 'Đã ra trường',
    _ => status,
  };

  @override
  List<Object?> get props => [
    id,
    studentCode,
    fullName,
    birthDate,
    gender,
    classroomId,
    className,
    status,
    admissionDate,
    exitDate,
    avatar,
  ];
}
