import 'package:equatable/equatable.dart';

import '../../../students/domain/entities/student.dart';

part 'profile_change_diff.dart';

/// Danh sách whitelist trường phụ huynh được phép đề nghị thay đổi, đối chiếu
/// trực tiếp với `studentProfileChangeRequestController.js`.
abstract final class ProfileChangeWhitelist {
  static const allowedFields = <String>{
    'fullName',
    'birthDate',
    'gender',
    'address',
    'nationality',
    'ethnicity',
    'birthPlace',
    'healthInsuranceCode',
    'bloodType',
    'allergies',
    'disease',
    'emergencyContact',
    'authorizedPickers',
  };

  static const validBloodTypes = <String>['', 'A', 'B', 'AB', 'O', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const validGenders = <String>['', 'male', 'female'];

  static const maxFullNameLength = 120;
  static const maxPickers = 10;
  static const maxVehicleTypeLength = 80;
  static const maxVehiclePlateLength = 20;
}

/// Một trường thay đổi đã được định dạng để hiển thị trong lịch sử yêu cầu.
class ProfileChangeEntry extends Equatable {
  const ProfileChangeEntry({required this.field, required this.displayValue});

  final String field;
  final String displayValue;

  @override
  List<Object?> get props => [field, displayValue];
}

/// Một yêu cầu cập nhật hồ sơ học sinh đã gửi lên nhà trường.
class ProfileChangeRequest extends Equatable {
  const ProfileChangeRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    this.className = '',
    this.changes = const [],
    this.status = 'pending',
    this.reviewNote = '',
    this.reviewerName = '',
    this.createdAt,
    this.reviewedAt,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final List<ProfileChangeEntry> changes;
  final String status;
  final String reviewNote;
  final String reviewerName;
  final DateTime? createdAt;
  final DateTime? reviewedAt;

  @override
  List<Object?> get props => [
    id,
    studentId,
    studentName,
    className,
    changes,
    status,
    reviewNote,
    reviewerName,
    createdAt,
    reviewedAt,
  ];
}

/// Dữ liệu một người được phép đón trong form chỉnh sửa.
///
/// SECURITY/SAFETY: Giữ nguyên [id] (`_id`) và [photoUrl] từ hồ sơ gốc để khi
/// duyệt yêu cầu, backend đối chiếu lại người đón cũ và bảo toàn CCCD/ảnh gốc.
class EditablePickerInput extends Equatable {
  const EditablePickerInput({
    this.id = '',
    required this.fullName,
    this.phone = '',
    this.relationship = '',
    this.photoUrl = '',
    this.vehicleType = '',
    this.vehiclePlate = '',
  });

  factory EditablePickerInput.fromEntity(AuthorizedPicker picker) => EditablePickerInput(
    id: picker.id.trim(),
    fullName: picker.fullName.trim(),
    phone: picker.phone.trim(),
    relationship: picker.relationship.trim(),
    photoUrl: picker.photoUrl.trim(),
    vehicleType: picker.vehicleType.trim(),
    vehiclePlate: picker.vehiclePlate.trim().toUpperCase(),
  );

  final String id;
  final String fullName;
  final String phone;
  final String relationship;
  final String photoUrl;
  final String vehicleType;
  final String vehiclePlate;

  EditablePickerInput normalized() => EditablePickerInput(
    id: id.trim(),
    fullName: fullName.trim(),
    phone: phone.trim(),
    relationship: relationship.trim(),
    photoUrl: photoUrl.trim(),
    vehicleType: vehicleType.trim(),
    vehiclePlate: vehiclePlate.trim().toUpperCase(),
  );

  Map<String, Object?> toJson() => {
    if (id.trim().isNotEmpty) '_id': id.trim(),
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'relationship': relationship.trim(),
    if (photoUrl.trim().isNotEmpty) 'photoURL': photoUrl.trim(),
    'vehicleType': vehicleType.trim(),
    'vehiclePlate': vehiclePlate.trim().toUpperCase(),
    'isActive': true,
  };

  @override
  List<Object?> get props => [id, fullName, phone, relationship, photoUrl, vehicleType, vehiclePlate];
}

/// Bản nháp thông tin người dùng chỉnh sửa trên form cập nhật hồ sơ.
class ProfileChangeFormInput extends Equatable {
  const ProfileChangeFormInput({
    required this.address,
    required this.bloodType,
    required this.allergiesRaw,
    required this.diseaseNote,
    required this.emergencyName,
    required this.emergencyPhone,
    required this.authorizedPickers,
    this.fullName = '',
    this.birthDate = '',
    this.gender = '',
    this.nationality = '',
    this.emergencyRelationship = '',
    this.healthInsuranceCode = '',
    this.ethnicity = '',
    this.birthPlace = '',
    this.allergyItems,
    this.diseaseInfo,
  });

  final String fullName;
  final String birthDate;
  final String gender;
  final String address;
  final String nationality;
  final String bloodType;
  final String allergiesRaw;
  final String diseaseNote;
  final String emergencyName;
  final String emergencyPhone;
  final String emergencyRelationship;
  final String healthInsuranceCode;
  final String ethnicity;
  final String birthPlace;
  final List<EditablePickerInput> authorizedPickers;

  /// Danh sách dị ứng có cấu trúc từ trình sửa dị ứng (giữ nguyên `severity` và `note`).
  final List<StudentAllergyItem>? allergyItems;

  /// Thông tin bệnh nền có cấu trúc nếu caller truyền đầy đủ cả 4 trường.
  final StudentDiseaseInfo? diseaseInfo;

  @override
  List<Object?> get props => [
    fullName,
    birthDate,
    gender,
    address,
    nationality,
    bloodType,
    allergiesRaw,
    diseaseNote,
    emergencyName,
    emergencyPhone,
    emergencyRelationship,
    healthInsuranceCode,
    ethnicity,
    birthPlace,
    authorizedPickers,
    allergyItems,
    diseaseInfo,
  ];
}
