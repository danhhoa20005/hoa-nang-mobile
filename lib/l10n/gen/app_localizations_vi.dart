// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get classroomsSwitchClass => 'Chọn lớp';

  @override
  String classroomsStudentCount(int count) {
    return '$count học sinh';
  }

  @override
  String get classroomsNoClasses => 'Bạn chưa được phân công lớp nào.';

  @override
  String get appName => 'Hoa Nắng School';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonCancel => 'Hủy';

  @override
  String get commonConfirm => 'Xác nhận';

  @override
  String get commonSave => 'Lưu';

  @override
  String get commonSend => 'Gửi';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonSeeAll => 'Xem tất cả';

  @override
  String get commonLoading => 'Đang tải…';

  @override
  String get commonSearch => 'Tìm kiếm';

  @override
  String get commonToday => 'Hôm nay';

  @override
  String get commonNote => 'Ghi chú';

  @override
  String get commonOptional => 'Không bắt buộc';

  @override
  String commonUpdatedAt(String time) {
    return 'Cập nhật lúc $time';
  }

  @override
  String get commonStaleData => 'Dữ liệu có thể đã cũ — kéo xuống để tải lại';

  @override
  String get commonOffline => 'Mất kết nối mạng. Dữ liệu hiển thị có thể chưa mới nhất.';

  @override
  String get commonDiscardTitle => 'Bỏ thay đổi chưa lưu?';

  @override
  String get commonDiscardMessage => 'Các thay đổi bạn vừa nhập sẽ bị mất.';

  @override
  String get commonDiscard => 'Bỏ thay đổi';

  @override
  String get commonKeepEditing => 'Tiếp tục sửa';

  @override
  String get commonEmptyTitle => 'Chưa có dữ liệu';

  @override
  String get commonRequiredField => 'Vui lòng nhập thông tin này';

  @override
  String get commonNotAvailable => '—';

  @override
  String get errorNetwork => 'Không thể kết nối tới máy chủ. Kiểm tra mạng và thử lại.';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu. Vui lòng thử lại.';

  @override
  String get errorTimeoutMutation => 'Chưa xác định được kết quả. Hãy tải lại để kiểm tra trước khi gửi lại.';

  @override
  String get errorBadRequest => 'Dữ liệu chưa hợp lệ.';

  @override
  String get errorUnauthorized => 'Phiên đăng nhập không còn hiệu lực.';

  @override
  String get errorForbidden => 'Bạn không có quyền truy cập chức năng này.';

  @override
  String get errorModuleDisabled => 'Phân hệ này chưa được kích hoạt cho trường của bạn.';

  @override
  String get errorNotFound => 'Không tìm thấy dữ liệu hoặc dữ liệu không thuộc phạm vi của bạn.';

  @override
  String get errorConflict => 'Dữ liệu vừa thay đổi. Vui lòng tải lại.';

  @override
  String get errorValidation => 'Thông tin chưa đáp ứng điều kiện.';

  @override
  String get errorRateLimited => 'Bạn thao tác quá nhanh. Vui lòng đợi một chút.';

  @override
  String get errorModuleUnavailable => 'Chức năng chưa được triển khai hoặc chưa kích hoạt.';

  @override
  String get errorMaintenance => 'Hệ thống đang bảo trì. Vui lòng quay lại sau.';

  @override
  String get errorServer => 'Máy chủ gặp sự cố. Vui lòng thử lại sau.';

  @override
  String get errorMalformed => 'Dữ liệu trả về không đúng định dạng.';

  @override
  String get errorUnknown => 'Đã xảy ra lỗi không xác định.';

  @override
  String get authLoginTitle => 'Đăng nhập';

  @override
  String get authLoginSubtitle => 'Dành cho Phụ huynh và Giáo viên';

  @override
  String get authUsername => 'Tên đăng nhập';

  @override
  String get authPassword => 'Mật khẩu';

  @override
  String get authSchoolCode => 'Mã trường';

  @override
  String get authSchoolCodeHint => 'Ví dụ: HOANANG-A';

  @override
  String get authSchoolCodeRequired => 'Tài khoản này tồn tại ở nhiều trường. Vui lòng nhập mã trường.';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authSubmit => 'Đăng nhập';

  @override
  String get authForgotPassword => 'Quên mật khẩu?';

  @override
  String get authForgotPasswordMessage =>
      'Vui lòng liên hệ văn phòng nhà trường để được cấp lại mật khẩu. Ứng dụng không hỗ trợ tự đặt lại mật khẩu.';

  @override
  String get authNoRegistration => 'Tài khoản do nhà trường cấp. Ứng dụng không hỗ trợ tự đăng ký.';

  @override
  String get authInvalidCredentials => 'Tên đăng nhập hoặc mật khẩu không đúng.';

  @override
  String get authAccountLocked => 'Tài khoản đã bị khóa. Vui lòng liên hệ nhà trường.';

  @override
  String get authTenantSuspended => 'Trường đang tạm ngưng sử dụng hệ thống. Vui lòng liên hệ nhà trường.';

  @override
  String get authSessionExpired => 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get authLoggedOut => 'Bạn đã đăng xuất.';

  @override
  String get authPasswordChangedRelogin => 'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.';

  @override
  String get authEmptyCredentials => 'Vui lòng nhập tên đăng nhập và mật khẩu.';

  @override
  String get authSplashConnecting => 'Đang kiểm tra phiên đăng nhập…';

  @override
  String get authSplashOffline => 'Không kết nối được máy chủ để kiểm tra phiên đăng nhập.';

  @override
  String get authUnsupportedRoleTitle => 'Vai trò chưa được hỗ trợ';

  @override
  String authUnsupportedRoleMessage(String role) {
    return 'Ứng dụng di động hiện dành cho Phụ huynh và Giáo viên. Vai trò \"$role\" vui lòng sử dụng phiên bản web của nhà trường.';
  }

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authLogoutConfirm => 'Bạn có chắc muốn đăng xuất khỏi thiết bị này?';

  @override
  String get authContactSchool => 'Liên hệ nhà trường';

  @override
  String get passwordTitle => 'Đổi mật khẩu';

  @override
  String get passwordCurrent => 'Mật khẩu hiện tại';

  @override
  String get passwordNew => 'Mật khẩu mới';

  @override
  String get passwordConfirm => 'Nhập lại mật khẩu mới';

  @override
  String get passwordRule => 'Từ 8 đến 72 ký tự và khác mật khẩu hiện tại.';

  @override
  String get passwordMismatch => 'Mật khẩu nhập lại không khớp.';

  @override
  String get passwordLength => 'Mật khẩu mới phải từ 8 đến 72 ký tự.';

  @override
  String get passwordSame => 'Mật khẩu mới phải khác mật khẩu hiện tại.';

  @override
  String get passwordWrongCurrent => 'Mật khẩu hiện tại không đúng.';

  @override
  String get passwordSubmit => 'Cập nhật mật khẩu';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navCareBook => 'Sổ bé';

  @override
  String get navPickup => 'Đón trẻ';

  @override
  String get navMessages => 'Tin nhắn';

  @override
  String get navAccount => 'Tài khoản';

  @override
  String get navToday => 'Hôm nay';

  @override
  String get navClass => 'Lớp học';

  @override
  String get navCare => 'Chăm sóc';

  @override
  String get navPersonal => 'Cá nhân';

  @override
  String get greetingMorning => 'Chào buổi sáng';

  @override
  String get greetingAfternoon => 'Chào buổi chiều';

  @override
  String get greetingEvening => 'Chào buổi tối';

  @override
  String get statusPresent => 'Có mặt';

  @override
  String get statusLate => 'Đi muộn';

  @override
  String get statusAbsent => 'Vắng';

  @override
  String get statusAbsentPermission => 'Nghỉ có phép';

  @override
  String get statusNotRecorded => 'Chưa điểm danh';

  @override
  String get statusPending => 'Chờ duyệt';

  @override
  String get statusApproved => 'Đã duyệt';

  @override
  String get statusRejected => 'Từ chối';

  @override
  String get statusCancelled => 'Đã hủy';

  @override
  String get statusScheduled => 'Đã đăng ký';

  @override
  String get statusConfirmed => 'Đã bàn giao';

  @override
  String get statusResponded => 'Đã phản hồi';

  @override
  String get statusPaid => 'Đã thanh toán';

  @override
  String get statusPartial => 'Thanh toán một phần';

  @override
  String get statusUnpaid => 'Chưa thanh toán';

  @override
  String get statusUnknown => 'Không xác định';

  @override
  String get studentsSwitchChild => 'Chọn bé';

  @override
  String get studentsNoChildren => 'Tài khoản chưa được liên kết với học sinh nào. Vui lòng liên hệ nhà trường.';

  @override
  String get studentsLoadChildrenError => 'Không tải được danh sách con';
}
