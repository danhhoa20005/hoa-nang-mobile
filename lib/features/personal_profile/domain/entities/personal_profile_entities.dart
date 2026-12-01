import 'package:equatable/equatable.dart';

/// Thông tin gia đình & liên hệ khẩn cấp cá nhân (`User.profile.familyInfo`).
class PersonalFamilyInfo extends Equatable {
  const PersonalFamilyInfo({
    this.maritalStatus = '',
    this.spouseName = '',
    this.spousePhone = '',
    this.childrenCount = 0,
    this.emergencyContactName = '',
    this.emergencyContactRelation = '',
    this.emergencyContactPhone = '',
    this.familyNote = '',
  });

  final String maritalStatus;
  final String spouseName;
  final String spousePhone;
  final int childrenCount;
  final String emergencyContactName;
  final String emergencyContactRelation;
  final String emergencyContactPhone;
  final String familyNote;

  bool get hasAny =>
      maritalStatus.isNotEmpty ||
      spouseName.isNotEmpty ||
      spousePhone.isNotEmpty ||
      childrenCount > 0 ||
      emergencyContactName.isNotEmpty ||
      emergencyContactPhone.isNotEmpty ||
      familyNote.isNotEmpty;

  @override
  List<Object?> get props => [
    maritalStatus,
    spouseName,
    spousePhone,
    childrenCount,
    emergencyContactName,
    emergencyContactRelation,
    emergencyContactPhone,
    familyNote,
  ];
}

/// Tài khoản ngân hàng nhận lương của giáo viên/nhân sự.
class PersonalBankAccount extends Equatable {
  const PersonalBankAccount({this.bankName = '', this.accountNumber = '', this.accountHolder = ''});

  final String bankName;
  final String accountNumber;
  final String accountHolder;

  bool get hasAny => bankName.isNotEmpty || accountNumber.isNotEmpty || accountHolder.isNotEmpty;

  @override
  List<Object?> get props => [bankName, accountNumber, accountHolder];
}

/// Thông tin hồ sơ nhân sự gắn với giáo viên (`data.employee` từ `GET /auth/me/profile`).
class PersonalEmployeeInfo extends Equatable {
  const PersonalEmployeeInfo({
    required this.id,
    this.employeeCode = '',
    this.campus = '',
    this.departmentName = '',
    this.position = '',
    this.status = '',
    this.startDate,
    this.contractType = '',
    this.contractNumber = '',
    this.degree = '',
    this.major = '',
    this.institution = '',
    this.graduationYear,
    this.baseSalary = 0,
    this.standardWorkDays = 26,
    this.positionAllowance = 0,
    this.lunchAllowance = 0,
    this.bankAccount = const PersonalBankAccount(),
  });

  final String id;
  final String employeeCode;
  final String campus;
  final String departmentName;
  final String position;
  final String status;
  final DateTime? startDate;
  final String contractType;
  final String contractNumber;
  final String degree;
  final String major;
  final String institution;
  final int? graduationYear;
  final int baseSalary;
  final int standardWorkDays;
  final int positionAllowance;
  final int lunchAllowance;
  final PersonalBankAccount bankAccount;

  @override
  List<Object?> get props => [
    id,
    employeeCode,
    campus,
    departmentName,
    position,
    status,
    startDate,
    contractType,
    contractNumber,
    degree,
    major,
    institution,
    graduationYear,
    baseSalary,
    standardWorkDays,
    positionAllowance,
    lunchAllowance,
    bankAccount,
  ];
}

/// Tóm tắt lớp được phân công (giáo viên) hoặc con liên kết (phụ huynh) trên hồ sơ cá nhân.
class ProfileLinkItem extends Equatable {
  const ProfileLinkItem({required this.id, required this.title, this.subtitle = ''});

  final String id;
  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [id, title, subtitle];
}

/// Hồ sơ cá nhân đầy đủ trả về từ `GET /auth/me/profile` (nhánh Khoa `011f72c`).
///
/// SECURITY: Chỉ giữ trong bộ nhớ của BLoC, tuyệt đối không lưu xuống đĩa.
class PersonalProfile extends Equatable {
  const PersonalProfile({
    required this.userId,
    required this.username,
    required this.role,
    required this.fullName,
    this.gender = '',
    this.birthDate,
    this.phone = '',
    this.email = '',
    this.address = '',
    this.hometown = '',
    this.ethnicity = 'Kinh',
    this.idCard = '',
    this.idCardIssueDate,
    this.idCardIssuePlace = '',
    this.taxCode = '',
    this.socialInsuranceNumber = '',
    this.familyInfo = const PersonalFamilyInfo(),
    this.employee,
    this.assignedClassrooms = const [],
    this.linkedChildren = const [],
    this.canSelfEditLegalHrFields = false,
  });

  final String userId;
  final String username;
  final String role;
  final String fullName;
  final String gender;
  final DateTime? birthDate;
  final String phone;
  final String email;
  final String address;
  final String hometown;
  final String ethnicity;
  final String idCard;
  final DateTime? idCardIssueDate;
  final String idCardIssuePlace;
  final String taxCode;
  final String socialInsuranceNumber;
  final PersonalFamilyInfo familyInfo;
  final PersonalEmployeeInfo? employee;
  final List<ProfileLinkItem> assignedClassrooms;
  final List<ProfileLinkItem> linkedChildren;

  /// Backend chỉ bật cờ này cho `admin`/`hr`; phụ huynh và giáo viên luôn chỉ đọc trường pháp lý HR.
  final bool canSelfEditLegalHrFields;

  @override
  List<Object?> get props => [
    userId,
    username,
    role,
    fullName,
    gender,
    birthDate,
    phone,
    email,
    address,
    hometown,
    ethnicity,
    idCard,
    idCardIssueDate,
    idCardIssuePlace,
    taxCode,
    socialInsuranceNumber,
    familyInfo,
    employee,
    assignedClassrooms,
    linkedChildren,
    canSelfEditLegalHrFields,
  ];
}

/// Đầu vào tự cập nhật hồ sơ cá nhân gửi lên `PUT /auth/me/profile`.
class UpdatePersonalProfileInput extends Equatable {
  const UpdatePersonalProfileInput({
    required this.fullName,
    this.phone = '',
    this.email = '',
    this.gender = '',
    this.birthDateKey = '',
    this.address = '',
    this.hometown = '',
    this.ethnicity = 'Kinh',
    this.familyInfo = const PersonalFamilyInfo(),
    this.bankAccount,
  });

  final String fullName;
  final String phone;
  final String email;
  final String gender;

  /// Định dạng `YYYY-MM-DD` hoặc rỗng.
  final String birthDateKey;
  final String address;
  final String hometown;
  final String ethnicity;
  final PersonalFamilyInfo familyInfo;
  final PersonalBankAccount? bankAccount;

  @override
  List<Object?> get props => [
    fullName,
    phone,
    email,
    gender,
    birthDateKey,
    address,
    hometown,
    ethnicity,
    familyInfo,
    bankAccount,
  ];
}
