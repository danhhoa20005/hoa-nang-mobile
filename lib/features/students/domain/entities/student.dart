import 'package:equatable/equatable.dart';

/// Thông tin tóm tắt học sinh (danh sách con / danh sách lớp).
class StudentSummary extends Equatable {
  const StudentSummary({
    required this.id,
    required this.fullName,
    this.studentCode = '',
    this.classroomId,
    this.className = '',
    this.birthDate,
    this.gender = '',
    this.status = '',
  });

  final String id;
  final String fullName;
  final String studentCode;
  final String? classroomId;
  final String className;
  final DateTime? birthDate;
  final String gender;

  /// enrolled | temporarily_absent | ... (giá trị từ backend).
  final String status;

  @override
  List<Object?> get props => [id, fullName, studentCode, classroomId, className, birthDate, gender, status];
}

/// Người được ủy quyền đón trẻ.
class AuthorizedPicker extends Equatable {
  const AuthorizedPicker({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final bool isActive;

  @override
  List<Object?> get props => [id, fullName, phone, relationship, isActive];
}

/// Bản ghi tăng trưởng (chiều cao/cân nặng).
class GrowthRecord extends Equatable {
  const GrowthRecord({required this.date, this.heightCm, this.weightKg, this.note = '', this.id});

  final String? id;
  final DateTime? date;
  final double? heightCm;
  final double? weightKg;
  final String note;

  @override
  List<Object?> get props => [id, date, heightCm, weightKg, note];
}

/// Bản ghi tiêm chủng.
class VaccinationRecord extends Equatable {
  const VaccinationRecord({required this.name, this.date, this.note = '', this.id});

  final String? id;
  final String name;
  final DateTime? date;
  final String note;

  @override
  List<Object?> get props => [id, name, date, note];
}

/// Hồ sơ chi tiết học sinh trong phạm vi được backend cho phép trả về.
///
/// SECURITY: Dữ liệu sức khỏe chỉ giữ trong bộ nhớ, không cache xuống đĩa.
class StudentDetail extends Equatable {
  const StudentDetail({
    required this.summary,
    this.address = '',
    this.bloodType = '',
    this.allergies = const [],
    this.diseaseNote = '',
    this.notes = '',
    this.growthRecords = const [],
    this.vaccinations = const [],
    this.authorizedPickers = const [],
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
  });

  final StudentSummary summary;
  final String address;
  final String bloodType;
  final List<String> allergies;
  final String diseaseNote;
  final String notes;
  final List<GrowthRecord> growthRecords;
  final List<VaccinationRecord> vaccinations;
  final List<AuthorizedPicker> authorizedPickers;
  final String emergencyContactName;
  final String emergencyContactPhone;

  bool get hasHealthAlert => allergies.isNotEmpty || diseaseNote.isNotEmpty;

  @override
  List<Object?> get props => [
    summary,
    address,
    bloodType,
    allergies,
    diseaseNote,
    notes,
    growthRecords,
    vaccinations,
    authorizedPickers,
    emergencyContactName,
    emergencyContactPhone,
  ];
}

/// Trang danh sách học sinh có phân trang.
class StudentPage extends Equatable {
  const StudentPage({required this.items, required this.page, required this.hasMore, required this.total});

  final List<StudentSummary> items;
  final int page;
  final bool hasMore;
  final int total;

  @override
  List<Object?> get props => [items, page, hasMore, total];
}
