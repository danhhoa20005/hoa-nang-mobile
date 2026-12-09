import '../../../../core/network/api_response.dart';
import '../../domain/entities/personal_profile_entities.dart';

/// Mapper DTO cho `GET/PUT /auth/me/profile` khớp `backend/src/services/personalProfileService.js`.
abstract final class PersonalProfileMapper {
  static PersonalProfile fromData(JsonMap data) {
    final user = data.obj('user') ?? const <String, Object?>{};
    final personal = data.obj('personal') ?? const <String, Object?>{};
    final family = personal.obj('familyInfo') ?? const <String, Object?>{};
    final employeeJson = data.obj('employee');
    final permissions = data.obj('permissions') ?? const <String, Object?>{};

    final classrooms = data
        .objList('assignedClassrooms')
        .map(
          (c) => ProfileLinkItem(
            id: c.id('_id') ?? c.strOr('id'),
            title: c.str('fullName') ?? c.strOr('name'),
            subtitle: [c.strOr('campus'), c.strOr('ageGroup')].where((s) => s.isNotEmpty).join(' · '),
          ),
        )
        .where((e) => e.title.isNotEmpty)
        .toList(growable: false);

    final children = data
        .objList('linkedChildren')
        .map((s) {
          final cls = s.obj('classroomId');
          final className = _firstNonEmpty([
            s.str('currentClassName'),
            s.str('className'),
            cls?.str('fullName'),
            cls?.str('name'),
          ]);
          return ProfileLinkItem(
            id: s.id('_id') ?? s.strOr('id'),
            title: s.strOr('fullName'),
            subtitle: [className, s.strOr('studentCode')].where((v) => v.isNotEmpty).join(' · '),
          );
        })
        .where((e) => e.title.isNotEmpty)
        .toList(growable: false);

    return PersonalProfile(
      userId: user.id('_id') ?? user.strOr('id'),
      username: user.strOr('username'),
      role: user.strOr('role'),
      fullName: personal.strOr('fullName', user.obj('profile')?.strOr('fullName') ?? ''),
      gender: personal.strOr('gender'),
      birthDate: personal.dateTime('birthDate'),
      phone: personal.strOr('phone'),
      email: personal.strOr('email'),
      address: personal.strOr('address'),
      hometown: personal.strOr('hometown'),
      ethnicity: personal.strOr('ethnicity', 'Kinh'),
      idCard: personal.strOr('idCard'),
      idCardIssueDate: personal.dateTime('idCardIssueDate'),
      idCardIssuePlace: personal.strOr('idCardIssuePlace'),
      taxCode: personal.strOr('taxCode'),
      socialInsuranceNumber: personal.strOr('socialInsuranceNumber'),
      familyInfo: PersonalFamilyInfo(
        maritalStatus: family.strOr('maritalStatus'),
        spouseName: family.strOr('spouseName'),
        spousePhone: family.strOr('spousePhone'),
        childrenCount: family.intOr('childrenCount'),
        emergencyContactName: family.strOr('emergencyContactName'),
        emergencyContactRelation: family.strOr('emergencyContactRelation'),
        emergencyContactPhone: family.strOr('emergencyContactPhone'),
        familyNote: family.strOr('familyNote'),
      ),
      employee: employeeJson == null ? null : _employee(employeeJson),
      assignedClassrooms: classrooms,
      linkedChildren: children,
      canSelfEditLegalHrFields: permissions.boolOr('canSelfEditLegalHrFields'),
    );
  }

  static String _firstNonEmpty(List<String?> candidates) {
    for (final value in candidates) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }

  static PersonalEmployeeInfo _employee(JsonMap json) {
    final qual = json.obj('qualification') ?? const <String, Object?>{};
    final salary = json.obj('salarySummary') ?? const <String, Object?>{};
    final bank = salary.obj('bankAccount') ?? const <String, Object?>{};
    return PersonalEmployeeInfo(
      id: json.id('_id') ?? json.strOr('id'),
      employeeCode: json.strOr('employeeCode'),
      campus: json.strOr('campus'),
      departmentName: json.strOr('departmentName'),
      position: json.strOr('position'),
      status: json.strOr('status'),
      startDate: json.dateTime('startDate'),
      contractType: json.strOr('contractType'),
      contractNumber: json.strOr('contractNumber'),
      degree: qual.strOr('degree'),
      major: qual.strOr('major'),
      institution: qual.strOr('institution'),
      graduationYear: qual.integer('graduationYear'),
      baseSalary: salary.optionalNonNegativeMoney('baseSalary'),
      standardWorkDays: salary.intOr('standardWorkDays', 26),
      positionAllowance: salary.optionalNonNegativeMoney('positionAllowance'),
      lunchAllowance: salary.optionalNonNegativeMoney('lunchAllowance'),
      bankAccount: PersonalBankAccount(
        bankName: bank.strOr('bankName'),
        accountNumber: bank.strOr('accountNumber'),
        accountHolder: bank.strOr('accountHolder'),
      ),
    );
  }

  /// Tạo payload gửi `PUT /auth/me/profile` — KHÔNG gửi trường pháp lý HR đối với phụ huynh/giáo viên.
  static JsonMap toUpdateBody(UpdatePersonalProfileInput input) => {
    'fullName': input.fullName,
    'phone': input.phone,
    'email': input.email,
    'gender': input.gender,
    'birthDate': input.birthDateKey.isEmpty ? null : input.birthDateKey,
    'address': input.address,
    'hometown': input.hometown,
    'ethnicity': input.ethnicity,
    'familyInfo': {
      'maritalStatus': input.familyInfo.maritalStatus,
      'spouseName': input.familyInfo.spouseName,
      'spousePhone': input.familyInfo.spousePhone,
      'childrenCount': input.familyInfo.childrenCount,
      'emergencyContactName': input.familyInfo.emergencyContactName,
      'emergencyContactRelation': input.familyInfo.emergencyContactRelation,
      'emergencyContactPhone': input.familyInfo.emergencyContactPhone,
      'familyNote': input.familyInfo.familyNote,
    },
    if (input.bankAccount != null)
      'bankAccount': {
        'bankName': input.bankAccount!.bankName,
        'accountNumber': input.bankAccount!.accountNumber,
        'accountHolder': input.bankAccount!.accountHolder,
      },
  };
}
