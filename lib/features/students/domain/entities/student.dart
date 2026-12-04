import 'package:equatable/equatable.dart';

/// Một dị ứng cụ thể của học sinh (dùng chung cho hồ sơ học sinh, sức khỏe,
/// yêu cầu cập nhật hồ sơ và cảnh báo dinh dưỡng lớp).
class StudentAllergyItem extends Equatable {
  const StudentAllergyItem({required this.allergen, this.severity = 'moderate', this.note = ''});

  /// Chuẩn hóa mã mức độ dị ứng hợp lệ theo enum backend (`mild` | `moderate` | `severe`).
  static String normalizeSeverity(String? raw) => switch (raw?.trim().toLowerCase()) {
    'mild' => 'mild',
    'severe' => 'severe',
    _ => 'moderate',
  };

  final String allergen;
  final String severity;
  final String note;

  @override
  List<Object?> get props => [allergen, severity, note];
}

/// Thông tin tóm tắt học sinh (danh sách con / danh sách lớp / điểm danh).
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
    this.avatarUrl = '',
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

  /// URL hoặc data-URI ảnh chân dung khuôn mặt của bé (rỗng nếu chưa cập nhật).
  final String avatarUrl;

  @override
  List<Object?> get props => [id, fullName, studentCode, classroomId, className, birthDate, gender, status, avatarUrl];
}

/// Chuẩn hóa mã mức độ dị ứng hợp lệ theo enum backend (`mild` | `moderate` | `severe`).
String normalizeAllergySeverity(String? raw) => StudentAllergyItem.normalizeSeverity(raw);

/// Tiện ích chuyển đổi & chuẩn hóa cho [StudentAllergyItem].
///
/// SAFETY: Luôn giữ nguyên `severity` và `note` khi hiển thị và khi gửi yêu cầu
/// cập nhật hồ sơ để không hạ mức cảnh báo dị ứng nặng của trẻ.
extension StudentAllergyItemX on StudentAllergyItem {
  /// Chuỗi hiển thị ngắn tương thích ngược với [StudentDetail.allergies].
  String get displayLabel {
    final trimmedAllergen = allergen.trim();
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) return trimmedAllergen;
    if (trimmedAllergen.isEmpty) return trimmedNote;
    return '$trimmedAllergen — $trimmedNote';
  }

  StudentAllergyItem normalized() =>
      StudentAllergyItem(allergen: allergen.trim(), severity: normalizeAllergySeverity(severity), note: note.trim());

  Map<String, Object?> toJson() => {
    'allergen': allergen.trim(),
    'severity': normalizeAllergySeverity(severity),
    'note': note.trim(),
  };
}

/// Thông tin bệnh nền có cấu trúc `{name, description, medication, note}`.
///
/// SAFETY: Lưu tách từng trường để khi phụ huynh chỉnh sửa tên/ghi chú bệnh nền,
/// mô tả chi tiết và thuốc đặc trị không bị ghi đè mất.
class StudentDiseaseInfo extends Equatable {
  const StudentDiseaseInfo({this.name = '', this.description = '', this.medication = '', this.note = ''});

  final String name;
  final String description;
  final String medication;
  final String note;

  bool get isEmpty =>
      name.trim().isEmpty && description.trim().isEmpty && medication.trim().isEmpty && note.trim().isEmpty;

  bool get isNotEmpty => !isEmpty;

  List<String> get parts => [
    name.trim(),
    description.trim(),
    medication.trim(),
    note.trim(),
  ].where((s) => s.isNotEmpty).toList(growable: false);

  String get summaryText => parts.join(' · ');

  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'description': description.trim(),
    'medication': medication.trim(),
    'note': note.trim(),
  };

  @override
  List<Object?> get props => [name, description, medication, note];
}

/// Người được ủy quyền đón trẻ.
///
/// SECURITY: Không lưu số CCCD thô trong entity client; chỉ giữ cờ [hasIdentityCard]
/// và [id] (`_id`) để backend đối chiếu bảo toàn CCCD/ảnh khi duyệt cập nhật.
class AuthorizedPicker extends Equatable {
  const AuthorizedPicker({
    required this.id,
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.hasIdentityCard = false,
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
    this.isActive = true,
  });

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final bool hasIdentityCard;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;
  final bool isActive;

  @override
  List<Object?> get props => [
    id,
    fullName,
    phone,
    relationship,
    hasIdentityCard,
    photoUrl,
    vehicleType,
    vehiclePlate,
    isActive,
  ];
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
///
/// NOTE: [doseNumber] lưu riêng dạng số để tầng UI định dạng theo locale hiện tại
/// thay vì ghép chuỗi tiếng Việt cứng trong mapper.
class VaccinationRecord extends Equatable {
  const VaccinationRecord({required this.name, this.doseNumber, this.date, this.note = '', this.id});

  final String? id;
  final String name;
  final int? doseNumber;
  final DateTime? date;
  final String note;

  @override
  List<Object?> get props => [id, name, doseNumber, date, note];
}

/// Hồ sơ chi tiết học sinh trong phạm vi được backend cho phép trả về.
///
/// SECURITY: Dữ liệu sức khỏe chỉ giữ trong bộ nhớ, không cache xuống đĩa.
class StudentDetail extends Equatable {
  const StudentDetail({
    required this.summary,
    this.address = '',
    this.nationality = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.healthInsuranceCode = '',
    this.bloodType = '',
    this.allergies = const [],
    this.allergyItems = const [],
    this.diseaseNote = '',
    this.diseaseInfo,
    this.conditions = const [],
    this.notes = '',
    this.growthRecords = const [],
    this.vaccinations = const [],
    this.authorizedPickers = const [],
    this.emergencyContactName = '',
    this.emergencyContactPhone = '',
    this.emergencyContactRelationship = '',
  });

  final StudentSummary summary;
  final String address;
  final String nationality;
  final String ethnicity;
  final String birthPlace;
  final String healthInsuranceCode;
  final String bloodType;
  final List<String> allergies;
  final List<StudentAllergyItem> allergyItems;
  final String diseaseNote;
  final StudentDiseaseInfo? diseaseInfo;
  final List<String> conditions;
  final String notes;
  final List<GrowthRecord> growthRecords;
  final List<VaccinationRecord> vaccinations;
  final List<AuthorizedPicker> authorizedPickers;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactRelationship;

  /// Danh sách dị ứng có cấu trúc; tự suy diễn từ [allergies] cũ nếu caller chỉ truyền mảng chuỗi.
  List<StudentAllergyItem> get resolvedAllergyItems => allergyItems.isNotEmpty
      ? allergyItems
      : allergies
            .map((a) => a.trim())
            .where((a) => a.isNotEmpty)
            .map((a) => StudentAllergyItem(allergen: a))
            .toList(growable: false);

  /// Thông tin bệnh nền có cấu trúc; tự suy diễn từ [diseaseNote]/[conditions] cũ nếu cần.
  StudentDiseaseInfo? get resolvedDiseaseInfo {
    if (diseaseInfo != null && diseaseInfo!.isNotEmpty) return diseaseInfo;
    final trimmed = diseaseNote.trim();
    if (trimmed.isNotEmpty) return StudentDiseaseInfo(name: trimmed);
    if (conditions.isNotEmpty) {
      final joined = conditions.map((c) => c.trim()).where((c) => c.isNotEmpty).join(' · ');
      if (joined.isNotEmpty) return StudentDiseaseInfo(name: joined);
    }
    return null;
  }

  bool get hasHealthAlert =>
      allergies.isNotEmpty ||
      allergyItems.isNotEmpty ||
      diseaseNote.isNotEmpty ||
      (diseaseInfo?.isNotEmpty ?? false) ||
      conditions.isNotEmpty;

  @override
  List<Object?> get props => [
    summary,
    address,
    nationality,
    ethnicity,
    birthPlace,
    healthInsuranceCode,
    bloodType,
    allergies,
    allergyItems,
    diseaseNote,
    diseaseInfo,
    conditions,
    notes,
    growthRecords,
    vaccinations,
    authorizedPickers,
    emergencyContactName,
    emergencyContactPhone,
    emergencyContactRelationship,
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
