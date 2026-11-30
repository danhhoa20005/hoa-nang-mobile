import 'package:equatable/equatable.dart';

import '../../../students/domain/entities/student.dart';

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

  static const maxPickers = 10;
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
class EditablePickerInput extends Equatable {
  const EditablePickerInput({required this.fullName, this.phone = '', this.relationship = ''});

  final String fullName;
  final String phone;
  final String relationship;

  EditablePickerInput normalized() =>
      EditablePickerInput(fullName: fullName.trim(), phone: phone.trim(), relationship: relationship.trim());

  Map<String, Object?> toJson() => {
    'fullName': fullName.trim(),
    'phone': phone.trim(),
    'relationship': relationship.trim(),
    'isActive': true,
  };

  @override
  List<Object?> get props => [fullName, phone, relationship];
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
  });

  final String address;
  final String bloodType;
  final String allergiesRaw;
  final String diseaseNote;
  final String emergencyName;
  final String emergencyPhone;
  final List<EditablePickerInput> authorizedPickers;

  @override
  List<Object?> get props => [
    address,
    bloodType,
    allergiesRaw,
    diseaseNote,
    emergencyName,
    emergencyPhone,
    authorizedPickers,
  ];
}

/// Tính map `changes` chỉ chứa đúng những trường người dùng thực sự thay đổi so với [baseline].
///
/// NOTE: Backend áp dụng `student.set(changes)` khi duyệt, nên gửi thừa trường
/// chưa đổi có thể ghi đè không cần thiết hoặc gây xung đột duyệt.
Map<String, Object?> buildProfileChangesDiff({required ProfileChangeFormInput input, StudentDetail? baseline}) {
  final changes = <String, Object?>{};

  final address = input.address.trim();
  final baseAddress = baseline?.address.trim() ?? '';
  if (baseline != null ? address != baseAddress : address.isNotEmpty) {
    changes['address'] = address;
  }

  final bloodType = input.bloodType.trim().toUpperCase();
  final baseBloodType = baseline?.bloodType.trim().toUpperCase() ?? '';
  if (baseline != null ? bloodType != baseBloodType : bloodType.isNotEmpty) {
    changes['bloodType'] = bloodType;
  }

  final allergies = _parseAllergies(input.allergiesRaw);
  final baseAllergies = baseline?.allergies.map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? const [];
  if (baseline != null ? !_listEquals(allergies, baseAllergies) : allergies.isNotEmpty) {
    changes['allergies'] = allergies
        .map((a) => <String, Object?>{'allergen': a, 'severity': 'moderate', 'note': ''})
        .toList(growable: false);
  }

  final disease = input.diseaseNote.trim();
  final baseDisease = baseline?.diseaseNote.trim() ?? '';
  if (baseline != null ? disease != baseDisease : disease.isNotEmpty) {
    changes['disease'] = disease.isEmpty
        ? const <String, Object?>{'name': '', 'note': ''}
        : <String, Object?>{'name': disease, 'note': ''};
  }

  final emergencyName = input.emergencyName.trim();
  final emergencyPhone = input.emergencyPhone.trim();
  final baseEmergencyName = baseline?.emergencyContactName.trim() ?? '';
  final baseEmergencyPhone = baseline?.emergencyContactPhone.trim() ?? '';
  final emergencyChanged = baseline != null
      ? (emergencyName != baseEmergencyName || emergencyPhone != baseEmergencyPhone)
      : (emergencyName.isNotEmpty || emergencyPhone.isNotEmpty);
  if (emergencyChanged) {
    changes['emergencyContact'] = <String, Object?>{'name': emergencyName, 'phone': emergencyPhone};
  }

  final pickers = input.authorizedPickers.map((p) => p.normalized()).toList(growable: false);
  final basePickers =
      baseline?.authorizedPickers
          .map(
            (p) => EditablePickerInput(
              fullName: p.fullName.trim(),
              phone: p.phone.trim(),
              relationship: p.relationship.trim(),
            ),
          )
          .toList(growable: false) ??
      const <EditablePickerInput>[];
  if (baseline != null ? !_listEquals(pickers, basePickers) : pickers.isNotEmpty) {
    changes['authorizedPickers'] = pickers.map((p) => p.toJson()).toList(growable: false);
  }

  return Map<String, Object?>.unmodifiable(
    Map.fromEntries(changes.entries.where((e) => ProfileChangeWhitelist.allowedFields.contains(e.key))),
  );
}

List<String> _parseAllergies(String raw) {
  return raw.split(RegExp(r'[,\n;]+')).map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList(growable: false);
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
