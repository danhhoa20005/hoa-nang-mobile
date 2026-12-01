/// Danh mục chuẩn hóa đồng bộ `backend/src/constants/preschoolEnums.js` (nhánh Khoa).
///
/// NOTE: Thuần Dart (không import Flutter) để tầng domain & presentation dùng chung.
abstract final class PreschoolEnums {
  static const Map<String, String> staffPositionLabels = {
    'principal': 'Hiệu trưởng',
    'vice_principal': 'Phó hiệu trưởng',
    'youth_leader': 'Tổng phụ trách',
    'head_teacher': 'Tổ trưởng chuyên môn',
    'teacher': 'Giáo viên mầm non',
    'assistant_teacher': 'Giáo viên hỗ trợ / Bảo mẫu',
    'chief_accountant': 'Kế toán trưởng',
    'accountant': 'Kế toán',
    'hr': 'Nhân sự',
    'office_admin': 'Hành chính văn phòng',
    'head_chef': 'Bếp trưởng',
    'chef': 'Nhân viên cấp dưỡng',
    'kitchen_helper': 'Phụ bếp',
    'nurse': 'Y tế học đường',
    'security': 'Bảo vệ',
    'guard': 'Bảo vệ',
    'cleaner': 'Tạp vụ',
    'maintenance': 'Kỹ thuật / Bảo trì',
    'driver': 'Tài xế',
    'admin': 'Quản trị hệ thống',
  };

  static const List<String> ethnicities = [
    'Kinh',
    'Tày',
    'Thái',
    'Mường',
    'Khmer',
    'Hoa',
    'Nùng',
    'H\'Mông',
    'Dao',
    'Gia Rai',
    'Ê Đê',
    'Ba Na',
    'Xơ Đăng',
    'Sán Chay',
    'Cơ Ho',
    'Chăm',
    'Sán Dìu',
    'Hrê',
    'Khác',
  ];

  static const List<String> bloodTypes = ['A', 'B', 'AB', 'O', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  static const List<String> pickerRelations = [
    'Bố',
    'Mẹ',
    'Ông nội',
    'Bà nội',
    'Ông ngoại',
    'Bà ngoại',
    'Ông',
    'Bà',
    'Anh/Chị ruột',
    'Cô/Dì/Chú/Bác',
    'Người giám hộ',
    'Người thân',
    'Phụ huynh',
    'Khác',
  ];

  static const List<String> vehicleTypes = ['Xe máy', 'Ô tô', 'Xe đạp / Xe điện', 'Đi bộ', 'Khác'];

  static const Map<String, String> familyRelationLabels = {
    'spouse': 'Vợ / Chồng',
    'father': 'Bố',
    'mother': 'Mẹ',
    'child': 'Con',
    'sibling': 'Anh / Chị / Em',
    'grandparent': 'Ông / Bà',
    'guardian': 'Người giám hộ',
    'relative': 'Người thân',
    'other': 'Khác',
  };

  static const Map<String, String> maritalStatusLabels = {
    'single': 'Độc thân',
    'married': 'Đã kết hôn',
    'other': 'Khác',
  };

  static const Map<String, String> bankLabels = {
    'VCB': 'Vietcombank (VCB)',
    'BIDV': 'BIDV',
    'CTG': 'VietinBank (CTG)',
    'VBA': 'Agribank (VBA)',
    'MBB': 'MB Bank (MBB)',
    'TCB': 'Techcombank (TCB)',
    'ACB': 'ACB',
    'VPB': 'VPBank (VPB)',
    'TPB': 'TPBank (TPB)',
    'STB': 'Sacombank (STB)',
    'VIB': 'VIB',
    'SHB': 'SHB',
    'HDB': 'HDBank (HDB)',
    'MSB': 'MSB',
    'OCB': 'OCB',
    'SSB': 'SeABank (SSB)',
    'LPB': 'LPBank (LPB)',
    'EIB': 'Eximbank (EIB)',
    'OTHER': 'Ngân hàng khác',
  };

  static const Map<String, String> degreeLabels = {
    'postgraduate': 'Sau đại học',
    'bachelor': 'Đại học',
    'college': 'Cao đẳng',
    'intermediate': 'Trung cấp',
    'vocational': 'Sơ cấp / Nghề',
    'high_school': 'THPT',
    'other': 'Khác',
  };

  static const Map<String, String> idCardIssuePlaceLabels = {
    'CUC_CS_QLHC_TTXH': 'Cục CS QLHC về TTXH',
    'BO_CONG_AN': 'Bộ Công an',
    'CONG_AN_TINH_TP': 'Công an tỉnh / thành phố',
    'OTHER': 'Nơi cấp khác',
  };

  static const Map<String, String> contractTypeLabels = {
    'probation': 'Thử việc',
    'fixed_1_year': 'HĐ xác định 1 năm',
    'fixed_3_year': 'HĐ xác định 3 năm',
    'indefinite': 'HĐ không xác định thời hạn',
  };

  static String positionLabel(String code) => staffPositionLabels[code] ?? code;
  static String familyRelationLabel(String code) => familyRelationLabels[code] ?? code;
  static String maritalStatusLabel(String code) => maritalStatusLabels[code] ?? code;
  static String bankLabel(String code) => bankLabels[code] ?? code;
  static String degreeLabel(String code) => degreeLabels[code] ?? code;
  static String idCardIssuePlaceLabel(String code) => idCardIssuePlaceLabels[code] ?? code;
  static String contractTypeLabel(String code) => contractTypeLabels[code] ?? code;
}
