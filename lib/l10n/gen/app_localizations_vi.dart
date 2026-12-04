// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get announcementsTitle => 'Thông báo lớp';

  @override
  String get announcementsNewTitle => 'Gửi thông báo lớp';

  @override
  String get announcementsNewAction => 'Gửi thông báo';

  @override
  String get announcementsEmptyTitle => 'Chưa có thông báo lớp';

  @override
  String get announcementsEmptyMessage => 'Các thông báo từ giáo viên chủ nhiệm sẽ hiển thị tại đây.';

  @override
  String get announcementsTargetClass => 'Lớp nhận thông báo';

  @override
  String get announcementsTitleLabel => 'Tiêu đề thông báo';

  @override
  String get announcementsTitleHint => 'Ví dụ: Lịch dã ngoại cuối tuần';

  @override
  String get announcementsTitleError => 'Vui lòng nhập tiêu đề từ 1 đến 160 ký tự.';

  @override
  String get announcementsContentLabel => 'Nội dung';

  @override
  String get announcementsContentHint => 'Nhập nội dung chi tiết gửi tới phụ huynh…';

  @override
  String get announcementsContentError => 'Vui lòng nhập nội dung từ 1 đến 2000 ký tự.';

  @override
  String get announcementsSubmit => 'Gửi tới phụ huynh lớp';

  @override
  String get announcementsConfirmTitle => 'Xác nhận gửi thông báo?';

  @override
  String announcementsConfirmMessage(String className) {
    return 'Thông báo này sẽ được gửi tới toàn bộ phụ huynh của lớp $className và không thể thu hồi.';
  }

  @override
  String get announcementsCreatedSuccess => 'Đã gửi thông báo tới phụ huynh lớp.';

  @override
  String announcementsByAuthor(String author, String time) {
    return '$author · $time';
  }

  @override
  String get attendanceParentTitle => 'Chuyên cần';

  @override
  String get attendanceTeacherTitle => 'Điểm danh lớp';

  @override
  String get attendanceNoChild => 'Chưa có học sinh nào được liên kết với tài khoản.';

  @override
  String get attendanceRequestLeave => 'Xin nghỉ phép';

  @override
  String get attendancePrevMonth => 'Tháng trước';

  @override
  String get attendanceNextMonth => 'Tháng sau';

  @override
  String get attendanceSummaryTitle => 'Tổng hợp trong tháng';

  @override
  String get attendanceCalendarTitle => 'Lịch điểm danh';

  @override
  String get attendanceDetailsTitle => 'Chi tiết theo ngày';

  @override
  String get attendanceEmptyMonth => 'Chưa có bản ghi điểm danh nào trong tháng này.';

  @override
  String get attendanceShortPresent => 'CM';

  @override
  String get attendanceShortLate => 'M';

  @override
  String get attendanceShortAbsent => 'V';

  @override
  String get attendanceShortAbsentPermission => 'P';

  @override
  String get attendanceCheckIn => 'Giờ đến';

  @override
  String get attendanceCheckOut => 'Giờ về';

  @override
  String get attendancePicker => 'Người đón';

  @override
  String get attendanceRecordedBy => 'Người ghi';

  @override
  String get attendanceEmptyClass => 'Lớp chưa có học sinh nào để điểm danh.';

  @override
  String get attendanceMarkAllPresent => 'Có mặt tất cả';

  @override
  String get attendanceUnsavedTag => 'Chưa lưu';

  @override
  String get attendanceAddNote => 'Thêm ghi chú';

  @override
  String get attendanceEditNote => 'Sửa ghi chú';

  @override
  String attendanceNoteSheetTitle(String name) {
    return 'Ghi chú · $name';
  }

  @override
  String get attendanceNoteHint => 'Nhập ghi chú điểm danh (tối đa 500 ký tự)';

  @override
  String get attendanceClearNote => 'Xóa ghi chú';

  @override
  String attendanceSaveCount(int count) {
    return 'Lưu điểm danh ($count)';
  }

  @override
  String get attendanceNoChanges => 'Chưa có thay đổi để lưu';

  @override
  String get attendanceDiscardMessage => 'Các thay đổi điểm danh bạn vừa chọn chưa được lưu và sẽ bị mất.';

  @override
  String attendanceSaveAllSuccess(int count) {
    return 'Đã lưu điểm danh cho $count học sinh.';
  }

  @override
  String attendanceSavePartial(int saved, int failed) {
    return 'Đã lưu $saved học sinh, $failed học sinh chưa lưu được. Kiểm tra các dòng báo lỗi.';
  }

  @override
  String get attendanceSaveUnknown =>
      'Chưa rõ kết quả một số bản ghi do hết thời gian chờ. Đã tải lại từ máy chủ để kiểm tra.';

  @override
  String get attendanceRowUnknown =>
      'Chưa rõ kết quả lưu do hết thời gian chờ — hãy kiểm tra lại trạng thái mới nhất từ máy chủ.';

  @override
  String get attendanceRowAlreadyExists =>
      'Học sinh đã có bản ghi điểm danh trên hệ thống — đã cập nhật dữ liệu mới nhất.';

  @override
  String get attendanceRowFailed => 'Không lưu được bản ghi này. Vui lòng kiểm tra và lưu lại.';

  @override
  String get chatNewMessage => 'Tin nhắn mới';

  @override
  String get chatSearchHint => 'Tìm theo tên người nhận, bé hoặc lớp';

  @override
  String get chatEmptyTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get chatEmptyMessage => 'Bắt đầu trao đổi trực tiếp với giáo viên hoặc phụ huynh.';

  @override
  String get chatSearchEmptyTitle => 'Không tìm thấy cuộc trò chuyện phù hợp';

  @override
  String get chatNoMessagesPreview => 'Chưa có tin nhắn';

  @override
  String chatUnreadSemantic(int count) {
    return '$count tin nhắn chưa đọc';
  }

  @override
  String get chatContactsTitle => 'Tin nhắn mới';

  @override
  String get chatContactsSearchHint => 'Tìm theo tên, tên bé hoặc lớp';

  @override
  String get chatContactsEmptyTitle => 'Chưa có liên hệ khả dụng';

  @override
  String get chatContactsEmptyMessage =>
      'Danh bạ chỉ hiển thị giáo viên chủ nhiệm hoặc phụ huynh đang liên kết với học sinh.';

  @override
  String get chatThreadEmptyTitle => 'Chưa có tin nhắn nào';

  @override
  String get chatThreadEmptyMessage => 'Hãy gửi tin nhắn đầu tiên để bắt đầu trao đổi.';

  @override
  String get chatLoadOlder => 'Tải tin nhắn cũ hơn';

  @override
  String get chatInputHint => 'Nhập tin nhắn…';

  @override
  String get chatSending => 'Đang gửi…';

  @override
  String get chatSendFailed => 'Gửi thất bại';

  @override
  String get chatSendUnknown =>
      'Chưa rõ tin nhắn đã gửi hay chưa (hết thời gian chờ). Hãy tải lại để kiểm tra trước khi gửi lại.';

  @override
  String get chatCheckDelivery => 'Kiểm tra lại';

  @override
  String get chatRetrySend => 'Gửi lại';

  @override
  String get chatDiscardFailed => 'Bỏ tin';

  @override
  String get chatEdited => 'Đã sửa';

  @override
  String get chatDeleted => 'Tin nhắn đã bị xóa';

  @override
  String get chatEditAction => 'Chỉnh sửa tin nhắn';

  @override
  String get chatDeleteAction => 'Xóa tin nhắn';

  @override
  String get chatEditTitle => 'Chỉnh sửa tin nhắn';

  @override
  String get chatEditLabel => 'Nội dung tin nhắn';

  @override
  String get chatDeleteConfirmTitle => 'Xóa tin nhắn?';

  @override
  String get chatDeleteConfirmMessage => 'Nội dung tin nhắn sẽ bị ẩn với cả hai bên.';

  @override
  String get chatRefreshTooltip => 'Tải lại tin nhắn';

  @override
  String chatStudentClass(String student, String className) {
    return '$student · $className';
  }

  @override
  String get chatMoreOptions => 'Tùy chọn cuộc trò chuyện';

  @override
  String get chatArchiveAction => 'Lưu trữ cuộc trò chuyện';

  @override
  String get chatArchiveConfirmTitle => 'Lưu trữ cuộc trò chuyện?';

  @override
  String get chatArchiveConfirmMessage =>
      'Cuộc trò chuyện sẽ được ẩn khỏi danh sách tin nhắn chính. Tin nhắn mới sau này vẫn có thể hiển thị lại theo quy định của nhà trường.';

  @override
  String get chatArchivedSuccess => 'Đã lưu trữ cuộc trò chuyện.';

  @override
  String get chatSafetyAction => 'Hướng dẫn an toàn & phản ánh vi phạm';

  @override
  String get chatSafetyTitle => 'An toàn trao đổi trong nhà trường';

  @override
  String get chatSafetyBody =>
      'Hệ thống tin nhắn Hoa Nắng chỉ cho phép trao đổi giữa phụ huynh đã xác minh và giáo viên chủ nhiệm của bé.\n\n• Để ẩn cuộc trò chuyện khỏi hộp thư chính, chọn \"Lưu trữ cuộc trò chuyện\".\n• Nếu gặp nội dung không phù hợp hoặc cần hỗ trợ khẩn, vui lòng chụp màn hình và phản ánh trực tiếp tới Văn phòng nhà trường hoặc Ban Giám hiệu để được xử lý chính thức.';

  @override
  String get classroomsSwitchClass => 'Chọn lớp';

  @override
  String classroomsStudentCount(int count) {
    return '$count học sinh';
  }

  @override
  String get classroomsNoClasses => 'Bạn chưa được phân công lớp nào.';

  @override
  String get classroomsTitle => 'Danh sách lớp';

  @override
  String get classroomsSearchHint => 'Tìm theo tên hoặc mã học sinh';

  @override
  String get classroomsFilterAll => 'Tất cả';

  @override
  String get classroomsEmptyStudents => 'Lớp hiện chưa có học sinh nào.';

  @override
  String get classroomsEmptySearch => 'Không tìm thấy học sinh phù hợp với từ khóa.';

  @override
  String get classroomsEmptyFilter => 'Không có học sinh thuộc trạng thái đã chọn.';

  @override
  String get classroomsClearFilter => 'Xem tất cả';

  @override
  String get classroomsLoadMore => 'Tải thêm học sinh';

  @override
  String get classroomsStudentDetailTitle => 'Hồ sơ học sinh';

  @override
  String get classroomsHealthAlertTitle => 'Cảnh báo dị ứng & bệnh nền';

  @override
  String get classroomsNoHealthAlert => 'Không có cảnh báo dị ứng hoặc bệnh nền.';

  @override
  String get classroomsAllergiesLabel => 'Dị ứng';

  @override
  String get classroomsDiseaseLabel => 'Bệnh nền / lưu ý y tế';

  @override
  String get classroomsBasicInfoTitle => 'Thông tin cơ bản';

  @override
  String get classroomsStudentCode => 'Mã học sinh';

  @override
  String get classroomsClassName => 'Lớp học';

  @override
  String get classroomsBirthDate => 'Ngày sinh';

  @override
  String get classroomsGender => 'Giới tính';

  @override
  String get classroomsGenderMale => 'Nam';

  @override
  String get classroomsGenderFemale => 'Nữ';

  @override
  String get classroomsBloodType => 'Nhóm máu';

  @override
  String get classroomsAddress => 'Địa chỉ';

  @override
  String get classroomsEmergencyContact => 'Liên hệ khẩn cấp';

  @override
  String get classroomsAuthorizedPickersTitle => 'Người được phép đón trẻ';

  @override
  String get classroomsNoPickers => 'Chưa có người được ủy quyền đón trẻ.';

  @override
  String get classroomsGrowthTitle => 'Tăng trưởng gần đây';

  @override
  String get classroomsNoGrowth => 'Chưa có bản ghi tăng trưởng.';

  @override
  String get classroomsVaccinationsTitle => 'Lịch sử tiêm chủng';

  @override
  String get classroomsNoVaccinations => 'Chưa có thông tin tiêm chủng.';

  @override
  String get classroomsAttendance30dTitle => 'Điểm danh 30 ngày gần nhất';

  @override
  String get classroomsNoAttendance30d => 'Chưa có bản ghi điểm danh nào trong 30 ngày qua.';

  @override
  String get classroomsMessageParent => 'Nhắn tin phụ huynh';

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
  String get commonStaleShort => 'Có thể đã cũ';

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
  String get commonUnread => 'Chưa đọc';

  @override
  String get commonMessageOptions => 'Tùy chọn tin nhắn';

  @override
  String get commonSheetExpand => 'Mở rộng bảng';

  @override
  String get commonSheetCollapse => 'Thu gọn bảng';

  @override
  String get commonDetails => 'Chi tiết';

  @override
  String get commonCollapse => 'Thu gọn';

  @override
  String get commonDismissAlert => 'Ẩn thông báo';

  @override
  String get commonNewTag => 'MỚI';

  @override
  String get commonBannerResume => 'Tiếp tục tin chạy';

  @override
  String get commonBannerPause => 'Tạm dừng tin chạy';

  @override
  String get commonBannerNext => 'Tin tiếp theo';

  @override
  String get commonBannerClose => 'Đóng dải tin';

  @override
  String get commonApprove => 'Phê duyệt';

  @override
  String get commonReject => 'Từ chối';

  @override
  String get commonProcessing => 'Đang xử lý…';

  @override
  String get commonApproved => 'Đã phê duyệt';

  @override
  String get commonRejected => 'Đã từ chối';

  @override
  String get commonChecklistAllDone => 'Đã hoàn thành hết hôm nay';

  @override
  String commonChecklistProgressSemantic(int done, int total) {
    return 'Hoàn thành $done trên $total việc';
  }

  @override
  String get commonCopy => 'Sao chép';

  @override
  String get commonCopied => 'Đã sao chép';

  @override
  String get commonOtpHint => 'Nhập mã OTP 6 chữ số';

  @override
  String get commonYesterday => 'Hôm qua';

  @override
  String get commonOther => 'Khác';

  @override
  String get commonModuleDisabledSnack => 'Chức năng này hiện chưa được bật cho trường của bạn';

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
  String get errorStorage => 'Không thể truy cập bộ nhớ bảo mật trên thiết bị. Vui lòng thử lại hoặc đăng nhập lại.';

  @override
  String get errorUnknown => 'Đã xảy ra lỗi không xác định.';

  @override
  String get authLoginTitle => 'Đăng nhập';

  @override
  String get authLoginSubtitle => 'Cổng thông tin dành cho Phụ huynh, Giáo viên và Nhân sự nhà trường';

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
  String get authLogoutAllConfirmed => 'Đã đăng xuất và thu hồi phiên trên tất cả thiết bị.';

  @override
  String get authLogoutAllUnconfirmed =>
      'Đã đăng xuất trên thiết bị này, nhưng chưa xác nhận được máy chủ đã thu hồi các thiết bị khác do mất kết nối. Hãy thử lại khi có mạng.';

  @override
  String get authLogoutAllFailed =>
      'Đã đăng xuất trên thiết bị này, nhưng không thể thu hồi phiên trên các thiết bị khác. Hãy đăng nhập lại và đổi mật khẩu nếu nghi ngờ rủi ro.';

  @override
  String get authLogoutLocalOnly => 'Đã đăng xuất trên thiết bị này. Chưa thể báo máy chủ do lỗi kết nối.';

  @override
  String get authLogoutLocalClearFailed =>
      'Đã thoát phiên hiện tại nhưng không thể xóa sạch bộ nhớ bảo mật thiết bị. Hãy kiểm tra lại thiết bị trước khi dùng chung.';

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
    return 'Ứng dụng di động hỗ trợ Phụ huynh, Ban Giám đốc, Giáo viên, Bếp, Kế toán, Nhân sự và Bảo vệ. Vai trò quản trị \"$role\" vui lòng sử dụng phiên bản web của nhà trường.';
  }

  @override
  String get authLogout => 'Đăng xuất';

  @override
  String get authLogoutConfirm => 'Bạn có chắc muốn đăng xuất khỏi thiết bị này?';

  @override
  String get authLogoutAllDevices => 'Đăng xuất tất cả thiết bị';

  @override
  String get authLogoutAllConfirm =>
      'Toàn bộ phiên đăng nhập trên các thiết bị khác sẽ bị thu hồi ngay lập tức. Bạn muốn tiếp tục?';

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
  String get navMenu => 'Menu';

  @override
  String get navToday => 'Hôm nay';

  @override
  String get navClass => 'Lớp học';

  @override
  String get navCare => 'Chăm sóc';

  @override
  String get navPersonal => 'Cá nhân';

  @override
  String get navOverview => 'Tổng quan';

  @override
  String get navApprovals => 'Phê duyệt';

  @override
  String get navOperations => 'Điều hành';

  @override
  String get navReports => 'Báo cáo';

  @override
  String get navTuition => 'Học phí';

  @override
  String get navExpenses => 'Chi phí';

  @override
  String get navCashbook => 'Sổ quỹ';

  @override
  String get navMenus => 'Thực đơn';

  @override
  String get navKitchenInventory => 'Kho bếp';

  @override
  String get navTasks => 'Nhiệm vụ';

  @override
  String get navHr => 'Nhân sự';

  @override
  String get navStaffing => 'Phân công';

  @override
  String get navTimekeeping => 'Chấm công';

  @override
  String get navPayroll => 'Lương';

  @override
  String get navGateDuty => 'Trực cổng';

  @override
  String get navGatePickup => 'Đón trả';

  @override
  String get navVisitors => 'Khách';

  @override
  String get navSecurity => 'An ninh';

  @override
  String get navWorkspace => 'Không gian';

  @override
  String navTabBadgeSemantic(String label, String count) {
    return '$label, $count mới';
  }

  @override
  String get authBrandShort => 'Hoa Nắng';

  @override
  String get authBrandPillPreschool => 'Mầm Non';

  @override
  String get authSplashWelcomePrefix => 'Chào mừng đến';

  @override
  String get authSplashTagline => 'Nơi bé bắt đầu hành trình\nhọc tập vui vẻ.';

  @override
  String get authOnboardingSlide1Line1 => 'Khám phá';

  @override
  String get authOnboardingSlide1Line2 => 'ngôi trường';

  @override
  String get authOnboardingSlide2Line1 => 'Học mà';

  @override
  String get authOnboardingSlide2Line2 => 'chơi';

  @override
  String get authOnboardingSlide3Line1 => 'Kết nối';

  @override
  String get authOnboardingSlide3Line2 => 'yêu thương';

  @override
  String get authOnboardingSkip => 'Bỏ qua';

  @override
  String get authOnboardingContinue => 'Tiếp tục';

  @override
  String get authOnboardingStart => 'Bắt đầu';

  @override
  String get authUsernameRequired => 'Vui lòng nhập tên đăng nhập';

  @override
  String get authPasswordRequired => 'Vui lòng nhập mật khẩu';

  @override
  String get authSupportShort => 'Hỗ trợ';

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
  String get authSwitchAccount => 'Đăng nhập tài khoản khác';

  @override
  String get privacyShieldHint => 'Nội dung được ẩn để bảo vệ thông tin học sinh';

  @override
  String get privacyShowSensitive => 'Hiện thông tin nhạy cảm';

  @override
  String get privacyHideSensitive => 'Ẩn thông tin nhạy cảm';

  @override
  String get commonNotFoundRoute => 'Không tìm thấy màn hình yêu cầu';

  @override
  String get commonBackHome => 'Về trang chủ';

  @override
  String get dailyCareParentTitle => 'Sổ bé';

  @override
  String get dailyCareTeacherTitle => 'Sổ chăm sóc lớp';

  @override
  String get dailyCareFilterAll => 'Tất cả';

  @override
  String get dailyCareActivities => 'Hoạt động';

  @override
  String get dailyCareMeals => 'Ăn uống';

  @override
  String get dailyCareSleep => 'Giấc ngủ';

  @override
  String get dailyCareHealth => 'Sức khỏe';

  @override
  String get dailyCareClassReport => 'Sổ chung của lớp';

  @override
  String get dailyCarePersonalReport => 'Nhật ký riêng của bé';

  @override
  String get dailyCarePrivateNote => 'Lưu ý riêng cho bé';

  @override
  String dailyCareRecordedBy(String name) {
    return 'Người ghi: $name';
  }

  @override
  String dailyCareSentAt(String time) {
    return 'Gửi lúc $time';
  }

  @override
  String get dailyCareNotRecorded => 'Chưa ghi';

  @override
  String get dailyCareEmptyTitle => 'Chưa có sổ chăm sóc';

  @override
  String get dailyCareEmptyMessage => 'Khi cô giáo gửi sổ trong ngày, nội dung sẽ hiển thị tại đây.';

  @override
  String get dailyCareEmptyFiltered => 'Không có sổ chăm sóc trong ngày đã chọn.';

  @override
  String get dailyCareClassSourceError => 'Không tải được sổ chung của lớp';

  @override
  String get dailyCarePersonalSourceError => 'Không tải được nhật ký riêng của bé';

  @override
  String get dailyCareNoClass => 'Bé chưa được xếp lớp nên chưa có sổ chung của lớp.';

  @override
  String get dailyCareMediaNotice => 'Ảnh hoạt động hiện chỉ xem được trên cổng web của trường.';

  @override
  String get dailyCareFormDate => 'Ngày ghi sổ';

  @override
  String get dailyCareFieldHint => 'Nhập nội dung (tối đa 1000 ký tự)';

  @override
  String get dailyCareStudentNotesTitle => 'Lưu ý riêng từng trẻ';

  @override
  String get dailyCareStudentNotesHelp => 'Lưu ý riêng chỉ gửi tới phụ huynh của đúng bé đó.';

  @override
  String get dailyCareAddNote => 'Thêm lưu ý';

  @override
  String get dailyCareEditNote => 'Sửa lưu ý';

  @override
  String dailyCareNoteFor(String name) {
    return 'Lưu ý riêng cho $name';
  }

  @override
  String get dailyCareRemoveNote => 'Xóa lưu ý';

  @override
  String get dailyCarePersonalLog => 'Nhật ký riêng';

  @override
  String dailyCarePersonalTitle(String name) {
    return 'Nhật ký riêng · $name';
  }

  @override
  String get dailyCarePersonalSaved => 'Đã lưu nhật ký riêng của bé';

  @override
  String get dailyCarePreview => 'Xem lại trước khi gửi';

  @override
  String get dailyCarePreviewTitle => 'Xem lại sổ chăm sóc';

  @override
  String get dailyCareSubmit => 'Gửi sổ';

  @override
  String get dailyCareConfirmTitle => 'Gửi sổ chăm sóc?';

  @override
  String dailyCareConfirmMessage(String className) {
    return 'Sổ chung sẽ được gửi tới phụ huynh của lớp $className. Lưu ý riêng chỉ gửi tới phụ huynh của bé đó.';
  }

  @override
  String get dailyCareSubmitSuccess => 'Đã gửi sổ chăm sóc';

  @override
  String get dailyCareUnsaved => 'Có thay đổi chưa gửi';

  @override
  String dailyCareSentInfo(String time, String name) {
    return 'Đã gửi lúc $time · $name';
  }

  @override
  String get dailyCareNotSentYet => 'Chưa gửi sổ cho ngày này';

  @override
  String get dailyCareDiscardChanges => 'Hoàn tác thay đổi';

  @override
  String get dailyCareErrorEmpty => 'Vui lòng nhập nhận xét chung hoặc ít nhất một lưu ý riêng.';

  @override
  String get dailyCareErrorTooLong => 'Mỗi mục tối đa 1000 ký tự.';

  @override
  String get dailyCareErrorFuture => 'Không thể ghi sổ cho ngày tương lai.';

  @override
  String get dailyCareHistoryTitle => 'Các ngày đã gửi gần đây';

  @override
  String get dailyCareStudentsError => 'Không tải được danh sách học sinh của lớp';

  @override
  String get dailyCareNoStudents => 'Lớp chưa có học sinh.';

  @override
  String dailyCareNotesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lưu ý riêng',
      zero: 'Chưa có lưu ý riêng',
    );
    return '$_temp0';
  }

  @override
  String get dailyCareNoClassAssigned => 'Bạn chưa được phân công lớp nào.';

  @override
  String get dailyCareChangeDateTitle => 'Đổi ngày khi chưa gửi?';

  @override
  String get dailyCareChangeDateMessage =>
      'Bản nháp của ngày hiện tại vẫn được giữ tạm trong phiên làm việc này nhưng CHƯA được gửi tới phụ huynh.';

  @override
  String get dailyCareLeaveTitle => 'Rời trang khi chưa gửi sổ?';

  @override
  String get dailyCareLeaveMessage => 'Nội dung bạn vừa nhập chưa được gửi tới phụ huynh.';

  @override
  String get dailyCareCommonSection => 'Nhận xét chung của lớp';

  @override
  String get dailyCareChangeClassTitle => 'Đổi lớp khi chưa gửi?';

  @override
  String get dailyCareChangeClassMessage =>
      'Bản nháp của lớp hiện tại sẽ được giữ tạm trong phiên này nhưng CHƯA được gửi tới phụ huynh.';

  @override
  String get dailyCarePickDate => 'Chọn ngày';

  @override
  String get dailyCareYesterday => 'Hôm qua';

  @override
  String get dailyCareClearFilter => 'Xem tất cả ngày';

  @override
  String get dailyCareOpenToEdit => 'Mở ngày này để sửa';

  @override
  String get dailyCareHistoryEmpty => 'Lớp chưa có sổ chăm sóc nào được gửi.';

  @override
  String get dailyCareNoChildSelected => 'Chưa có thông tin bé để hiển thị sổ chăm sóc.';

  @override
  String get dailyCareDiscardTitle => 'Hoàn tác bản nháp sổ chăm sóc?';

  @override
  String get dailyCareDiscardBody => 'Các nội dung bạn vừa nhập cho ngày này sẽ trở về bản đã gửi trước đó.';

  @override
  String get feedbackTitle => 'Góp ý nhà trường';

  @override
  String get feedbackNewTitle => 'Gửi góp ý';

  @override
  String get feedbackNewAction => 'Gửi góp ý mới';

  @override
  String get feedbackEmptyTitle => 'Chưa có góp ý nào';

  @override
  String get feedbackEmptyMessage => 'Góp ý của bạn được gửi riêng tới ban quản lý nhà trường.';

  @override
  String get feedbackCategory => 'Nhóm góp ý';

  @override
  String get feedbackCategoryGeneral => 'Chung';

  @override
  String get feedbackCategoryHealth => 'Sức khỏe';

  @override
  String get feedbackCategoryTuition => 'Học phí';

  @override
  String get feedbackCategoryService => 'Dịch vụ';

  @override
  String get feedbackCategoryComplaint => 'Khiếu nại';

  @override
  String get feedbackSubject => 'Tiêu đề';

  @override
  String get feedbackSubjectError => 'Tiêu đề cần từ 3 đến 160 ký tự';

  @override
  String get feedbackMessage => 'Nội dung';

  @override
  String get feedbackMessageError => 'Nội dung cần từ 10 đến 3000 ký tự';

  @override
  String feedbackForChild(String name) {
    return 'Góp ý về bé $name';
  }

  @override
  String get feedbackSubmit => 'Gửi góp ý';

  @override
  String get feedbackSubmitted => 'Đã gửi góp ý tới nhà trường.';

  @override
  String get feedbackSchoolResponse => 'Phản hồi từ nhà trường';

  @override
  String feedbackResponder(String name, String time) {
    return '$name · $time';
  }

  @override
  String feedbackSentAt(String time) {
    return 'Gửi lúc $time';
  }

  @override
  String get feedbackStatusInProgress => 'Đang xử lý';

  @override
  String get feedbackStatusClosed => 'Đã đóng';

  @override
  String get healthTitle => 'Sức khỏe của bé';

  @override
  String get healthProfileTitle => 'Hồ sơ học sinh';

  @override
  String get healthHeightLabel => 'Chiều cao';

  @override
  String get healthWeightLabel => 'Cân nặng';

  @override
  String healthCmValue(String value) {
    return '$value cm';
  }

  @override
  String healthKgValue(String value) {
    return '$value kg';
  }

  @override
  String get healthGrowthSection => 'Biểu đồ tăng trưởng';

  @override
  String get healthGrowthEmpty => 'Chưa có dữ liệu đo chiều cao, cân nặng.';

  @override
  String get healthGrowthSeriesHeight => 'Chiều cao (cm)';

  @override
  String get healthGrowthSeriesWeight => 'Cân nặng (kg)';

  @override
  String healthGrowthChartSemantics(String metric, int count, String summary) {
    return 'Biểu đồ tăng trưởng $metric với $count lần đo. $summary';
  }

  @override
  String get healthGrowthSinglePointNote => 'Cần từ 2 lần đo trở lên để vẽ đường xu hướng.';

  @override
  String get healthAllergiesSection => 'Dị ứng';

  @override
  String get healthAllergiesEmpty => 'Chưa ghi nhận dị ứng.';

  @override
  String get healthConditionsSection => 'Bệnh nền & lưu ý y tế';

  @override
  String get healthConditionsEmpty => 'Chưa ghi nhận bệnh nền.';

  @override
  String get healthBloodTypeLabel => 'Nhóm máu';

  @override
  String get healthBloodTypeUnknown => 'Chưa cập nhật';

  @override
  String get healthVaccinationsSection => 'Lịch sử tiêm chủng';

  @override
  String get healthVaccinationsEmpty => 'Chưa ghi nhận mũi tiêm nào.';

  @override
  String get healthEmergencySection => 'Liên hệ khẩn cấp';

  @override
  String get healthEmergencyName => 'Người liên hệ';

  @override
  String get healthEmergencyPhone => 'Số điện thoại';

  @override
  String get healthEmergencyEmpty => 'Chưa cập nhật liên hệ khẩn cấp.';

  @override
  String get healthRequestUpdateButton => 'Gửi yêu cầu cập nhật hồ sơ';

  @override
  String get healthProfileRequestUpdateButton => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get healthInfoSection => 'Thông tin cơ bản';

  @override
  String get healthStudentCode => 'Mã học sinh';

  @override
  String get healthFullName => 'Họ và tên';

  @override
  String get healthBirthDate => 'Ngày sinh';

  @override
  String get healthGender => 'Giới tính';

  @override
  String get healthGenderMale => 'Nam';

  @override
  String get healthGenderFemale => 'Nữ';

  @override
  String get healthClassName => 'Lớp học';

  @override
  String get healthAddress => 'Địa chỉ';

  @override
  String get healthPickersSection => 'Người được phép đón';

  @override
  String get healthPickersEmpty => 'Chưa có danh sách người được phép đón.';

  @override
  String get healthNoChildSelected => 'Chưa chọn học sinh để xem thông tin.';

  @override
  String get healthRecordDisclaimer =>
      'Số liệu được hiển thị nguyên trạng từ hồ sơ nhà trường, không thay thế tư vấn y tế.';

  @override
  String healthVaccinationDose(int dose) {
    return 'Mũi $dose';
  }

  @override
  String get healthGenderOther => 'Khác';

  @override
  String get leaveRequestsTitle => 'Đơn xin nghỉ';

  @override
  String get leaveRequestsTeacherTitle => 'Đơn xin nghỉ của lớp';

  @override
  String get leaveRequestsNewTitle => 'Gửi đơn xin nghỉ';

  @override
  String get leaveRequestsNewAction => 'Tạo đơn mới';

  @override
  String get leaveRequestsEmptyTitle => 'Chưa có đơn xin nghỉ';

  @override
  String get leaveRequestsEmptyParentMessage => 'Khi bé cần nghỉ học, bạn có thể gửi đơn trực tiếp tới nhà trường.';

  @override
  String get leaveRequestsEmptyTeacherMessage => 'Chưa có đơn xin nghỉ phù hợp trong lớp này.';

  @override
  String leaveRequestsForChild(String name) {
    return 'Xin nghỉ cho bé $name';
  }

  @override
  String get leaveRequestsStartDate => 'Từ ngày';

  @override
  String get leaveRequestsEndDate => 'Đến ngày';

  @override
  String leaveRequestsDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get leaveRequestsReason => 'Lý do xin nghỉ';

  @override
  String get leaveRequestsReasonHint => 'Ví dụ: Bé bị sốt nhẹ, gia đình xin phép cho bé nghỉ ở nhà theo dõi.';

  @override
  String get leaveRequestsReasonError => 'Lý do cần từ 5 đến 500 ký tự';

  @override
  String get leaveRequestsDateOrderError => 'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu';

  @override
  String get leaveRequestsNoSchoolDayError => 'Khoảng ngày cần có ít nhất một ngày học (Thứ Hai – Thứ Sáu)';

  @override
  String get leaveRequestsSubmit => 'Gửi đơn xin nghỉ';

  @override
  String get leaveRequestsSubmitted => 'Đã gửi đơn xin nghỉ tới nhà trường.';

  @override
  String leaveRequestsRequester(String name) {
    return 'Người gửi: $name';
  }

  @override
  String get leaveRequestsReviewSection => 'Phản hồi duyệt đơn';

  @override
  String leaveRequestsReviewer(String name) {
    return 'Người duyệt: $name';
  }

  @override
  String get leaveRequestsFilterAll => 'Tất cả';

  @override
  String get leaveRequestsTeacherReadOnlyHint =>
      'Giáo viên xem để nắm lịch nghỉ của lớp; việc duyệt đơn do Ban giám hiệu thực hiện.';

  @override
  String get leaveRequestsMaxDaysError => 'Đơn xin nghỉ tối đa 60 ngày học.';

  @override
  String get notificationsTitle => 'Thông báo';

  @override
  String get notificationsFilterAll => 'Tất cả';

  @override
  String get notificationsFilterUnread => 'Chưa đọc';

  @override
  String get notificationsMarkAllRead => 'Đọc tất cả';

  @override
  String get notificationsAllMarkedRead => 'Đã đánh dấu tất cả thông báo là đã đọc.';

  @override
  String get notificationsEmptyTitle => 'Chưa có thông báo nào';

  @override
  String get notificationsEmptyUnreadTitle => 'Không có thông báo chưa đọc';

  @override
  String get notificationsEmptyMessage => 'Thông báo mới từ nhà trường và lớp học sẽ hiển thị tại đây.';

  @override
  String get notificationsDetailTitle => 'Chi tiết thông báo';

  @override
  String get nutritionTitle => 'Thực đơn tuần';

  @override
  String nutritionWeekLabel(int week) {
    return 'Tuần $week';
  }

  @override
  String nutritionDateRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get nutritionEmptyTitle => 'Chưa có thực đơn';

  @override
  String get nutritionEmptyMessage => 'Nhà trường chưa công bố thực đơn cho lớp này.';

  @override
  String get nutritionEmptyDays => 'Thực đơn tuần này chưa có chi tiết món ăn theo ngày.';

  @override
  String nutritionCalories(int calories) {
    return '$calories kcal';
  }

  @override
  String get nutritionMealBreakfast => 'Bữa sáng';

  @override
  String get nutritionMealMorningSnack => 'Bữa phụ sáng';

  @override
  String get nutritionMealLunch => 'Bữa trưa';

  @override
  String get nutritionMealAfternoonSnack => 'Bữa xế chiều';

  @override
  String get nutritionLunchMain => 'Món mặn';

  @override
  String get nutritionLunchStirFry => 'Món xào';

  @override
  String get nutritionLunchSoup => 'Canh';

  @override
  String get nutritionLunchDessert => 'Tráng miệng';

  @override
  String get nutritionDayMonday => 'Thứ Hai';

  @override
  String get nutritionDayTuesday => 'Thứ Ba';

  @override
  String get nutritionDayWednesday => 'Thứ Tư';

  @override
  String get nutritionDayThursday => 'Thứ Năm';

  @override
  String get nutritionDayFriday => 'Thứ Sáu';

  @override
  String get nutritionDaySaturday => 'Thứ Bảy';

  @override
  String get nutritionDietStandard => 'Tiêu chuẩn';

  @override
  String get nutritionDietAllergyAdjusted => 'Điều chỉnh dị ứng';

  @override
  String get nutritionDietMedical => 'Chế độ y tế';

  @override
  String get nutritionDietCustom => 'Tùy chỉnh';

  @override
  String get nutritionDietaryAlertsTitle => 'Cảnh báo dị ứng của lớp';

  @override
  String nutritionDietaryAlertsCount(int count) {
    return '$count trẻ cần lưu ý';
  }

  @override
  String get nutritionDietaryAlertsNone => 'Không có học sinh nào khai báo dị ứng hoặc chế độ y tế đặc biệt.';

  @override
  String get nutritionBlockedAllergens => 'Dị nguyên cần tránh';

  @override
  String get nutritionMedicalReviewBadge => 'Cần lưu ý y tế';

  @override
  String get nutritionSeverityMild => 'Nhẹ';

  @override
  String get nutritionSeverityModerate => 'Trung bình';

  @override
  String get nutritionSeveritySevere => 'Nặng';

  @override
  String get nutritionStatusPublished => 'Đã công bố';

  @override
  String get nutritionStatusDraft => 'Bản nháp';

  @override
  String get nutritionStatusPendingApproval => 'Chờ duyệt';

  @override
  String get nutritionStatusArchived => 'Đã lưu trữ';

  @override
  String get nutritionServingTitle => 'Nhận suất ăn của lớp';

  @override
  String nutritionServingPlanned(int count) {
    return 'Dự kiến: $count suất';
  }

  @override
  String nutritionServingCooked(int count) {
    return 'Bếp đã nấu: $count suất';
  }

  @override
  String nutritionServingDelivered(int count) {
    return 'Bếp đã giao: $count suất';
  }

  @override
  String nutritionServingReceived(int count) {
    return 'Lớp đã nhận: $count suất';
  }

  @override
  String get nutritionServingWaitingKitchen => 'Bếp chưa giao suất ăn cho lớp hôm nay.';

  @override
  String get nutritionServingReadyConfirm => 'Bếp đã giao suất — chờ giáo viên xác nhận.';

  @override
  String get nutritionServingConfirmedBadge => 'Đã xác nhận nhận suất';

  @override
  String get nutritionServingConfirmAction => 'Xác nhận nhận suất';

  @override
  String get nutritionServingCountLabel => 'Số suất thực nhận';

  @override
  String nutritionServingCountInvalid(int max) {
    return 'Nhập số nguyên từ 0 đến $max suất bếp đã giao';
  }

  @override
  String get nutritionServingNoteLabel => 'Ghi chú (bắt buộc nếu lệch số suất)';

  @override
  String get nutritionServingNoteRequired => 'Vui lòng nhập lý do khi số suất nhận khác số bếp giao';

  @override
  String get nutritionServingConfirmSuccess => 'Đã xác nhận nhận suất ăn cho lớp.';

  @override
  String get nutritionServingTodayOnly => 'Chỉ xác nhận nhận suất cho ngày hôm nay.';

  @override
  String get parentHomeNotificationsTooltip => 'Thông báo';

  @override
  String parentHomeUnreadCount(int count) {
    return '$count thông báo chưa đọc';
  }

  @override
  String get parentHomeAttendanceTitle => 'Điểm danh hôm nay';

  @override
  String parentHomeCheckIn(String time) {
    return 'Giờ đến: $time';
  }

  @override
  String parentHomeCheckOut(String time) {
    return 'Giờ về: $time';
  }

  @override
  String get parentHomeAttendanceEmpty => 'Chưa có dữ liệu điểm danh hôm nay.';

  @override
  String get parentHomeCareTitle => 'Sổ chăm sóc hôm nay';

  @override
  String get parentHomeCareEmpty => 'Giáo viên chưa cập nhật sổ chăm sóc hôm nay.';

  @override
  String get parentHomeCareActivities => 'Hoạt động';

  @override
  String get parentHomeCareMeals => 'Bữa ăn';

  @override
  String get parentHomeCareSleep => 'Giấc ngủ';

  @override
  String get parentHomeCareHealth => 'Sức khỏe';

  @override
  String get parentHomeCarePrivateNote => 'Lưu ý riêng cho bé';

  @override
  String get parentHomeMenuTitle => 'Thực đơn hôm nay';

  @override
  String get parentHomeMenuEmpty => 'Chưa có thực đơn cho hôm nay.';

  @override
  String get parentHomeMenuBreakfast => 'Sáng';

  @override
  String get parentHomeMenuLunch => 'Trưa';

  @override
  String get parentHomeMenuSnack => 'Xế';

  @override
  String parentHomeMenuCalories(int kcal) {
    return '$kcal kcal';
  }

  @override
  String get parentHomeTuitionTitle => 'Học phí cần đóng';

  @override
  String get parentHomeTuitionAllPaid => 'Đã hoàn tất học phí';

  @override
  String get parentHomeTuitionEmpty => 'Chưa có hóa đơn học phí.';

  @override
  String parentHomeTuitionUnpaidCount(int count) {
    return '$count hóa đơn chưa hoàn tất';
  }

  @override
  String parentHomeTuitionNearestDue(String date) {
    return 'Hạn gần nhất: $date';
  }

  @override
  String get parentHomeAnnouncementsTitle => 'Thông báo lớp mới';

  @override
  String get parentHomeAnnouncementsEmpty => 'Chưa có thông báo lớp mới.';

  @override
  String get parentHomeQuickAccessTitle => 'Truy cập nhanh';

  @override
  String get parentHomeQuickLeave => 'Xin nghỉ';

  @override
  String get parentHomeQuickAttendance => 'Điểm danh';

  @override
  String get parentHomeQuickCare => 'Sổ chăm sóc';

  @override
  String get parentHomeQuickPickups => 'Đón trẻ';

  @override
  String get parentHomeQuickMenu => 'Thực đơn';

  @override
  String get parentHomeQuickTuition => 'Học phí';

  @override
  String get parentHomeQuickHealth => 'Sức khỏe';

  @override
  String get parentHomeQuickFeedback => 'Góp ý';

  @override
  String get parentHomeChatTooltip => 'Tin nhắn';

  @override
  String get parentHomeTodayTitle => 'Hôm nay của bé';

  @override
  String get parentHomeSeeDetail => 'Xem chi tiết';

  @override
  String get parentHomeArrivedLabel => 'Đến trường';

  @override
  String get parentHomeMealsShort => 'Ăn uống';

  @override
  String get parentHomeSleepShort => 'Giấc ngủ';

  @override
  String get parentHomeActivityShort => 'Hoạt động';

  @override
  String get parentHomeNotYetShort => 'Chưa ghi';

  @override
  String get parentHomeExploreBannerLine1 => 'Cùng bé khám phá';

  @override
  String get parentHomeExploreBannerLine2 => 'mỗi ngày tại Hoa Nắng';

  @override
  String get parentHomeUnverifiedBadge => 'Chưa xác minh';

  @override
  String get parentHomeUnverifiedAttendanceTitle => 'Chưa xác minh trạng thái điểm danh';

  @override
  String get parentHomeUnverifiedAttendanceBody => 'Không tải được điểm danh hôm nay — vui lòng thử lại';

  @override
  String get parentHomeUnverifiedCareBody => 'Không tải được nhật ký hôm nay — vui lòng thử lại';

  @override
  String get parentHomeLoadErrorBadge => 'Lỗi tải dữ liệu';

  @override
  String get parentHomeQuickProfile => 'Hồ sơ bé';

  @override
  String get parentHomeQuickHealthGrowth => 'Y tế & Cân đo';

  @override
  String get parentHomeQuickSchoolFeedback => 'Góp ý trường';

  @override
  String get personalProfileTitle => 'Hồ sơ cá nhân';

  @override
  String get personalProfileEditAction => 'Chỉnh sửa hồ sơ';

  @override
  String get personalProfileEditTitle => 'Cập nhật hồ sơ cá nhân';

  @override
  String get personalProfileSaveSuccess => 'Đã lưu cập nhật hồ sơ cá nhân.';

  @override
  String get personalProfileSectionBasic => 'Thông tin cá nhân';

  @override
  String get personalProfileSectionFamily => 'Gia đình & liên hệ khẩn cấp';

  @override
  String get personalProfileSectionWork => 'Công tác & hợp đồng';

  @override
  String get personalProfileSectionLegal => 'Giấy tờ pháp lý & bảo hiểm';

  @override
  String get personalProfileSectionBank => 'Tài khoản ngân hàng & lương';

  @override
  String get personalProfileSectionClasses => 'Lớp phụ trách';

  @override
  String get personalProfileSectionChildren => 'Con đang theo học';

  @override
  String get personalProfileFullName => 'Họ và tên';

  @override
  String get personalProfileGender => 'Giới tính';

  @override
  String get personalProfileGenderMale => 'Nam';

  @override
  String get personalProfileGenderFemale => 'Nữ';

  @override
  String get personalProfileGenderOther => 'Khác';

  @override
  String get personalProfileBirthDate => 'Ngày sinh';

  @override
  String get personalProfileAddress => 'Địa chỉ hiện tại';

  @override
  String get personalProfileHometown => 'Quê quán';

  @override
  String get personalProfileEthnicity => 'Dân tộc';

  @override
  String get personalProfileIdCard => 'Số CCCD / CMND';

  @override
  String get personalProfileIdCardDate => 'Ngày cấp CCCD';

  @override
  String get personalProfileIdCardPlace => 'Nơi cấp CCCD';

  @override
  String get personalProfileTaxCode => 'Mã số thuế';

  @override
  String get personalProfileSocialInsurance => 'Số sổ BHXH';

  @override
  String get personalProfileLegalReadOnlyNote =>
      'Thông tin pháp lý và bằng cấp do bộ phận Nhân sự quản lý, không tự chỉnh sửa tại đây.';

  @override
  String get personalProfileMaritalStatus => 'Tình trạng hôn nhân';

  @override
  String get personalProfileSpouseName => 'Họ tên vợ / chồng';

  @override
  String get personalProfileSpousePhone => 'SĐT vợ / chồng';

  @override
  String get personalProfileChildrenCount => 'Số con';

  @override
  String get personalProfileEmergencyName => 'Người liên hệ khẩn cấp';

  @override
  String get personalProfileEmergencyRelation => 'Mối quan hệ';

  @override
  String get personalProfileEmergencyPhone => 'SĐT liên hệ khẩn cấp';

  @override
  String get personalProfileFamilyNote => 'Ghi chú gia đình';

  @override
  String get personalProfileEmployeeCode => 'Mã nhân sự';

  @override
  String get personalProfilePosition => 'Chức danh';

  @override
  String get personalProfileDepartment => 'Phòng ban / Tổ';

  @override
  String get personalProfileCampus => 'Cơ sở';

  @override
  String get personalProfileContract => 'Hợp đồng';

  @override
  String get personalProfileQualification => 'Trình độ chuyên môn';

  @override
  String get personalProfileBankName => 'Ngân hàng';

  @override
  String get personalProfileBankAccount => 'Số tài khoản';

  @override
  String get personalProfileBankHolder => 'Chủ tài khoản';

  @override
  String get personalProfileBaseSalary => 'Lương cơ bản';

  @override
  String get personalProfileErrorFullName => 'Họ và tên phải từ 2 đến 120 ký tự.';

  @override
  String get personalProfileErrorPhone => 'Số điện thoại chưa đúng định dạng (8–20 ký tự).';

  @override
  String get personalProfileErrorEmail => 'Địa chỉ email chưa đúng định dạng.';

  @override
  String get personalProfileErrorBirthDate => 'Ngày sinh không hợp lệ hoặc nằm trong tương lai.';

  @override
  String get pickupsParentTitle => 'Đón trẻ';

  @override
  String get pickupsTeacherTitle => 'Bàn giao trả trẻ';

  @override
  String get pickupsCreateTitle => 'Đăng ký người đón';

  @override
  String get pickupsAuthorizedTitle => 'Người được phép đón';

  @override
  String get pickupsAuthorizedEmpty => 'Chưa có người được ủy quyền đón bé trong hồ sơ.';

  @override
  String get pickupsAuthorizedGuide =>
      'Để thêm hoặc chỉnh sửa người được phép đón bé, vui lòng gửi yêu cầu cập nhật hồ sơ tới nhà trường.';

  @override
  String get pickupsRequestChangePickers => 'Yêu cầu đổi danh sách đón';

  @override
  String get pickupsPickersLoadError => 'Không tải được danh sách người được phép đón';

  @override
  String get pickupsRecordsLoadError => 'Không tải được lịch đón trẻ';

  @override
  String get pickupsSectionUpcoming => 'Hôm nay / Sắp tới';

  @override
  String get pickupsSectionHistory => 'Lịch sử';

  @override
  String get pickupsUpcomingEmpty => 'Không có lịch đón đang chờ trong ngày đã chọn.';

  @override
  String get pickupsHistoryEmpty => 'Chưa có lịch sử bàn giao hoặc lịch đã hủy trong ngày đã chọn.';

  @override
  String get pickupsRegisterAction => 'Đăng ký người đón';

  @override
  String get pickupsTomorrow => 'Ngày mai';

  @override
  String get pickupsPickDate => 'Chọn ngày';

  @override
  String get pickupsDateLabel => 'Ngày đón';

  @override
  String get pickupsExpectedTimeLabel => 'Giờ dự kiến (không bắt buộc)';

  @override
  String get pickupsExpectedTimeHint => 'Chọn giờ dự kiến';

  @override
  String get pickupsClearTime => 'Xóa giờ';

  @override
  String get pickupsPickerLabel => 'Người đón';

  @override
  String get pickupsSelectPickerPrompt => 'Chọn người được ủy quyền đón bé';

  @override
  String get pickupsNoteLabel => 'Ghi chú cho giáo viên';

  @override
  String get pickupsNoteHint => 'Ví dụ: Đón tại cổng chính (tối đa 500 ký tự)';

  @override
  String get pickupsSubmitCreate => 'Gửi đăng ký đón';

  @override
  String get pickupsCreateSuccess => 'Đã đăng ký người đón trẻ thành công.';

  @override
  String get pickupsCancelAction => 'Hủy lịch đón';

  @override
  String get pickupsCancelTitle => 'Hủy lịch đón trẻ?';

  @override
  String get pickupsCancelMessage => 'Nhà trường sẽ nhận được thông báo hủy lịch đón này.';

  @override
  String get pickupsCancelReasonLabel => 'Lý do hủy lịch';

  @override
  String get pickupsCancelSuccess => 'Đã hủy lịch đón trẻ.';

  @override
  String get pickupsConfirmedBy => 'Người bàn giao';

  @override
  String get pickupsConfirmedAt => 'Thời gian bàn giao';

  @override
  String get pickupsCancellationReason => 'Lý do hủy';

  @override
  String get pickupsSummaryTotal => 'Sĩ số lớp';

  @override
  String get pickupsSummaryPresent => 'Có mặt';

  @override
  String get pickupsSummaryDeparted => 'Đã về';

  @override
  String get pickupsSummaryWaiting => 'Đang chờ';

  @override
  String get pickupsFilterWaiting => 'Đang chờ';

  @override
  String get pickupsFilterUnmarked => 'Chưa điểm danh';

  @override
  String get pickupsFilterDeparted => 'Đã về';

  @override
  String get pickupsFilterAbsent => 'Vắng';

  @override
  String pickupsUnmarkedNotice(int count) {
    return 'Có $count học sinh chưa điểm danh hôm nay — xem mục \"Chưa điểm danh\" để đối chiếu trước khi bàn giao.';
  }

  @override
  String get pickupsSearchHint => 'Tìm tên hoặc mã học sinh';

  @override
  String pickupsScheduledBadge(String name) {
    return 'Đã đặt lịch: $name';
  }

  @override
  String pickupsDepartedBy(String name) {
    return 'Người đón: $name';
  }

  @override
  String get pickupsHandoverAction => 'Bàn giao';

  @override
  String get pickupsHandoverSheetTitle => 'Xác nhận bàn giao trẻ';

  @override
  String get pickupsScheduledOptionLabel => 'Lịch phụ huynh đã đăng ký';

  @override
  String get pickupsOtherPickersLabel => 'Người đón trong hồ sơ bé';

  @override
  String get pickupsNoPickerOptions => 'Hồ sơ bé chưa có thông tin người đón.';

  @override
  String get pickupsVerifyIdentityLabel => 'Đã đối chiếu danh tính người đón';

  @override
  String get pickupsVerifyIdentityHelp => 'Bắt buộc xác nhận đã kiểm tra trực tiếp người đón trước khi bàn giao bé.';

  @override
  String get pickupsPhotoComparedLabel => 'Đã đối chiếu ảnh người đón';

  @override
  String get pickupsVehicleComparedLabel => 'Đã đối chiếu phương tiện / biển số';

  @override
  String pickupsVehicleInfo(String info) {
    return 'Phương tiện: $info';
  }

  @override
  String get pickupsRequiredByProfile => 'Bắt buộc theo hồ sơ người đón';

  @override
  String get pickupsConfirmHandoverButton => 'Xác nhận bàn giao';

  @override
  String get pickupsHandoverSuccess => 'Đã xác nhận bàn giao trẻ.';

  @override
  String get pickupsAbsentWarningBanner =>
      'Học sinh đang được điểm danh vắng hôm nay. Hãy kiểm tra kỹ trước khi bàn giao.';

  @override
  String get pickupsAbsentConfirmTitle => 'Học sinh đang điểm danh vắng';

  @override
  String pickupsAbsentConfirmMessage(String name) {
    return '$name đang được điểm danh vắng mặt hôm nay. Bạn có chắc chắn bé có đến lớp và muốn xác nhận bàn giao ngoại lệ không?';
  }

  @override
  String get pickupsAbsentConfirmAction => 'Xác nhận bàn giao ngoại lệ';

  @override
  String get pickupsUndoAction => 'Hoàn tác';

  @override
  String get pickupsUndoTitle => 'Hoàn tác bàn giao trẻ?';

  @override
  String get pickupsUndoMessage =>
      'Bắt buộc nhập lý do hoàn tác (ví dụ: bấm nhầm học sinh hoặc nhầm người đón). Phụ huynh sẽ nhận thông báo đính chính.';

  @override
  String get pickupsUndoReasonLabel => 'Lý do hoàn tác (bắt buộc)';

  @override
  String get pickupsUndoSuccess => 'Đã hoàn tác bàn giao trẻ.';

  @override
  String get pickupsUnknownOutcomeMessage =>
      'Chưa rõ kết quả bàn giao do lỗi kết nối. Vui lòng tải lại danh sách để kiểm tra trước khi thao tác lại.';

  @override
  String get pickupsReloadCheck => 'Tải lại kiểm tra';

  @override
  String get pickupsRosterEmpty => 'Không có học sinh nào trong mục này.';

  @override
  String get pickupsNoChildSelected => 'Chưa có thông tin bé để xem lịch đón.';

  @override
  String get pickupsNoClassAssigned => 'Bạn chưa được phân công lớp nào.';

  @override
  String get pickupsErrorPickerRequired => 'Vui lòng chọn người được phép đón trẻ.';

  @override
  String get pickupsErrorPastDate => 'Chỉ có thể đăng ký lịch đón từ hôm nay trở đi.';

  @override
  String get pickupsErrorInvalidTime => 'Giờ dự kiến phải có định dạng HH:mm.';

  @override
  String get pickupsErrorNoteTooLong => 'Ghi chú tối đa 500 ký tự.';

  @override
  String get pickupsErrorIdentityRequired => 'Vui lòng tích xác nhận đã đối chiếu danh tính người đón.';

  @override
  String get pickupsErrorUndoReasonRequired => 'Vui lòng nhập lý do hoàn tác bàn giao.';

  @override
  String get pickupsPickerPhotoLabel => 'Ảnh người đón đã đăng ký';

  @override
  String get pickupsPickerNoPhoto => 'Chưa có ảnh đăng ký — đối chiếu giấy tờ tùy thân.';

  @override
  String get pickupsPickerPhotoFailed => 'Không tải được ảnh — vui lòng đối chiếu giấy tờ tùy thân.';

  @override
  String get pickupsConflictReloaded =>
      'Trạng thái bàn giao đã thay đổi trên thiết bị khác. Danh sách vừa được tải lại.';

  @override
  String get pickupsUpcomingSection => 'Lịch đón sắp tới (hôm nay & ngày mai)';

  @override
  String get pickupsOtpTitle => 'Đón hộ qua mã OTP';

  @override
  String get pickupsOtpSubtitle => 'Gửi mã OTP 6 số tới phụ huynh để xác minh người đón chưa có trong danh sách.';

  @override
  String get pickupsOtpPickerName => 'Họ tên người đón hộ';

  @override
  String get pickupsOtpPickerPhone => 'Số điện thoại người đón hộ';

  @override
  String get pickupsOtpRelationship => 'Quan hệ với bé';

  @override
  String get pickupsOtpIdLast4 => '4 số cuối CCCD (không bắt buộc)';

  @override
  String get pickupsOtpSendAction => 'Gửi mã OTP tới phụ huynh';

  @override
  String pickupsOtpSentHint(String last4, String expiry) {
    return 'Đã gửi mã OTP tới phụ huynh (SĐT đuôi $last4, hiệu lực tới $expiry). Nhập 6 số phụ huynh cung cấp.';
  }

  @override
  String get pickupsOtpCodeLabel => 'Mã OTP 6 chữ số';

  @override
  String get pickupsOtpVerifyAction => 'Xác minh OTP';

  @override
  String get pickupsOtpVerifiedSuccess => 'Đã xác minh OTP đón hộ. Chọn học sinh để hoàn tất bàn giao.';

  @override
  String get pickupsOtpErrorName => 'Vui lòng nhập họ tên người đón hộ hợp lệ.';

  @override
  String get pickupsOtpErrorPhone => 'Số điện thoại người đón hộ chưa hợp lệ (8–20 ký tự).';

  @override
  String get pickupsOtpErrorIdLast4 => '4 số cuối CCCD phải gồm đúng 4 chữ số.';

  @override
  String get pickupsOtpErrorCode => 'Mã OTP phải gồm đúng 6 chữ số.';

  @override
  String get pickupsOtpChangeStudent => 'Đổi học sinh';

  @override
  String get pickupsOtpSearchEmpty => 'Không tìm thấy học sinh phù hợp.';

  @override
  String get pickupsOtpLoadMore => 'Tải thêm học sinh';

  @override
  String pickupsOtpCountdown(String remaining) {
    return 'Còn hiệu lực: $remaining';
  }

  @override
  String get pickupsOtpExpired => 'Mã OTP đã hết hạn. Vui lòng quay lại để gửi mã mới.';

  @override
  String get pickupsOtpHandoverSeparationNotice =>
      'Lưu ý: Xác minh OTP chỉ tạo lịch đón hộ (Đã đăng ký). Sau khi xác minh, giáo viên vẫn cần xác nhận bàn giao trẻ trên danh sách lớp.';

  @override
  String get pickupsOtpUnknownOutcome =>
      'Chưa rõ kết quả gửi/xác minh OTP do lỗi kết nối. Hãy kiểm tra với phụ huynh hoặc tải lại danh sách lớp trước khi gửi lại.';

  @override
  String get profileReqTitle => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get profileReqCreateTitle => 'Gửi yêu cầu cập nhật';

  @override
  String get profileReqNewButton => 'Tạo yêu cầu';

  @override
  String get profileReqEmptyTitle => 'Chưa có yêu cầu nào';

  @override
  String get profileReqEmptyMessage =>
      'Khi cần cập nhật địa chỉ, dị ứng, liên hệ khẩn cấp hoặc người đón, bạn có thể gửi yêu cầu để nhà trường duyệt.';

  @override
  String get profileReqChangesHeader => 'Thông tin đề nghị thay đổi';

  @override
  String get profileReqReviewNote => 'Phản hồi nhà trường';

  @override
  String get profileReqPrefillWarning => 'Không tải được hồ sơ hiện tại. Bạn vẫn có thể nhập thông tin cần cập nhật.';

  @override
  String get profileReqFormIntro => 'Chỉ các mục bạn chỉnh sửa mới được gửi tới nhà trường phê duyệt.';

  @override
  String get profileReqAddress => 'Địa chỉ';

  @override
  String get profileReqBloodType => 'Nhóm máu';

  @override
  String get profileReqBloodTypeUnset => 'Chưa xác định';

  @override
  String get profileReqAllergies => 'Danh sách dị ứng';

  @override
  String get profileReqAllergiesHint => 'Nhập các dị nguyên, ngăn cách bằng dấu phẩy (vd: Tôm, Sữa bò)';

  @override
  String get profileReqDisease => 'Bệnh nền / lưu ý y tế';

  @override
  String get profileReqDiseaseHint => 'Mô tả ngắn nếu có bệnh nền cần nhà trường lưu ý';

  @override
  String get profileReqEmergencySection => 'Liên hệ khẩn cấp';

  @override
  String get profileReqEmergencyName => 'Họ tên người liên hệ';

  @override
  String get profileReqEmergencyPhone => 'Số điện thoại khẩn cấp';

  @override
  String get profileReqPickersSection => 'Người được phép đón';

  @override
  String get profileReqAddPicker => 'Thêm người đón';

  @override
  String get profileReqRemovePicker => 'Xóa người đón';

  @override
  String get profileReqPickerName => 'Họ tên người đón';

  @override
  String get profileReqPickerPhone => 'Số điện thoại';

  @override
  String get profileReqPickerRelation => 'Quan hệ (Bố, Mẹ, Ông, Bà…)';

  @override
  String get profileReqSubmit => 'Gửi yêu cầu duyệt';

  @override
  String get profileReqSubmitSuccess => 'Đã gửi yêu cầu cập nhật hồ sơ. Nhà trường sẽ phê duyệt trước khi áp dụng.';

  @override
  String get profileReqNoChangesError => 'Bạn chưa thay đổi thông tin nào so với hồ sơ hiện tại.';

  @override
  String get profileReqInvalidPickerError => 'Mỗi người được phép đón cần có họ tên hợp lệ (tối đa 10 người).';

  @override
  String get profileReqFieldFullName => 'Họ và tên';

  @override
  String get profileReqFieldBirthDate => 'Ngày sinh';

  @override
  String get profileReqFieldGender => 'Giới tính';

  @override
  String get profileReqFieldAddress => 'Địa chỉ';

  @override
  String get profileReqFieldNationality => 'Quốc tịch';

  @override
  String get profileReqFieldEthnicity => 'Dân tộc';

  @override
  String get profileReqFieldBirthPlace => 'Nơi sinh';

  @override
  String get profileReqFieldHealthInsuranceCode => 'Mã BHYT';

  @override
  String get profileReqFieldBloodType => 'Nhóm máu';

  @override
  String get profileReqFieldAllergies => 'Dị ứng';

  @override
  String get profileReqFieldDisease => 'Bệnh nền';

  @override
  String get profileReqFieldEmergencyContact => 'Liên hệ khẩn cấp';

  @override
  String get profileReqFieldAuthorizedPickers => 'Người được phép đón';

  @override
  String get profileReqPickerVehicleType => 'Loại phương tiện';

  @override
  String get profileReqPickerVehiclePlate => 'Biển số xe';

  @override
  String get settingsRoleParent => 'Phụ huynh';

  @override
  String get settingsRoleTeacher => 'Giáo viên';

  @override
  String get settingsUsernameLabel => 'Tên đăng nhập';

  @override
  String get settingsPhoneLabel => 'Số điện thoại';

  @override
  String get settingsEmailLabel => 'Email';

  @override
  String get settingsSchoolLabel => 'Trường';

  @override
  String get settingsSectionParent => 'Tiện ích phụ huynh';

  @override
  String get settingsSectionTeacher => 'Công việc giáo viên';

  @override
  String get settingsSectionPreferences => 'Cài đặt ứng dụng';

  @override
  String get settingsSectionSecuritySupport => 'Bảo mật & hỗ trợ';

  @override
  String get settingsPersonalProfile => 'Hồ sơ cá nhân';

  @override
  String get settingsChildProfile => 'Hồ sơ bé';

  @override
  String get settingsChildHealth => 'Sức khỏe';

  @override
  String get settingsProfileRequests => 'Yêu cầu cập nhật hồ sơ';

  @override
  String get settingsFeedback => 'Góp ý nhà trường';

  @override
  String get settingsTuition => 'Học phí';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsClassAnnouncements => 'Thông báo lớp';

  @override
  String get settingsTimekeeping => 'Chấm công';

  @override
  String get settingsSchedule => 'Lịch làm việc';

  @override
  String get settingsTimesheets => 'Bảng công cần xác nhận';

  @override
  String get settingsPayroll => 'Phiếu lương';

  @override
  String get settingsStaffLeave => 'Đơn nghỉ cá nhân';

  @override
  String get settingsInternalNotices => 'Thông báo nội bộ';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get settingsThemeSystem => 'Theo hệ thống';

  @override
  String get settingsThemeLight => 'Sáng';

  @override
  String get settingsThemeDark => 'Tối';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsHaptics => 'Rung phản hồi';

  @override
  String get settingsHapticsSubtitle => 'Rung nhẹ khi xác nhận thao tác';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsSupport => 'Hỗ trợ & liên hệ nhà trường';

  @override
  String get settingsSupportMessage =>
      'Vui lòng liên hệ trực tiếp văn phòng hoặc ban quản lý nhà trường khi cần hỗ trợ tài khoản, hồ sơ học sinh hoặc học phí.';

  @override
  String settingsSupportSchool(String name, String code) {
    return 'Đơn vị: $name ($code)';
  }

  @override
  String settingsAppVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get settingsPrivacyIntro =>
      'Ứng dụng chỉ hiển thị dữ liệu thuộc phạm vi tài khoản và trường của bạn do hệ thống nhà trường quản lý.';

  @override
  String get settingsPrivacyStorageTitle => 'Dữ liệu lưu trên thiết bị';

  @override
  String get settingsPrivacyStorageBody =>
      'Thiết bị chỉ lưu phiên đăng nhập trong kho bảo mật của hệ điều hành và các tùy chọn hiển thị (giao diện, ngôn ngữ, rung phản hồi).';

  @override
  String get settingsPrivacyNoCacheTitle => 'Dữ liệu nhạy cảm không lưu xuống đĩa';

  @override
  String get settingsPrivacyNoCacheBody =>
      'Hồ sơ học sinh, thông tin sức khỏe, tin nhắn trao đổi và dữ liệu học phí không được lưu trữ lâu dài trên máy và sẽ được xóa khỏi bộ nhớ khi bạn đăng xuất.';

  @override
  String get settingsPrivacyAccessTitle => 'Kiểm soát quyền truy cập';

  @override
  String get settingsPrivacyAccessBody =>
      'Mọi yêu cầu dữ liệu đều được máy chủ nhà trường xác thực theo vai trò và phạm vi học sinh/lớp được phân công. Ứng dụng không thu thập dữ liệu quảng cáo và không thực hiện thanh toán trực tuyến.';

  @override
  String get settingsPrivacyContactTitle => 'Yêu cầu chỉnh sửa hoặc hỗ trợ';

  @override
  String get settingsPrivacyContactBody =>
      'Khi cần cập nhật quyền truy cập, cấp lại mật khẩu hoặc xóa tài khoản, vui lòng liên hệ trực tiếp văn phòng nhà trường.';

  @override
  String get settingsPrivacyDeletionTitle => 'Quyền dữ liệu & xóa tài khoản';

  @override
  String get settingsPrivacyDeletionBody =>
      'Tài khoản người lớn (phụ huynh, giáo viên, nhân sự) do nhà trường cấp có thể yêu cầu khóa hoặc xóa qua văn phòng nhà trường hoặc đường dẫn xóa tài khoản chính thức. Hồ sơ học sinh, điểm danh và sức khỏe do nhà trường quản lý theo quy định lưu trữ giáo dục và không tự động bị xóa khi khóa tài khoản phụ huynh.';

  @override
  String get settingsOfficialLinksTitle => 'Liên kết chính thức của nhà trường';

  @override
  String get settingsOfficialLinksNotConfigured =>
      'Các đường dẫn web công khai (Chính sách quyền riêng tư, Điều khoản, Hỗ trợ, Yêu cầu xóa tài khoản) chưa được cấu hình trong bản dựng này. Vui lòng liên hệ văn phòng nhà trường khi cần bản đầy đủ.';

  @override
  String get settingsLinkPrivacyPolicy => 'Chính sách quyền riêng tư (Web)';

  @override
  String get settingsLinkTerms => 'Điều khoản sử dụng (Web)';

  @override
  String get settingsLinkSupport => 'Trung tâm hỗ trợ (Web)';

  @override
  String get settingsLinkAccountDeletion => 'Yêu cầu xóa tài khoản (Web)';

  @override
  String get settingsTerms => 'Điều khoản sử dụng';

  @override
  String get settingsTermsIntro =>
      'Quy định sử dụng cổng thông tin Hoa Nắng School dành cho phụ huynh và nhân sự nhà trường.';

  @override
  String get settingsTermsAccountsTitle => 'Tài khoản do nhà trường cấp';

  @override
  String get settingsTermsAccountsBody =>
      'Mỗi tài khoản gắn với một vai trò và phạm vi học sinh/lớp cụ thể do nhà trường phân công. Vui lòng giữ bí mật mật khẩu và không chia sẻ tài khoản cho người khác.';

  @override
  String get settingsTermsMessagingTitle => 'Chuẩn mực trao đổi nội bộ';

  @override
  String get settingsTermsMessagingBody =>
      'Tính năng nhắn tin chỉ kết nối phụ huynh đã xác minh và giáo viên chủ nhiệm liên quan đến học sinh. Hãy trao đổi lịch sự, tôn trọng; khi phát hiện nội dung không phù hợp, bạn có thể lưu trữ cuộc trò chuyện và phản ánh trực tiếp với Ban Giám hiệu hoặc văn phòng nhà trường.';

  @override
  String get settingsTermsHealthDisclaimerTitle => 'Miễn trừ y tế đối với hồ sơ sức khỏe';

  @override
  String get settingsTermsHealthDisclaimerBody =>
      'Thông tin sức khỏe, dị ứng, cân đo và sổ chăm sóc hằng ngày chỉ phục vụ theo dõi sinh hoạt tại trường, KHÔNG phải chẩn đoán hay tư vấn y khoa. Khi trẻ có dấu hiệu bất thường về sức khỏe, vui lòng tham vấn bác sĩ hoặc cơ sở y tế có chuyên môn.';

  @override
  String get settingsTermsSupportTitle => 'Hỗ trợ & liên hệ';

  @override
  String get settingsTermsSupportBody =>
      'Mọi yêu cầu hỗ trợ kỹ thuật, điều chỉnh hồ sơ, khiếu nại nội dung hoặc yêu cầu quyền dữ liệu được tiếp nhận trực tiếp tại văn phòng nhà trường.';

  @override
  String get settingsMenuYourShortcuts => 'Lối tắt của bạn';

  @override
  String get settingsMenuAllShortcuts => 'Tất cả lối tắt';

  @override
  String settingsMenuSearchResults(int count) {
    return 'Kết quả tìm kiếm ($count)';
  }

  @override
  String settingsMenuSearchEmpty(String query) {
    return 'Không tìm thấy mục phù hợp với \"$query\".';
  }

  @override
  String settingsMenuSeeMore(int count) {
    return 'Xem thêm ($count)';
  }

  @override
  String get settingsMenuQuickSettings => 'Cài đặt nhanh';

  @override
  String get settingsMenuSearchOpen => 'Tìm trong Menu';

  @override
  String get settingsMenuSearchClose => 'Đóng tìm kiếm';

  @override
  String get settingsMenuSearchHint => 'Tìm chức năng, mục quản lý...';

  @override
  String get settingsMenuClearQuery => 'Xóa từ khóa';

  @override
  String get settingsViewPersonalProfile => 'Xem hồ sơ cá nhân';

  @override
  String get menuGroupDaily => 'Hằng ngày';

  @override
  String get menuGroupAttendance => 'Chuyên cần';

  @override
  String get menuGroupNutrition => 'Dinh dưỡng';

  @override
  String get menuGroupMyClass => 'Lớp tôi';

  @override
  String get menuGroupClassroom => 'Lớp học';

  @override
  String get menuGroupClassAllergies => 'Dị ứng lớp';

  @override
  String get menuGroupOperations => 'Điều hành';

  @override
  String get menuGroupQuickAction => 'Xử lý nhanh';

  @override
  String get menuGroupSchool => 'Trường học';

  @override
  String get menuGroupAnalytics => 'Thống kê';

  @override
  String get menuGroupAccounting => 'Kế toán';

  @override
  String get menuGroupTuition => 'Thu học phí';

  @override
  String get menuGroupExpenses => 'Chi phí';

  @override
  String get menuGroupReconciliation => 'Đối soát';

  @override
  String get menuGroupServings => 'Suất ăn';

  @override
  String get menuGroupFoodSamples => 'Lưu mẫu';

  @override
  String get menuGroupTasks => 'Công việc';

  @override
  String get menuGroupRecords => 'Hồ sơ';

  @override
  String get menuGroupClassShifts => 'Lớp & Ca';

  @override
  String get menuGroupSchoolWide => 'Toàn trường';

  @override
  String get menuGroupInternal => 'Nội bộ';

  @override
  String get menuGroupOverview => 'Tổng quan';

  @override
  String get menuGroupVerification => 'Xác thực';

  @override
  String get menuGroupGateLog => 'Sổ cổng';

  @override
  String get menuGroupSecurity => 'An ninh';

  @override
  String get menuGroupChildRecord => 'Hồ sơ của bé';

  @override
  String get menuGroupHealthTracking => 'Theo dõi y tế';

  @override
  String get menuGroupAdmin => 'Hành chính';

  @override
  String get menuGroupSchoolContact => 'Trao đổi trường';

  @override
  String get menuGroupFinance => 'Tài chính';

  @override
  String get menuGroupUpdates => 'Cập nhật mới';

  @override
  String get menuGroupClassNews => 'Bản tin lớp';

  @override
  String get menuGroupBoarding => 'Bán trú';

  @override
  String get menuGroupTimekeeping => 'Chấm công & Bù công';

  @override
  String get menuGroupSchedule => 'Lịch phân công';

  @override
  String get menuGroupTimesheets => 'Đối chiếu công';

  @override
  String get menuGroupMyPayroll => 'Lương của tôi';

  @override
  String get menuGroupPersonalLeave => 'Nghỉ phép cá nhân';

  @override
  String get menuGroupSchoolNews => 'Bản tin trường';

  @override
  String get menuGroupInternalWork => 'Công việc nội bộ';

  @override
  String get menuGroupClassComms => 'Truyền thông lớp';

  @override
  String get menuGroupInbox => 'Trung tâm tin';

  @override
  String get menuGroupStudentsClass => 'Học sinh & Lớp học';

  @override
  String get menuShortcutStudents => 'Học sinh';

  @override
  String get menuShortcutExpensesPayroll => 'Chi & Lương';

  @override
  String get menuShortcutKitchenToday => 'Bếp hôm nay';

  @override
  String get menuShortcutKitchenSafety => 'Kho & ATTP';

  @override
  String get menuShortcutPayrollNotices => 'Lương & Tin';

  @override
  String get menuShortcutVisitorsGoods => 'Khách & Hàng';

  @override
  String get menuShortcutIncidentsShifts => 'Sự cố & Ca';

  @override
  String get menuShortcutMonthlyAttendance => 'Điểm danh tháng';

  @override
  String get menuShortcutMenuNutrition => 'Thực đơn & Dinh dưỡng';

  @override
  String get menuShortcutAssignDeptTasks => 'Giao việc các bộ phận';

  @override
  String get menuShortcutPrincipalTasks => 'Nhiệm vụ Ban Giám hiệu';

  @override
  String get menuShortcutClassAttendance => 'Điểm danh lớp';

  @override
  String get menuShortcutStudentPickups => 'Đón trả trẻ';

  @override
  String get menuShortcutClassMenuAllergies => 'Thực đơn & Dị ứng lớp';

  @override
  String get menuShortcutStudentLeaves => 'Đơn xin nghỉ học sinh';

  @override
  String get payrollTitle => 'Phiếu lương của tôi';

  @override
  String payrollPeriodLabel(int month, int year) {
    return 'Tháng $month/$year';
  }

  @override
  String get payrollEmptyTitle => 'Chưa có phiếu lương';

  @override
  String get payrollEmptyMessage => 'Chưa có phiếu lương đã xác nhận cho kỳ này.';

  @override
  String get payrollNetSalary => 'Thực lĩnh';

  @override
  String get payrollBaseSalary => 'Lương cơ bản';

  @override
  String get payrollWorkDays => 'Ngày công';

  @override
  String payrollWorkDaysValue(String actual, String standard) {
    return '$actual / $standard ngày';
  }

  @override
  String get payrollOvertimePay => 'Tiền làm thêm giờ';

  @override
  String get payrollAllowancesSection => 'Phụ cấp';

  @override
  String get payrollAllowancePosition => 'Phụ cấp chức vụ';

  @override
  String get payrollAllowanceLunch => 'Phụ cấp ăn trưa';

  @override
  String get payrollAllowanceOther => 'Phụ cấp khác';

  @override
  String get payrollAllowanceTotal => 'Tổng phụ cấp';

  @override
  String get payrollDeductionsSection => 'Khấu trừ';

  @override
  String get payrollDeductionInsurance => 'Bảo hiểm';

  @override
  String get payrollDeductionAdvance => 'Tạm ứng';

  @override
  String get payrollDeductionOther => 'Khấu trừ khác';

  @override
  String get payrollDeductionTotal => 'Tổng khấu trừ';

  @override
  String get payrollDetailsSection => 'Thông tin chi trả';

  @override
  String get payrollPaymentMethod => 'Hình thức chi trả';

  @override
  String get payrollMethodCash => 'Tiền mặt';

  @override
  String get payrollMethodBank => 'Chuyển khoản';

  @override
  String get payrollPaymentRef => 'Mã chứng từ';

  @override
  String get payrollPaidAt => 'Ngày chi trả';

  @override
  String get payrollStatusPaid => 'Đã chi trả';

  @override
  String get payrollStatusConfirmed => 'Đã xác nhận';

  @override
  String get payrollStatusReviewed => 'Đã đối soát';

  @override
  String get payrollStatusDraft => 'Bản nháp';

  @override
  String get payrollPrivacyNote =>
      'Thông tin lương chỉ hiển thị trong phiên làm việc và không lưu xuống bộ nhớ thiết bị.';

  @override
  String get staffLeaveTitle => 'Đơn nghỉ phép của tôi';

  @override
  String get staffLeaveCreateTitle => 'Tạo đơn nghỉ phép';

  @override
  String get staffLeaveNewButton => 'Xin nghỉ phép';

  @override
  String get staffLeaveEmptyTitle => 'Chưa có đơn nghỉ phép';

  @override
  String get staffLeaveEmptyMessage => 'Bạn chưa gửi đơn xin nghỉ phép nào.';

  @override
  String get staffLeaveTypeLabel => 'Loại nghỉ phép';

  @override
  String get staffLeaveTypeAnnual => 'Phép năm';

  @override
  String get staffLeaveTypeSick => 'Nghỉ ốm';

  @override
  String get staffLeaveTypeMaternity => 'Thai sản';

  @override
  String get staffLeaveTypePersonal => 'Việc riêng';

  @override
  String get staffLeaveTypeUnpaid => 'Nghỉ không lương';

  @override
  String get staffLeaveTypeCompensatory => 'Nghỉ bù';

  @override
  String get staffLeaveStartDate => 'Từ ngày';

  @override
  String get staffLeaveEndDate => 'Đến ngày';

  @override
  String staffLeaveDaysCount(String days) {
    return '$days ngày công';
  }

  @override
  String get staffLeaveReason => 'Lý do nghỉ phép';

  @override
  String get staffLeaveReasonHint => 'Nhập lý do cụ thể (5–500 ký tự)';

  @override
  String get staffLeaveReasonLengthError => 'Lý do phải từ 5 đến 500 ký tự.';

  @override
  String get staffLeaveDateOrderError => 'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu.';

  @override
  String get staffLeaveNoEmployeeError => 'Không tìm thấy hồ sơ nhân sự liên kết. Vui lòng thử lại hoặc liên hệ HR.';

  @override
  String get staffLeaveSubmit => 'Gửi đơn nghỉ phép';

  @override
  String get staffLeaveSubmitSuccess => 'Đã gửi đơn xin nghỉ phép chờ phê duyệt.';

  @override
  String get staffLeaveRejectionReason => 'Lý do từ chối';

  @override
  String get staffLeaveApprovedBy => 'Người duyệt';

  @override
  String get timekeepingTitle => 'Chấm công của tôi';

  @override
  String get timekeepingRecordsTab => 'Lịch sử công';

  @override
  String get timekeepingCorrectionsTab => 'Điều chỉnh';

  @override
  String get timekeepingEmptyRecords => 'Chưa có dữ liệu chấm công gần đây.';

  @override
  String get timekeepingEmptyCorrections => 'Chưa có phiếu điều chỉnh chấm công nào.';

  @override
  String get timekeepingCheckIn => 'Giờ vào';

  @override
  String get timekeepingCheckOut => 'Giờ ra';

  @override
  String timekeepingWorkdayValue(String days) {
    return '$days công';
  }

  @override
  String get timekeepingFinalized => 'Đã chốt';

  @override
  String get timekeepingIncomplete => 'Thiếu lượt';

  @override
  String timekeepingLateMinutes(int minutes) {
    return 'Muộn $minutes phút';
  }

  @override
  String timekeepingEarlyMinutes(int minutes) {
    return 'Về sớm $minutes phút';
  }

  @override
  String timekeepingOvertimeMinutes(int minutes) {
    return 'Tăng ca $minutes phút';
  }

  @override
  String get timekeepingAddCorrection => 'Gửi điều chỉnh công';

  @override
  String get timekeepingCorrectionTitle => 'Đề nghị chấm công bù';

  @override
  String get timekeepingCorrectionDate => 'Ngày công';

  @override
  String get timekeepingCorrectionType => 'Loại điều chỉnh';

  @override
  String get timekeepingMissingCheckIn => 'Quên chấm vào';

  @override
  String get timekeepingMissingCheckOut => 'Quên chấm ra';

  @override
  String get timekeepingRequestedTime => 'Giờ đề nghị';

  @override
  String get timekeepingCorrectionReason => 'Lý do điều chỉnh';

  @override
  String get timekeepingCorrectionReasonHint => 'Nêu rõ lý do quên chấm công hoặc sự cố thiết bị';

  @override
  String get timekeepingCorrectionSubmitted => 'Đã gửi phiếu điều chỉnh công chờ phê duyệt.';

  @override
  String get timekeepingStatusDraft => 'Bản nháp';

  @override
  String get timekeepingStatusExpired => 'Hết hạn';

  @override
  String get timekeepingStatusRevoked => 'Đã thu hồi';

  @override
  String get timekeepingScheduleTitle => 'Lịch phân công';

  @override
  String get timekeepingScheduleEmpty => 'Không có phân công nào trong ngày này.';

  @override
  String get timekeepingClassroomsSection => 'Lớp phụ trách';

  @override
  String get timekeepingShiftsSection => 'Ca làm việc';

  @override
  String get timekeepingReplacementsSection => 'Phân công dạy thay / thay ca';

  @override
  String get timekeepingDutiesSection => 'Nhiệm vụ trực';

  @override
  String get timekeepingCoveringBadge => 'Dạy thay';

  @override
  String get timekeepingDayOffBadge => 'Ngày nghỉ lớp';

  @override
  String get timekeepingQuotaSufficient => 'Đủ nhân sự';

  @override
  String get timekeepingQuotaShortage => 'Thiếu nhân sự';

  @override
  String get timekeepingQuotaSurplus => 'Dư nhân sự';

  @override
  String timekeepingReplacingLabel(String name) {
    return 'Thay cho $name';
  }

  @override
  String get timekeepingTimesheetsTitle => 'Bảng công tháng';

  @override
  String get timekeepingTimesheetsEmpty => 'Chưa có bảng công nào được gửi xác nhận.';

  @override
  String timekeepingTimesheetPeriod(String period) {
    return 'Kỳ công $period';
  }

  @override
  String timekeepingTimesheetTotalDays(String days) {
    return 'Tổng cộng: $days công';
  }

  @override
  String timekeepingTimesheetRevision(int revision) {
    return 'Lần gửi #$revision';
  }

  @override
  String get timekeepingTimesheetDisputed => 'Có phản hồi';

  @override
  String get timekeepingTimesheetConfirmed => 'Đã xác nhận';

  @override
  String get timekeepingTimesheetConfirmAction => 'Xác nhận đúng';

  @override
  String get timekeepingTimesheetDisputeAction => 'Phản hồi sai lệch';

  @override
  String get timekeepingTimesheetConfirmTitle => 'Xác nhận bảng công?';

  @override
  String timekeepingTimesheetConfirmMessage(String period) {
    return 'Bạn xác nhận số ngày công của kỳ $period là chính xác?';
  }

  @override
  String get timekeepingTimesheetDisputeTitle => 'Phản hồi bảng công';

  @override
  String get timekeepingTimesheetDisputeLabel => 'Nội dung cần HR kiểm tra';

  @override
  String get timekeepingTimesheetDisputeConfirmTitle => 'Gửi phản hồi tới HR?';

  @override
  String timekeepingTimesheetDisputeConfirmMessage(String period) {
    return 'Phản hồi của bạn sẽ được chuyển cho bộ phận nhân sự rà soát lại bảng công kỳ $period.';
  }

  @override
  String get timekeepingTimesheetResponded => 'Đã ghi nhận phản hồi bảng công.';

  @override
  String timekeepingTimesheetShowDays(int count) {
    return 'Xem chi tiết $count ngày';
  }

  @override
  String get timekeepingTimesheetYourNote => 'Phản hồi của bạn';

  @override
  String get timekeepingNoticesTitle => 'Thông báo nội bộ';

  @override
  String get timekeepingNoticesEmpty => 'Chưa có thông báo nội bộ nào.';

  @override
  String get timekeepingNoticeCategoryShift => 'Ca làm';

  @override
  String get timekeepingNoticeCategoryMeeting => 'Họp';

  @override
  String get timekeepingNoticeCategoryGeneral => 'Chung';

  @override
  String get timekeepingNoticeCategoryDirective => 'Chỉ đạo';

  @override
  String get timekeepingNoticePriorityUrgent => 'Khẩn';

  @override
  String get timekeepingNoticePriorityHigh => 'Quan trọng';

  @override
  String get timekeepingNoticeLocation => 'Địa điểm';

  @override
  String get timekeepingNoticeEventTime => 'Thời gian';

  @override
  String get timekeepingLoadMore => 'Tải thêm';

  @override
  String get studentsSwitchChild => 'Chọn bé';

  @override
  String get studentsNoChildren => 'Tài khoản chưa được liên kết với học sinh nào. Vui lòng liên hệ nhà trường.';

  @override
  String get studentsLoadChildrenError => 'Không tải được danh sách con';

  @override
  String get teacherHomeTitle => 'Hôm nay';

  @override
  String get teacherHomeNotificationsTooltip => 'Thông báo';

  @override
  String teacherHomeNotificationsUnread(int count) {
    return 'Thông báo ($count chưa đọc)';
  }

  @override
  String get teacherHomeQuickActionsTitle => 'Truy cập nhanh';

  @override
  String get teacherHomeQuickAttendance => 'Điểm danh';

  @override
  String get teacherHomeQuickCare => 'Sổ chăm sóc';

  @override
  String get teacherHomeQuickPickups => 'Đón trả';

  @override
  String get teacherHomeQuickAnnouncement => 'Thông báo lớp';

  @override
  String get teacherHomeQuickMenu => 'Thực đơn';

  @override
  String get teacherHomeQuickTimekeeping => 'Chấm công';

  @override
  String get teacherHomeClassOverviewTitle => 'Tổng quan lớp';

  @override
  String get teacherHomeOpenAttendance => 'Điểm danh';

  @override
  String teacherHomeTotalStudents(int count) {
    return 'Sĩ số: $count';
  }

  @override
  String teacherHomeNotRecordedCount(int count) {
    return 'Chưa điểm danh: $count';
  }

  @override
  String get teacherHomePickupTitle => 'Đón trả hôm nay';

  @override
  String get teacherHomePickupDeparted => 'Đã về';

  @override
  String get teacherHomePickupWaiting => 'Đang chờ đón';

  @override
  String teacherHomePickupPresentSummary(int present, int total) {
    return 'Có mặt hôm nay: $present/$total học sinh';
  }

  @override
  String get teacherHomePendingLeavesTitle => 'Đơn xin nghỉ chờ duyệt';

  @override
  String teacherHomePendingLeavesCount(int count) {
    return '$count đơn chờ duyệt (chỉ xem)';
  }

  @override
  String get teacherHomeNoPendingLeaves => 'Không có đơn xin nghỉ chờ duyệt cho lớp này.';

  @override
  String get teacherHomeDietaryAlertsTitle => 'Cảnh báo dị ứng lớp';

  @override
  String get teacherHomeOpenMenu => 'Xem thực đơn';

  @override
  String teacherHomeDietaryAlertsCount(int count) {
    return '$count học sinh cần lưu ý dị ứng / y tế';
  }

  @override
  String get teacherHomeNoDietaryAlerts => 'Không có cảnh báo dị ứng trong lớp.';

  @override
  String get teacherHomeTasksTitle => 'Việc cần làm';

  @override
  String get teacherHomeNoTasks => 'Hiện không có nhắc việc vận hành nào.';

  @override
  String get teacherHomeRoleLabel => 'Giáo viên';

  @override
  String teacherHomeEyebrow(String date) {
    return '$date · Giáo viên';
  }

  @override
  String get teacherHomeSubtitle => 'Theo dõi sĩ số, chăm sóc và đón trả lớp hôm nay';

  @override
  String get teacherHomeTodayAttendanceEyebrow => 'SĨ SỐ HÔM NAY';

  @override
  String teacherHomePresentCountLabel(int present, int total) {
    return '$present/$total bé có mặt';
  }

  @override
  String get teacherHomePresentSuffix => 'bé có mặt';

  @override
  String teacherHomeStudentsFraction(int recorded, int total) {
    return '$recorded/$total bé';
  }

  @override
  String teacherHomeStudentsCountChip(int count) {
    return '$count bé';
  }

  @override
  String get teacherHomeCompleteBadge => 'Đủ';

  @override
  String get teacherHomeAttendanceCompleted => 'Đã hoàn tất điểm danh hôm nay';

  @override
  String get teacherHomeNoStudentsYet => 'Lớp chưa có danh sách học sinh hôm nay';

  @override
  String get teacherHomeChecklistTitle => 'Việc cần làm hôm nay';

  @override
  String teacherHomeChecklistRemaining(int count) {
    return 'Còn $count đầu việc cần xử lý';
  }

  @override
  String get teacherHomeChecklistAttendanceTitle => 'Điểm danh sáng';

  @override
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total) {
    return '$recorded/$total bé đã ghi nhận';
  }

  @override
  String get teacherHomeChecklistAttendanceFallback => 'Mở bảng điểm danh lớp';

  @override
  String get teacherHomeChecklistCareTitle => 'Ghi sổ chăm sóc';

  @override
  String get teacherHomeChecklistCareSubtitle => 'Cập nhật ăn, ngủ và hoạt động cho phụ huynh';

  @override
  String get teacherHomeChecklistPickupTitle => 'Xác nhận đón trả';

  @override
  String get teacherHomeChecklistPickupFallback => 'Đối chiếu người đón và bàn giao trẻ an toàn';

  @override
  String get teacherHomeTagDone => 'Xong';

  @override
  String teacherHomeTagRemaining(int count) {
    return 'Còn $count';
  }

  @override
  String get teacherHomeTagTodo => 'Cần làm';

  @override
  String get teacherHomeTagOpen => 'Mở';

  @override
  String teacherHomeTagWaiting(int count) {
    return 'Chờ $count';
  }

  @override
  String get teacherHomeQuickSectionTitle => 'Thao tác nhanh';

  @override
  String get teacherHomeQuickClassMenu => 'Thực đơn lớp';

  @override
  String get teacherHomeQuickLeaveRequests => 'Đơn xin nghỉ';

  @override
  String get teacherHomeQuickStudentList => 'Danh sách bé';

  @override
  String get teacherHomeQuickWorkSchedule => 'Lịch làm việc';

  @override
  String get teacherHomePickupVerifyHint => 'Đối chiếu danh tính người đón trước khi bàn giao';

  @override
  String get teacherHomePendingLeavesNotice =>
      'Ban Giám hiệu phụ trách duyệt đơn; giáo viên xem để chủ động sĩ số lớp.';

  @override
  String get teacherHomeDietaryLoadFailed => 'Không tải được cảnh báo dị ứng của lớp. Cần tải lại trước giờ ăn của bé.';

  @override
  String teacherHomeDietaryLoadFailedWithError(String error) {
    return '$error Cần tải lại trước giờ ăn của bé.';
  }

  @override
  String get teacherHomeNoDietaryAlertsSubtitle => 'Không có cảnh báo dị ứng đang ghi nhận';

  @override
  String get teacherHomeDietaryCheckPortions => 'Kiểm tra kỹ khẩu phần ăn hôm nay.';

  @override
  String teacherHomeDietaryAvoid(String allergens) {
    return 'Cần tránh: $allergens';
  }

  @override
  String get teacherHomeDietaryDetailsLabel => 'Danh sách bé dị ứng';

  @override
  String get teacherHomeOperationalFallbackTitle => 'Nhắc việc vận hành';

  @override
  String get teacherHomeOperationalFallbackBody => 'Kiểm tra tiến độ công việc lớp hôm nay.';

  @override
  String get teacherHomeOperationalOpenAction => 'Mở xử lý';

  @override
  String get tuitionTitle => 'Học phí';

  @override
  String get tuitionDetailTitle => 'Chi tiết hóa đơn';

  @override
  String get tuitionSummaryDueLabel => 'Tổng số tiền còn phải đóng';

  @override
  String get tuitionSummaryAllPaid => 'Đã hoàn tất các khoản học phí';

  @override
  String tuitionSummaryUnpaidCount(int count) {
    return '$count hóa đơn chưa đóng đủ';
  }

  @override
  String get tuitionReadOnlyNotice =>
      'Thông tin học phí chỉ để theo dõi. Vui lòng liên hệ văn phòng nhà trường khi cần đóng phí.';

  @override
  String get tuitionEmptyTitle => 'Chưa có hóa đơn học phí';

  @override
  String get tuitionEmptyMessage => 'Hóa đơn học phí của bé sẽ hiển thị tại đây khi nhà trường phát hành.';

  @override
  String tuitionPeriod(String period) {
    return 'Kỳ $period';
  }

  @override
  String get tuitionPeriodLabel => 'Kỳ học phí';

  @override
  String get tuitionTotalAmount => 'Tổng phải đóng';

  @override
  String get tuitionPaidAmount => 'Đã đóng';

  @override
  String get tuitionRemainingAmount => 'Còn lại';

  @override
  String get tuitionDueDate => 'Hạn đóng';

  @override
  String get tuitionBreakdownTitle => 'Chi tiết các khoản';

  @override
  String get tuitionBaseFee => 'Học phí cơ bản';

  @override
  String get tuitionMealFee => 'Tiền ăn';

  @override
  String get tuitionBusFee => 'Xe đưa đón';

  @override
  String get tuitionExtraFee => 'Phụ thu';

  @override
  String get tuitionDiscount => 'Giảm trừ';

  @override
  String get tuitionPaymentsTitle => 'Lịch sử thanh toán';

  @override
  String get tuitionPaymentsEmpty => 'Chưa có giao dịch thanh toán nào.';

  @override
  String get tuitionTapToViewReceipt => 'Chạm để xem biên lai';

  @override
  String get tuitionAdjustmentsTitle => 'Điều chỉnh học phí';

  @override
  String get tuitionAdjustmentsEmpty => 'Không có điều chỉnh nào cho hóa đơn này.';

  @override
  String get tuitionAdjustmentDiscount => 'Giảm trừ';

  @override
  String get tuitionAdjustmentSurcharge => 'Phụ thu';

  @override
  String get tuitionAdjustmentRefund => 'Hoàn tiền';

  @override
  String get tuitionReceiptTitle => 'Biên lai thu tiền';

  @override
  String get tuitionReceiptNumber => 'Số biên lai';

  @override
  String get tuitionReceiptPaidAt => 'Thời gian thu';

  @override
  String get tuitionReceiptMethod => 'Hình thức';

  @override
  String get tuitionReceiptTxnRef => 'Mã giao dịch';

  @override
  String get tuitionReceiptAmount => 'Số tiền đã thu';

  @override
  String get tuitionReceiptStudent => 'Học sinh';

  @override
  String get tuitionReceiptClass => 'Lớp';

  @override
  String get tuitionMethodCash => 'Tiền mặt';

  @override
  String get tuitionMethodBankTransfer => 'Chuyển khoản';

  @override
  String get tuitionMethodEwallet => 'Ví điện tử';

  @override
  String get tuitionMethodOther => 'Khác';

  @override
  String get tuitionStatusOverdue => 'Quá hạn';
}
