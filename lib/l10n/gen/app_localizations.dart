import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('vi')];

  /// No description provided for @announcementsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get announcementsTitle;

  /// No description provided for @announcementsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo lớp'**
  String get announcementsNewTitle;

  /// No description provided for @announcementsNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo'**
  String get announcementsNewAction;

  /// No description provided for @announcementsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo lớp'**
  String get announcementsEmptyTitle;

  /// No description provided for @announcementsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các thông báo từ giáo viên chủ nhiệm sẽ hiển thị tại đây.'**
  String get announcementsEmptyMessage;

  /// No description provided for @announcementsTargetClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp nhận thông báo'**
  String get announcementsTargetClass;

  /// No description provided for @announcementsTitleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề thông báo'**
  String get announcementsTitleLabel;

  /// No description provided for @announcementsTitleHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Lịch dã ngoại cuối tuần'**
  String get announcementsTitleHint;

  /// No description provided for @announcementsTitleError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tiêu đề từ 1 đến 160 ký tự.'**
  String get announcementsTitleError;

  /// No description provided for @announcementsContentLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get announcementsContentLabel;

  /// No description provided for @announcementsContentHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập nội dung chi tiết gửi tới phụ huynh…'**
  String get announcementsContentHint;

  /// No description provided for @announcementsContentError.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập nội dung từ 1 đến 2000 ký tự.'**
  String get announcementsContentError;

  /// No description provided for @announcementsSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi tới phụ huynh lớp'**
  String get announcementsSubmit;

  /// No description provided for @announcementsConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận gửi thông báo?'**
  String get announcementsConfirmTitle;

  /// No description provided for @announcementsConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo này sẽ được gửi tới toàn bộ phụ huynh của lớp {className} và không thể thu hồi.'**
  String announcementsConfirmMessage(String className);

  /// No description provided for @announcementsCreatedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi thông báo tới phụ huynh lớp.'**
  String get announcementsCreatedSuccess;

  /// No description provided for @announcementsByAuthor.
  ///
  /// In vi, this message translates to:
  /// **'{author} · {time}'**
  String announcementsByAuthor(String author, String time);

  /// No description provided for @attendanceParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên cần'**
  String get attendanceParentTitle;

  /// No description provided for @attendanceTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh lớp'**
  String get attendanceTeacherTitle;

  /// No description provided for @attendanceNoChild.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có học sinh nào được liên kết với tài khoản.'**
  String get attendanceNoChild;

  /// No description provided for @attendanceRequestLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ phép'**
  String get attendanceRequestLeave;

  /// No description provided for @attendancePrevMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get attendancePrevMonth;

  /// No description provided for @attendanceNextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get attendanceNextMonth;

  /// No description provided for @attendanceSummaryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng hợp trong tháng'**
  String get attendanceSummaryTitle;

  /// No description provided for @attendanceCalendarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch điểm danh'**
  String get attendanceCalendarTitle;

  /// No description provided for @attendanceDetailsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết theo ngày'**
  String get attendanceDetailsTitle;

  /// No description provided for @attendanceEmptyMonth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi điểm danh nào trong tháng này.'**
  String get attendanceEmptyMonth;

  /// No description provided for @attendanceShortPresent.
  ///
  /// In vi, this message translates to:
  /// **'CM'**
  String get attendanceShortPresent;

  /// No description provided for @attendanceShortLate.
  ///
  /// In vi, this message translates to:
  /// **'M'**
  String get attendanceShortLate;

  /// No description provided for @attendanceShortAbsent.
  ///
  /// In vi, this message translates to:
  /// **'V'**
  String get attendanceShortAbsent;

  /// No description provided for @attendanceShortAbsentPermission.
  ///
  /// In vi, this message translates to:
  /// **'P'**
  String get attendanceShortAbsentPermission;

  /// No description provided for @attendanceCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đến'**
  String get attendanceCheckIn;

  /// No description provided for @attendanceCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ về'**
  String get attendanceCheckOut;

  /// No description provided for @attendancePicker.
  ///
  /// In vi, this message translates to:
  /// **'Người đón'**
  String get attendancePicker;

  /// No description provided for @attendanceRecordedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi'**
  String get attendanceRecordedBy;

  /// No description provided for @attendanceEmptyClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có học sinh nào để điểm danh.'**
  String get attendanceEmptyClass;

  /// No description provided for @attendanceMarkAllPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt tất cả'**
  String get attendanceMarkAllPresent;

  /// No description provided for @attendanceUnsavedTag.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu'**
  String get attendanceUnsavedTag;

  /// No description provided for @attendanceAddNote.
  ///
  /// In vi, this message translates to:
  /// **'Thêm ghi chú'**
  String get attendanceAddNote;

  /// No description provided for @attendanceEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Sửa ghi chú'**
  String get attendanceEditNote;

  /// No description provided for @attendanceNoteSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú · {name}'**
  String attendanceNoteSheetTitle(String name);

  /// No description provided for @attendanceNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ghi chú điểm danh (tối đa 500 ký tự)'**
  String get attendanceNoteHint;

  /// No description provided for @attendanceClearNote.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ghi chú'**
  String get attendanceClearNote;

  /// No description provided for @attendanceSaveCount.
  ///
  /// In vi, this message translates to:
  /// **'Lưu điểm danh ({count})'**
  String attendanceSaveCount(int count);

  /// No description provided for @attendanceNoChanges.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thay đổi để lưu'**
  String get attendanceNoChanges;

  /// No description provided for @attendanceDiscardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi điểm danh bạn vừa chọn chưa được lưu và sẽ bị mất.'**
  String get attendanceDiscardMessage;

  /// No description provided for @attendanceSaveAllSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu điểm danh cho {count} học sinh.'**
  String attendanceSaveAllSuccess(int count);

  /// No description provided for @attendanceSavePartial.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu {saved} học sinh, {failed} học sinh chưa lưu được. Kiểm tra các dòng báo lỗi.'**
  String attendanceSavePartial(int saved, int failed);

  /// No description provided for @attendanceSaveUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả một số bản ghi do hết thời gian chờ. Đã tải lại từ máy chủ để kiểm tra.'**
  String get attendanceSaveUnknown;

  /// No description provided for @attendanceRowUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả lưu do hết thời gian chờ — hãy kiểm tra lại trạng thái mới nhất từ máy chủ.'**
  String get attendanceRowUnknown;

  /// No description provided for @attendanceRowAlreadyExists.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh đã có bản ghi điểm danh trên hệ thống — đã cập nhật dữ liệu mới nhất.'**
  String get attendanceRowAlreadyExists;

  /// No description provided for @attendanceRowFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được bản ghi này. Vui lòng kiểm tra và lưu lại.'**
  String get attendanceRowFailed;

  /// No description provided for @chatNewMessage.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn mới'**
  String get chatNewMessage;

  /// No description provided for @chatSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên người nhận, bé hoặc lớp'**
  String get chatSearchHint;

  /// No description provided for @chatEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có cuộc trò chuyện'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu trao đổi trực tiếp với giáo viên hoặc phụ huynh.'**
  String get chatEmptyMessage;

  /// No description provided for @chatSearchEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy cuộc trò chuyện phù hợp'**
  String get chatSearchEmptyTitle;

  /// No description provided for @chatNoMessagesPreview.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn'**
  String get chatNoMessagesPreview;

  /// No description provided for @chatUnreadSemantic.
  ///
  /// In vi, this message translates to:
  /// **'{count} tin nhắn chưa đọc'**
  String chatUnreadSemantic(int count);

  /// No description provided for @chatContactsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn mới'**
  String get chatContactsTitle;

  /// No description provided for @chatContactsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên, tên bé hoặc lớp'**
  String get chatContactsSearchHint;

  /// No description provided for @chatContactsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có liên hệ khả dụng'**
  String get chatContactsEmptyTitle;

  /// No description provided for @chatContactsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Danh bạ chỉ hiển thị giáo viên chủ nhiệm hoặc phụ huynh đang liên kết với học sinh.'**
  String get chatContactsEmptyMessage;

  /// No description provided for @chatThreadEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nhắn nào'**
  String get chatThreadEmptyTitle;

  /// No description provided for @chatThreadEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hãy gửi tin nhắn đầu tiên để bắt đầu trao đổi.'**
  String get chatThreadEmptyMessage;

  /// No description provided for @chatLoadOlder.
  ///
  /// In vi, this message translates to:
  /// **'Tải tin nhắn cũ hơn'**
  String get chatLoadOlder;

  /// No description provided for @chatInputHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập tin nhắn…'**
  String get chatInputHint;

  /// No description provided for @chatSending.
  ///
  /// In vi, this message translates to:
  /// **'Đang gửi…'**
  String get chatSending;

  /// No description provided for @chatSendFailed.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thất bại'**
  String get chatSendFailed;

  /// No description provided for @chatSendUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ tin nhắn đã gửi hay chưa (hết thời gian chờ). Hãy tải lại để kiểm tra trước khi gửi lại.'**
  String get chatSendUnknown;

  /// No description provided for @chatCheckDelivery.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra lại'**
  String get chatCheckDelivery;

  /// No description provided for @chatRetrySend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại'**
  String get chatRetrySend;

  /// No description provided for @chatDiscardFailed.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tin'**
  String get chatDiscardFailed;

  /// No description provided for @chatEdited.
  ///
  /// In vi, this message translates to:
  /// **'Đã sửa'**
  String get chatEdited;

  /// No description provided for @chatDeleted.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn đã bị xóa'**
  String get chatDeleted;

  /// No description provided for @chatEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa tin nhắn'**
  String get chatEditAction;

  /// No description provided for @chatDeleteAction.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tin nhắn'**
  String get chatDeleteAction;

  /// No description provided for @chatEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa tin nhắn'**
  String get chatEditTitle;

  /// No description provided for @chatEditLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung tin nhắn'**
  String get chatEditLabel;

  /// No description provided for @chatDeleteConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tin nhắn?'**
  String get chatDeleteConfirmTitle;

  /// No description provided for @chatDeleteConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung tin nhắn sẽ bị ẩn với cả hai bên.'**
  String get chatDeleteConfirmMessage;

  /// No description provided for @chatRefreshTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại tin nhắn'**
  String get chatRefreshTooltip;

  /// No description provided for @chatStudentClass.
  ///
  /// In vi, this message translates to:
  /// **'{student} · {className}'**
  String chatStudentClass(String student, String className);

  /// No description provided for @chatMoreOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn cuộc trò chuyện'**
  String get chatMoreOptions;

  /// No description provided for @chatArchiveAction.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ cuộc trò chuyện'**
  String get chatArchiveAction;

  /// No description provided for @chatArchiveConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu trữ cuộc trò chuyện?'**
  String get chatArchiveConfirmTitle;

  /// No description provided for @chatArchiveConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện sẽ được ẩn khỏi danh sách tin nhắn chính. Tin nhắn mới sau này vẫn có thể hiển thị lại theo quy định của nhà trường.'**
  String get chatArchiveConfirmMessage;

  /// No description provided for @chatArchivedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ cuộc trò chuyện.'**
  String get chatArchivedSuccess;

  /// No description provided for @chatSafetyAction.
  ///
  /// In vi, this message translates to:
  /// **'Hướng dẫn an toàn & phản ánh vi phạm'**
  String get chatSafetyAction;

  /// No description provided for @chatSafetyTitle.
  ///
  /// In vi, this message translates to:
  /// **'An toàn trao đổi trong nhà trường'**
  String get chatSafetyTitle;

  /// No description provided for @chatSafetyBody.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tin nhắn Hoa Nắng chỉ cho phép trao đổi giữa phụ huynh đã xác minh và giáo viên chủ nhiệm của bé.\n\n• Để ẩn cuộc trò chuyện khỏi hộp thư chính, chọn \"Lưu trữ cuộc trò chuyện\".\n• Nếu gặp nội dung không phù hợp hoặc cần hỗ trợ khẩn, vui lòng chụp màn hình và phản ánh trực tiếp tới Văn phòng nhà trường hoặc Ban Giám hiệu để được xử lý chính thức.'**
  String get chatSafetyBody;

  /// No description provided for @classroomsSwitchClass.
  ///
  /// In vi, this message translates to:
  /// **'Chọn lớp'**
  String get classroomsSwitchClass;

  /// No description provided for @classroomsStudentCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} học sinh'**
  String classroomsStudentCount(int count);

  /// No description provided for @classroomsNoClasses.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get classroomsNoClasses;

  /// No description provided for @classroomsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách lớp'**
  String get classroomsTitle;

  /// No description provided for @classroomsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm theo tên hoặc mã học sinh'**
  String get classroomsSearchHint;

  /// No description provided for @classroomsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get classroomsFilterAll;

  /// No description provided for @classroomsEmptyStudents.
  ///
  /// In vi, this message translates to:
  /// **'Lớp hiện chưa có học sinh nào.'**
  String get classroomsEmptyStudents;

  /// No description provided for @classroomsEmptySearch.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp với từ khóa.'**
  String get classroomsEmptySearch;

  /// No description provided for @classroomsEmptyFilter.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh thuộc trạng thái đã chọn.'**
  String get classroomsEmptyFilter;

  /// No description provided for @classroomsClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get classroomsClearFilter;

  /// No description provided for @classroomsLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm học sinh'**
  String get classroomsLoadMore;

  /// No description provided for @classroomsStudentDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh'**
  String get classroomsStudentDetailTitle;

  /// No description provided for @classroomsHealthAlertTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng & bệnh nền'**
  String get classroomsHealthAlertTitle;

  /// No description provided for @classroomsNoHealthAlert.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng hoặc bệnh nền.'**
  String get classroomsNoHealthAlert;

  /// No description provided for @classroomsAllergiesLabel.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get classroomsAllergiesLabel;

  /// No description provided for @classroomsDiseaseLabel.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền / lưu ý y tế'**
  String get classroomsDiseaseLabel;

  /// No description provided for @classroomsBasicInfoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cơ bản'**
  String get classroomsBasicInfoTitle;

  /// No description provided for @classroomsStudentCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã học sinh'**
  String get classroomsStudentCode;

  /// No description provided for @classroomsClassName.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get classroomsClassName;

  /// No description provided for @classroomsBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get classroomsBirthDate;

  /// No description provided for @classroomsGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get classroomsGender;

  /// No description provided for @classroomsGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get classroomsGenderMale;

  /// No description provided for @classroomsGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get classroomsGenderFemale;

  /// No description provided for @classroomsBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get classroomsBloodType;

  /// No description provided for @classroomsAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get classroomsAddress;

  /// No description provided for @classroomsEmergencyContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get classroomsEmergencyContact;

  /// No description provided for @classroomsAuthorizedPickersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón trẻ'**
  String get classroomsAuthorizedPickersTitle;

  /// No description provided for @classroomsNoPickers.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người được ủy quyền đón trẻ.'**
  String get classroomsNoPickers;

  /// No description provided for @classroomsGrowthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tăng trưởng gần đây'**
  String get classroomsGrowthTitle;

  /// No description provided for @classroomsNoGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi tăng trưởng.'**
  String get classroomsNoGrowth;

  /// No description provided for @classroomsVaccinationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get classroomsVaccinationsTitle;

  /// No description provided for @classroomsNoVaccinations.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin tiêm chủng.'**
  String get classroomsNoVaccinations;

  /// No description provided for @classroomsAttendance30dTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh 30 ngày gần nhất'**
  String get classroomsAttendance30dTitle;

  /// No description provided for @classroomsNoAttendance30d.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bản ghi điểm danh nào trong 30 ngày qua.'**
  String get classroomsNoAttendance30d;

  /// No description provided for @classroomsMessageParent.
  ///
  /// In vi, this message translates to:
  /// **'Nhắn tin phụ huynh'**
  String get classroomsMessageParent;

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'Hoa Nắng School'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận'**
  String get commonConfirm;

  /// No description provided for @commonSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get commonSave;

  /// No description provided for @commonSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get commonSend;

  /// No description provided for @commonClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In vi, this message translates to:
  /// **'Quay lại'**
  String get commonBack;

  /// No description provided for @commonSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get commonSeeAll;

  /// No description provided for @commonLoading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải…'**
  String get commonLoading;

  /// No description provided for @commonSearch.
  ///
  /// In vi, this message translates to:
  /// **'Tìm kiếm'**
  String get commonSearch;

  /// No description provided for @commonToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get commonToday;

  /// No description provided for @commonNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get commonNote;

  /// No description provided for @commonOptional.
  ///
  /// In vi, this message translates to:
  /// **'Không bắt buộc'**
  String get commonOptional;

  /// No description provided for @commonUpdatedAt.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật lúc {time}'**
  String commonUpdatedAt(String time);

  /// No description provided for @commonStaleData.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu có thể đã cũ — kéo xuống để tải lại'**
  String get commonStaleData;

  /// No description provided for @commonStaleShort.
  ///
  /// In vi, this message translates to:
  /// **'Có thể đã cũ'**
  String get commonStaleShort;

  /// No description provided for @commonOffline.
  ///
  /// In vi, this message translates to:
  /// **'Mất kết nối mạng. Dữ liệu hiển thị có thể chưa mới nhất.'**
  String get commonOffline;

  /// No description provided for @commonDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi chưa lưu?'**
  String get commonDiscardTitle;

  /// No description provided for @commonDiscardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Các thay đổi bạn vừa nhập sẽ bị mất.'**
  String get commonDiscardMessage;

  /// No description provided for @commonDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get commonDiscard;

  /// No description provided for @commonKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get commonKeepEditing;

  /// No description provided for @commonEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu'**
  String get commonEmptyTitle;

  /// No description provided for @commonRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập thông tin này'**
  String get commonRequiredField;

  /// No description provided for @commonNotAvailable.
  ///
  /// In vi, this message translates to:
  /// **'—'**
  String get commonNotAvailable;

  /// No description provided for @commonUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get commonUnread;

  /// No description provided for @commonMessageOptions.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chọn tin nhắn'**
  String get commonMessageOptions;

  /// No description provided for @commonSheetExpand.
  ///
  /// In vi, this message translates to:
  /// **'Mở rộng bảng'**
  String get commonSheetExpand;

  /// No description provided for @commonSheetCollapse.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn bảng'**
  String get commonSheetCollapse;

  /// No description provided for @commonDetails.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết'**
  String get commonDetails;

  /// No description provided for @commonCollapse.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get commonCollapse;

  /// No description provided for @commonDismissAlert.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn thông báo'**
  String get commonDismissAlert;

  /// No description provided for @commonNewTag.
  ///
  /// In vi, this message translates to:
  /// **'MỚI'**
  String get commonNewTag;

  /// No description provided for @commonBannerResume.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục tin chạy'**
  String get commonBannerResume;

  /// No description provided for @commonBannerPause.
  ///
  /// In vi, this message translates to:
  /// **'Tạm dừng tin chạy'**
  String get commonBannerPause;

  /// No description provided for @commonBannerNext.
  ///
  /// In vi, this message translates to:
  /// **'Tin tiếp theo'**
  String get commonBannerNext;

  /// No description provided for @commonBannerClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng dải tin'**
  String get commonBannerClose;

  /// No description provided for @commonApprove.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt'**
  String get commonApprove;

  /// No description provided for @commonReject.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get commonReject;

  /// No description provided for @commonProcessing.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý…'**
  String get commonProcessing;

  /// No description provided for @commonApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã phê duyệt'**
  String get commonApproved;

  /// No description provided for @commonRejected.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối'**
  String get commonRejected;

  /// No description provided for @commonChecklistAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn thành hết hôm nay'**
  String get commonChecklistAllDone;

  /// No description provided for @commonChecklistProgressSemantic.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn thành {done} trên {total} việc'**
  String commonChecklistProgressSemantic(int done, int total);

  /// No description provided for @commonCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get commonCopied;

  /// No description provided for @commonOtpHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập mã OTP 6 chữ số'**
  String get commonOtpHint;

  /// No description provided for @commonYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get commonYesterday;

  /// No description provided for @commonOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get commonOther;

  /// No description provided for @commonModuleDisabledSnack.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng này hiện chưa được bật cho trường của bạn'**
  String get commonModuleDisabledSnack;

  /// No description provided for @errorNetwork.
  ///
  /// In vi, this message translates to:
  /// **'Không thể kết nối tới máy chủ. Kiểm tra mạng và thử lại.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ phản hồi quá lâu. Vui lòng thử lại.'**
  String get errorTimeout;

  /// No description provided for @errorTimeoutMutation.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định được kết quả. Hãy tải lại để kiểm tra trước khi gửi lại.'**
  String get errorTimeoutMutation;

  /// No description provided for @errorBadRequest.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu chưa hợp lệ.'**
  String get errorBadRequest;

  /// No description provided for @errorUnauthorized.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập không còn hiệu lực.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In vi, this message translates to:
  /// **'Bạn không có quyền truy cập chức năng này.'**
  String get errorForbidden;

  /// No description provided for @errorModuleDisabled.
  ///
  /// In vi, this message translates to:
  /// **'Phân hệ này chưa được kích hoạt cho trường của bạn.'**
  String get errorModuleDisabled;

  /// No description provided for @errorNotFound.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy dữ liệu hoặc dữ liệu không thuộc phạm vi của bạn.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu vừa thay đổi. Vui lòng tải lại.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chưa đáp ứng điều kiện.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In vi, this message translates to:
  /// **'Bạn thao tác quá nhanh. Vui lòng đợi một chút.'**
  String get errorRateLimited;

  /// No description provided for @errorModuleUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Chức năng chưa được triển khai hoặc chưa kích hoạt.'**
  String get errorModuleUnavailable;

  /// No description provided for @errorMaintenance.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống đang bảo trì. Vui lòng quay lại sau.'**
  String get errorMaintenance;

  /// No description provided for @errorServer.
  ///
  /// In vi, this message translates to:
  /// **'Máy chủ gặp sự cố. Vui lòng thử lại sau.'**
  String get errorServer;

  /// No description provided for @errorMalformed.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu trả về không đúng định dạng.'**
  String get errorMalformed;

  /// No description provided for @errorStorage.
  ///
  /// In vi, this message translates to:
  /// **'Không thể truy cập bộ nhớ bảo mật trên thiết bị. Vui lòng thử lại hoặc đăng nhập lại.'**
  String get errorStorage;

  /// No description provided for @errorUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Đã xảy ra lỗi không xác định.'**
  String get errorUnknown;

  /// No description provided for @authLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authLoginTitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cổng thông tin dành cho Phụ huynh, Giáo viên và Nhân sự nhà trường'**
  String get authLoginSubtitle;

  /// No description provided for @authUsername.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập'**
  String get authUsername;

  /// No description provided for @authPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get authPassword;

  /// No description provided for @authSchoolCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã trường'**
  String get authSchoolCode;

  /// No description provided for @authSchoolCodeHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: HOANANG-A'**
  String get authSchoolCodeHint;

  /// No description provided for @authSchoolCodeRequired.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản này tồn tại ở nhiều trường. Vui lòng nhập mã trường.'**
  String get authSchoolCodeRequired;

  /// No description provided for @authShowPassword.
  ///
  /// In vi, this message translates to:
  /// **'Hiện mật khẩu'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn mật khẩu'**
  String get authHidePassword;

  /// No description provided for @authSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get authSubmit;

  /// No description provided for @authForgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get authForgotPassword;

  /// No description provided for @authForgotPasswordMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng liên hệ văn phòng nhà trường để được cấp lại mật khẩu. Ứng dụng không hỗ trợ tự đặt lại mật khẩu.'**
  String get authForgotPasswordMessage;

  /// No description provided for @authNoRegistration.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản do nhà trường cấp. Ứng dụng không hỗ trợ tự đăng ký.'**
  String get authNoRegistration;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập hoặc mật khẩu không đúng.'**
  String get authInvalidCredentials;

  /// No description provided for @authAccountLocked.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đã bị khóa. Vui lòng liên hệ nhà trường.'**
  String get authAccountLocked;

  /// No description provided for @authTenantSuspended.
  ///
  /// In vi, this message translates to:
  /// **'Trường đang tạm ngưng sử dụng hệ thống. Vui lòng liên hệ nhà trường.'**
  String get authTenantSuspended;

  /// No description provided for @authSessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.'**
  String get authSessionExpired;

  /// No description provided for @authLoggedOut.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã đăng xuất.'**
  String get authLoggedOut;

  /// No description provided for @authLogoutAllConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất và thu hồi phiên trên tất cả thiết bị.'**
  String get authLogoutAllConfirmed;

  /// No description provided for @authLogoutAllUnconfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này, nhưng chưa xác nhận được máy chủ đã thu hồi các thiết bị khác do mất kết nối. Hãy thử lại khi có mạng.'**
  String get authLogoutAllUnconfirmed;

  /// No description provided for @authLogoutAllFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này, nhưng không thể thu hồi phiên trên các thiết bị khác. Hãy đăng nhập lại và đổi mật khẩu nếu nghi ngờ rủi ro.'**
  String get authLogoutAllFailed;

  /// No description provided for @authLogoutLocalOnly.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng xuất trên thiết bị này. Chưa thể báo máy chủ do lỗi kết nối.'**
  String get authLogoutLocalOnly;

  /// No description provided for @authLogoutLocalClearFailed.
  ///
  /// In vi, this message translates to:
  /// **'Đã thoát phiên hiện tại nhưng không thể xóa sạch bộ nhớ bảo mật thiết bị. Hãy kiểm tra lại thiết bị trước khi dùng chung.'**
  String get authLogoutLocalClearFailed;

  /// No description provided for @authPasswordChangedRelogin.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu thành công. Vui lòng đăng nhập lại.'**
  String get authPasswordChangedRelogin;

  /// No description provided for @authEmptyCredentials.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên đăng nhập và mật khẩu.'**
  String get authEmptyCredentials;

  /// No description provided for @authSplashConnecting.
  ///
  /// In vi, this message translates to:
  /// **'Đang kiểm tra phiên đăng nhập…'**
  String get authSplashConnecting;

  /// No description provided for @authSplashOffline.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ để kiểm tra phiên đăng nhập.'**
  String get authSplashOffline;

  /// No description provided for @authUnsupportedRoleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Vai trò chưa được hỗ trợ'**
  String get authUnsupportedRoleTitle;

  /// No description provided for @authUnsupportedRoleMessage.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng di động hỗ trợ Phụ huynh, Ban Giám đốc, Giáo viên, Bếp, Kế toán, Nhân sự và Bảo vệ. Vai trò quản trị \"{role}\" vui lòng sử dụng phiên bản web của nhà trường.'**
  String authUnsupportedRoleMessage(String role);

  /// No description provided for @authLogout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get authLogout;

  /// No description provided for @authLogoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn đăng xuất khỏi thiết bị này?'**
  String get authLogoutConfirm;

  /// No description provided for @authLogoutAllDevices.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất tất cả thiết bị'**
  String get authLogoutAllDevices;

  /// No description provided for @authLogoutAllConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ phiên đăng nhập trên các thiết bị khác sẽ bị thu hồi ngay lập tức. Bạn muốn tiếp tục?'**
  String get authLogoutAllConfirm;

  /// No description provided for @authContactSchool.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ nhà trường'**
  String get authContactSchool;

  /// No description provided for @passwordTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get passwordTitle;

  /// No description provided for @passwordCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get passwordCurrent;

  /// No description provided for @passwordNew.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get passwordNew;

  /// No description provided for @passwordConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get passwordConfirm;

  /// No description provided for @passwordRule.
  ///
  /// In vi, this message translates to:
  /// **'Từ 8 đến 72 ký tự và khác mật khẩu hiện tại.'**
  String get passwordRule;

  /// No description provided for @passwordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp.'**
  String get passwordMismatch;

  /// No description provided for @passwordLength.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải từ 8 đến 72 ký tự.'**
  String get passwordLength;

  /// No description provided for @passwordSame.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới phải khác mật khẩu hiện tại.'**
  String get passwordSame;

  /// No description provided for @passwordWrongCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại không đúng.'**
  String get passwordWrongCurrent;

  /// No description provided for @passwordSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mật khẩu'**
  String get passwordSubmit;

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navCareBook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ bé'**
  String get navCareBook;

  /// No description provided for @navPickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get navPickup;

  /// No description provided for @navMessages.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get navMessages;

  /// No description provided for @navAccount.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản'**
  String get navAccount;

  /// No description provided for @navMenu.
  ///
  /// In vi, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @navToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get navToday;

  /// No description provided for @navClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get navClass;

  /// No description provided for @navCare.
  ///
  /// In vi, this message translates to:
  /// **'Chăm sóc'**
  String get navCare;

  /// No description provided for @navPersonal.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get navPersonal;

  /// No description provided for @navOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get navOverview;

  /// No description provided for @navApprovals.
  ///
  /// In vi, this message translates to:
  /// **'Phê duyệt'**
  String get navApprovals;

  /// No description provided for @navOperations.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành'**
  String get navOperations;

  /// No description provided for @navReports.
  ///
  /// In vi, this message translates to:
  /// **'Báo cáo'**
  String get navReports;

  /// No description provided for @navTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get navTuition;

  /// No description provided for @navExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get navExpenses;

  /// No description provided for @navCashbook.
  ///
  /// In vi, this message translates to:
  /// **'Sổ quỹ'**
  String get navCashbook;

  /// No description provided for @navMenus.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get navMenus;

  /// No description provided for @navKitchenInventory.
  ///
  /// In vi, this message translates to:
  /// **'Kho bếp'**
  String get navKitchenInventory;

  /// No description provided for @navTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ'**
  String get navTasks;

  /// No description provided for @navHr.
  ///
  /// In vi, this message translates to:
  /// **'Nhân sự'**
  String get navHr;

  /// No description provided for @navStaffing.
  ///
  /// In vi, this message translates to:
  /// **'Phân công'**
  String get navStaffing;

  /// No description provided for @navTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get navTimekeeping;

  /// No description provided for @navPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Lương'**
  String get navPayroll;

  /// No description provided for @navGateDuty.
  ///
  /// In vi, this message translates to:
  /// **'Trực cổng'**
  String get navGateDuty;

  /// No description provided for @navGatePickup.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get navGatePickup;

  /// No description provided for @navVisitors.
  ///
  /// In vi, this message translates to:
  /// **'Khách'**
  String get navVisitors;

  /// No description provided for @navSecurity.
  ///
  /// In vi, this message translates to:
  /// **'An ninh'**
  String get navSecurity;

  /// No description provided for @navWorkspace.
  ///
  /// In vi, this message translates to:
  /// **'Không gian'**
  String get navWorkspace;

  /// No description provided for @navTabBadgeSemantic.
  ///
  /// In vi, this message translates to:
  /// **'{label}, {count} mới'**
  String navTabBadgeSemantic(String label, String count);

  /// No description provided for @authBrandShort.
  ///
  /// In vi, this message translates to:
  /// **'Hoa Nắng'**
  String get authBrandShort;

  /// No description provided for @authBrandPillPreschool.
  ///
  /// In vi, this message translates to:
  /// **'Mầm Non'**
  String get authBrandPillPreschool;

  /// No description provided for @authSplashWelcomePrefix.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng đến'**
  String get authSplashWelcomePrefix;

  /// No description provided for @authSplashTagline.
  ///
  /// In vi, this message translates to:
  /// **'Nơi bé bắt đầu hành trình\nhọc tập vui vẻ.'**
  String get authSplashTagline;

  /// No description provided for @authOnboardingSlide1Line1.
  ///
  /// In vi, this message translates to:
  /// **'Khám phá'**
  String get authOnboardingSlide1Line1;

  /// No description provided for @authOnboardingSlide1Line2.
  ///
  /// In vi, this message translates to:
  /// **'ngôi trường'**
  String get authOnboardingSlide1Line2;

  /// No description provided for @authOnboardingSlide2Line1.
  ///
  /// In vi, this message translates to:
  /// **'Học mà'**
  String get authOnboardingSlide2Line1;

  /// No description provided for @authOnboardingSlide2Line2.
  ///
  /// In vi, this message translates to:
  /// **'chơi'**
  String get authOnboardingSlide2Line2;

  /// No description provided for @authOnboardingSlide3Line1.
  ///
  /// In vi, this message translates to:
  /// **'Kết nối'**
  String get authOnboardingSlide3Line1;

  /// No description provided for @authOnboardingSlide3Line2.
  ///
  /// In vi, this message translates to:
  /// **'yêu thương'**
  String get authOnboardingSlide3Line2;

  /// No description provided for @authOnboardingSkip.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ qua'**
  String get authOnboardingSkip;

  /// No description provided for @authOnboardingContinue.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get authOnboardingContinue;

  /// No description provided for @authOnboardingStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get authOnboardingStart;

  /// No description provided for @authUsernameRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập tên đăng nhập'**
  String get authUsernameRequired;

  /// No description provided for @authPasswordRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập mật khẩu'**
  String get authPasswordRequired;

  /// No description provided for @authSupportShort.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ'**
  String get authSupportShort;

  /// No description provided for @greetingMorning.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi sáng'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi chiều'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In vi, this message translates to:
  /// **'Chào buổi tối'**
  String get greetingEvening;

  /// No description provided for @statusPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get statusPresent;

  /// No description provided for @statusLate.
  ///
  /// In vi, this message translates to:
  /// **'Đi muộn'**
  String get statusLate;

  /// No description provided for @statusAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get statusAbsent;

  /// No description provided for @statusAbsentPermission.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ có phép'**
  String get statusAbsentPermission;

  /// No description provided for @statusNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh'**
  String get statusNotRecorded;

  /// No description provided for @statusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy'**
  String get statusCancelled;

  /// No description provided for @statusScheduled.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng ký'**
  String get statusScheduled;

  /// No description provided for @statusConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã bàn giao'**
  String get statusConfirmed;

  /// No description provided for @statusResponded.
  ///
  /// In vi, this message translates to:
  /// **'Đã phản hồi'**
  String get statusResponded;

  /// No description provided for @statusPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã thanh toán'**
  String get statusPaid;

  /// No description provided for @statusPartial.
  ///
  /// In vi, this message translates to:
  /// **'Thanh toán một phần'**
  String get statusPartial;

  /// No description provided for @statusUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Chưa thanh toán'**
  String get statusUnpaid;

  /// No description provided for @statusUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Không xác định'**
  String get statusUnknown;

  /// No description provided for @authSwitchAccount.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập tài khoản khác'**
  String get authSwitchAccount;

  /// No description provided for @privacyShieldHint.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung được ẩn để bảo vệ thông tin học sinh'**
  String get privacyShieldHint;

  /// No description provided for @privacyShowSensitive.
  ///
  /// In vi, this message translates to:
  /// **'Hiện thông tin nhạy cảm'**
  String get privacyShowSensitive;

  /// No description provided for @privacyHideSensitive.
  ///
  /// In vi, this message translates to:
  /// **'Ẩn thông tin nhạy cảm'**
  String get privacyHideSensitive;

  /// No description provided for @commonNotFoundRoute.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy màn hình yêu cầu'**
  String get commonNotFoundRoute;

  /// No description provided for @commonBackHome.
  ///
  /// In vi, this message translates to:
  /// **'Về trang chủ'**
  String get commonBackHome;

  /// No description provided for @dailyCareParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ bé'**
  String get dailyCareParentTitle;

  /// No description provided for @dailyCareTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc lớp'**
  String get dailyCareTeacherTitle;

  /// No description provided for @dailyCareFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get dailyCareFilterAll;

  /// No description provided for @dailyCareActivities.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get dailyCareActivities;

  /// No description provided for @dailyCareMeals.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get dailyCareMeals;

  /// No description provided for @dailyCareSleep.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get dailyCareSleep;

  /// No description provided for @dailyCareHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get dailyCareHealth;

  /// No description provided for @dailyCareClassReport.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chung của lớp'**
  String get dailyCareClassReport;

  /// No description provided for @dailyCarePersonalReport.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng của bé'**
  String get dailyCarePersonalReport;

  /// No description provided for @dailyCarePrivateNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho bé'**
  String get dailyCarePrivateNote;

  /// No description provided for @dailyCareRecordedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người ghi: {name}'**
  String dailyCareRecordedBy(String name);

  /// No description provided for @dailyCareSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {time}'**
  String dailyCareSentAt(String time);

  /// No description provided for @dailyCareNotRecorded.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get dailyCareNotRecorded;

  /// No description provided for @dailyCareEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có sổ chăm sóc'**
  String get dailyCareEmptyTitle;

  /// No description provided for @dailyCareEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khi cô giáo gửi sổ trong ngày, nội dung sẽ hiển thị tại đây.'**
  String get dailyCareEmptyMessage;

  /// No description provided for @dailyCareEmptyFiltered.
  ///
  /// In vi, this message translates to:
  /// **'Không có sổ chăm sóc trong ngày đã chọn.'**
  String get dailyCareEmptyFiltered;

  /// No description provided for @dailyCareClassSourceError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được sổ chung của lớp'**
  String get dailyCareClassSourceError;

  /// No description provided for @dailyCarePersonalSourceError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký riêng của bé'**
  String get dailyCarePersonalSourceError;

  /// No description provided for @dailyCareNoClass.
  ///
  /// In vi, this message translates to:
  /// **'Bé chưa được xếp lớp nên chưa có sổ chung của lớp.'**
  String get dailyCareNoClass;

  /// No description provided for @dailyCareMediaNotice.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh hoạt động hiện chỉ xem được trên cổng web của trường.'**
  String get dailyCareMediaNotice;

  /// No description provided for @dailyCareFormDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày ghi sổ'**
  String get dailyCareFormDate;

  /// No description provided for @dailyCareFieldHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập nội dung (tối đa 1000 ký tự)'**
  String get dailyCareFieldHint;

  /// No description provided for @dailyCareStudentNotesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng từng trẻ'**
  String get dailyCareStudentNotesTitle;

  /// No description provided for @dailyCareStudentNotesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng chỉ gửi tới phụ huynh của đúng bé đó.'**
  String get dailyCareStudentNotesHelp;

  /// No description provided for @dailyCareAddNote.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lưu ý'**
  String get dailyCareAddNote;

  /// No description provided for @dailyCareEditNote.
  ///
  /// In vi, this message translates to:
  /// **'Sửa lưu ý'**
  String get dailyCareEditNote;

  /// No description provided for @dailyCareNoteFor.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho {name}'**
  String dailyCareNoteFor(String name);

  /// No description provided for @dailyCareRemoveNote.
  ///
  /// In vi, this message translates to:
  /// **'Xóa lưu ý'**
  String get dailyCareRemoveNote;

  /// No description provided for @dailyCarePersonalLog.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng'**
  String get dailyCarePersonalLog;

  /// No description provided for @dailyCarePersonalTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhật ký riêng · {name}'**
  String dailyCarePersonalTitle(String name);

  /// No description provided for @dailyCarePersonalSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu nhật ký riêng của bé'**
  String get dailyCarePersonalSaved;

  /// No description provided for @dailyCarePreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại trước khi gửi'**
  String get dailyCarePreview;

  /// No description provided for @dailyCarePreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem lại sổ chăm sóc'**
  String get dailyCarePreviewTitle;

  /// No description provided for @dailyCareSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi sổ'**
  String get dailyCareSubmit;

  /// No description provided for @dailyCareConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi sổ chăm sóc?'**
  String get dailyCareConfirmTitle;

  /// No description provided for @dailyCareConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chung sẽ được gửi tới phụ huynh của lớp {className}. Lưu ý riêng chỉ gửi tới phụ huynh của bé đó.'**
  String dailyCareConfirmMessage(String className);

  /// No description provided for @dailyCareSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi sổ chăm sóc'**
  String get dailyCareSubmitSuccess;

  /// No description provided for @dailyCareUnsaved.
  ///
  /// In vi, this message translates to:
  /// **'Có thay đổi chưa gửi'**
  String get dailyCareUnsaved;

  /// No description provided for @dailyCareSentInfo.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi lúc {time} · {name}'**
  String dailyCareSentInfo(String time, String name);

  /// No description provided for @dailyCareNotSentYet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa gửi sổ cho ngày này'**
  String get dailyCareNotSentYet;

  /// No description provided for @dailyCareDiscardChanges.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác thay đổi'**
  String get dailyCareDiscardChanges;

  /// No description provided for @dailyCareErrorEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập nhận xét chung hoặc ít nhất một lưu ý riêng.'**
  String get dailyCareErrorEmpty;

  /// No description provided for @dailyCareErrorTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi mục tối đa 1000 ký tự.'**
  String get dailyCareErrorTooLong;

  /// No description provided for @dailyCareErrorFuture.
  ///
  /// In vi, this message translates to:
  /// **'Không thể ghi sổ cho ngày tương lai.'**
  String get dailyCareErrorFuture;

  /// No description provided for @dailyCareHistoryTitle.
  ///
  /// In vi, this message translates to:
  /// **'Các ngày đã gửi gần đây'**
  String get dailyCareHistoryTitle;

  /// No description provided for @dailyCareStudentsError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách học sinh của lớp'**
  String get dailyCareStudentsError;

  /// No description provided for @dailyCareNoStudents.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có học sinh.'**
  String get dailyCareNoStudents;

  /// No description provided for @dailyCareNotesCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có lưu ý riêng} other{{count} lưu ý riêng}}'**
  String dailyCareNotesCount(int count);

  /// No description provided for @dailyCareNoClassAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get dailyCareNoClassAssigned;

  /// No description provided for @dailyCareChangeDateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngày khi chưa gửi?'**
  String get dailyCareChangeDateTitle;

  /// No description provided for @dailyCareChangeDateMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp của ngày hiện tại vẫn được giữ tạm trong phiên làm việc này nhưng CHƯA được gửi tới phụ huynh.'**
  String get dailyCareChangeDateMessage;

  /// No description provided for @dailyCareLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Rời trang khi chưa gửi sổ?'**
  String get dailyCareLeaveTitle;

  /// No description provided for @dailyCareLeaveMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung bạn vừa nhập chưa được gửi tới phụ huynh.'**
  String get dailyCareLeaveMessage;

  /// No description provided for @dailyCareCommonSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhận xét chung của lớp'**
  String get dailyCareCommonSection;

  /// No description provided for @dailyCareChangeClassTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi lớp khi chưa gửi?'**
  String get dailyCareChangeClassTitle;

  /// No description provided for @dailyCareChangeClassMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp của lớp hiện tại sẽ được giữ tạm trong phiên này nhưng CHƯA được gửi tới phụ huynh.'**
  String get dailyCareChangeClassMessage;

  /// No description provided for @dailyCarePickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get dailyCarePickDate;

  /// No description provided for @dailyCareYesterday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm qua'**
  String get dailyCareYesterday;

  /// No description provided for @dailyCareClearFilter.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả ngày'**
  String get dailyCareClearFilter;

  /// No description provided for @dailyCareOpenToEdit.
  ///
  /// In vi, this message translates to:
  /// **'Mở ngày này để sửa'**
  String get dailyCareOpenToEdit;

  /// No description provided for @dailyCareHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có sổ chăm sóc nào được gửi.'**
  String get dailyCareHistoryEmpty;

  /// No description provided for @dailyCareNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin bé để hiển thị sổ chăm sóc.'**
  String get dailyCareNoChildSelected;

  /// No description provided for @dailyCareDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác bản nháp sổ chăm sóc?'**
  String get dailyCareDiscardTitle;

  /// No description provided for @dailyCareDiscardBody.
  ///
  /// In vi, this message translates to:
  /// **'Các nội dung bạn vừa nhập cho ngày này sẽ trở về bản đã gửi trước đó.'**
  String get dailyCareDiscardBody;

  /// No description provided for @feedbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý nhà trường'**
  String get feedbackTitle;

  /// No description provided for @feedbackNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get feedbackNewTitle;

  /// No description provided for @feedbackNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý mới'**
  String get feedbackNewAction;

  /// No description provided for @feedbackEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có góp ý nào'**
  String get feedbackEmptyTitle;

  /// No description provided for @feedbackEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý của bạn được gửi riêng tới ban quản lý nhà trường.'**
  String get feedbackEmptyMessage;

  /// No description provided for @feedbackCategory.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm góp ý'**
  String get feedbackCategory;

  /// No description provided for @feedbackCategoryGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get feedbackCategoryGeneral;

  /// No description provided for @feedbackCategoryHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get feedbackCategoryHealth;

  /// No description provided for @feedbackCategoryTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get feedbackCategoryTuition;

  /// No description provided for @feedbackCategoryService.
  ///
  /// In vi, this message translates to:
  /// **'Dịch vụ'**
  String get feedbackCategoryService;

  /// No description provided for @feedbackCategoryComplaint.
  ///
  /// In vi, this message translates to:
  /// **'Khiếu nại'**
  String get feedbackCategoryComplaint;

  /// No description provided for @feedbackSubject.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề'**
  String get feedbackSubject;

  /// No description provided for @feedbackSubjectError.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu đề cần từ 3 đến 160 ký tự'**
  String get feedbackSubjectError;

  /// No description provided for @feedbackMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung'**
  String get feedbackMessage;

  /// No description provided for @feedbackMessageError.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cần từ 10 đến 3000 ký tự'**
  String get feedbackMessageError;

  /// No description provided for @feedbackForChild.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý về bé {name}'**
  String feedbackForChild(String name);

  /// No description provided for @feedbackSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi góp ý'**
  String get feedbackSubmit;

  /// No description provided for @feedbackSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi góp ý tới nhà trường.'**
  String get feedbackSubmitted;

  /// No description provided for @feedbackSchoolResponse.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi từ nhà trường'**
  String get feedbackSchoolResponse;

  /// No description provided for @feedbackResponder.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {time}'**
  String feedbackResponder(String name, String time);

  /// No description provided for @feedbackSentAt.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lúc {time}'**
  String feedbackSentAt(String time);

  /// No description provided for @feedbackStatusInProgress.
  ///
  /// In vi, this message translates to:
  /// **'Đang xử lý'**
  String get feedbackStatusInProgress;

  /// No description provided for @feedbackStatusClosed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get feedbackStatusClosed;

  /// No description provided for @healthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe của bé'**
  String get healthTitle;

  /// No description provided for @healthProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh'**
  String get healthProfileTitle;

  /// No description provided for @healthHeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao'**
  String get healthHeightLabel;

  /// No description provided for @healthWeightLabel.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng'**
  String get healthWeightLabel;

  /// No description provided for @healthCmValue.
  ///
  /// In vi, this message translates to:
  /// **'{value} cm'**
  String healthCmValue(String value);

  /// No description provided for @healthKgValue.
  ///
  /// In vi, this message translates to:
  /// **'{value} kg'**
  String healthKgValue(String value);

  /// No description provided for @healthGrowthSection.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ tăng trưởng'**
  String get healthGrowthSection;

  /// No description provided for @healthGrowthEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu đo chiều cao, cân nặng.'**
  String get healthGrowthEmpty;

  /// No description provided for @healthGrowthSeriesHeight.
  ///
  /// In vi, this message translates to:
  /// **'Chiều cao (cm)'**
  String get healthGrowthSeriesHeight;

  /// No description provided for @healthGrowthSeriesWeight.
  ///
  /// In vi, this message translates to:
  /// **'Cân nặng (kg)'**
  String get healthGrowthSeriesWeight;

  /// No description provided for @healthGrowthChartSemantics.
  ///
  /// In vi, this message translates to:
  /// **'Biểu đồ tăng trưởng {metric} với {count} lần đo. {summary}'**
  String healthGrowthChartSemantics(String metric, int count, String summary);

  /// No description provided for @healthGrowthSinglePointNote.
  ///
  /// In vi, this message translates to:
  /// **'Cần từ 2 lần đo trở lên để vẽ đường xu hướng.'**
  String get healthGrowthSinglePointNote;

  /// No description provided for @healthAllergiesSection.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get healthAllergiesSection;

  /// No description provided for @healthAllergiesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận dị ứng.'**
  String get healthAllergiesEmpty;

  /// No description provided for @healthConditionsSection.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền & lưu ý y tế'**
  String get healthConditionsSection;

  /// No description provided for @healthConditionsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận bệnh nền.'**
  String get healthConditionsEmpty;

  /// No description provided for @healthBloodTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get healthBloodTypeLabel;

  /// No description provided for @healthBloodTypeUnknown.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật'**
  String get healthBloodTypeUnknown;

  /// No description provided for @healthVaccinationsSection.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử tiêm chủng'**
  String get healthVaccinationsSection;

  /// No description provided for @healthVaccinationsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi nhận mũi tiêm nào.'**
  String get healthVaccinationsEmpty;

  /// No description provided for @healthEmergencySection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get healthEmergencySection;

  /// No description provided for @healthEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ'**
  String get healthEmergencyName;

  /// No description provided for @healthEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get healthEmergencyPhone;

  /// No description provided for @healthEmergencyEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa cập nhật liên hệ khẩn cấp.'**
  String get healthEmergencyEmpty;

  /// No description provided for @healthRequestUpdateButton.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu cập nhật hồ sơ'**
  String get healthRequestUpdateButton;

  /// No description provided for @healthProfileRequestUpdateButton.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get healthProfileRequestUpdateButton;

  /// No description provided for @healthInfoSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cơ bản'**
  String get healthInfoSection;

  /// No description provided for @healthStudentCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã học sinh'**
  String get healthStudentCode;

  /// No description provided for @healthFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get healthFullName;

  /// No description provided for @healthBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get healthBirthDate;

  /// No description provided for @healthGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get healthGender;

  /// No description provided for @healthGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get healthGenderMale;

  /// No description provided for @healthGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get healthGenderFemale;

  /// No description provided for @healthClassName.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get healthClassName;

  /// No description provided for @healthAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get healthAddress;

  /// No description provided for @healthPickersSection.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get healthPickersSection;

  /// No description provided for @healthPickersEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có danh sách người được phép đón.'**
  String get healthPickersEmpty;

  /// No description provided for @healthNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn học sinh để xem thông tin.'**
  String get healthNoChildSelected;

  /// No description provided for @healthRecordDisclaimer.
  ///
  /// In vi, this message translates to:
  /// **'Số liệu được hiển thị nguyên trạng từ hồ sơ nhà trường, không thay thế tư vấn y tế.'**
  String get healthRecordDisclaimer;

  /// No description provided for @healthVaccinationDose.
  ///
  /// In vi, this message translates to:
  /// **'Mũi {dose}'**
  String healthVaccinationDose(int dose);

  /// No description provided for @healthGenderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get healthGenderOther;

  /// No description provided for @leaveRequestsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ'**
  String get leaveRequestsTitle;

  /// No description provided for @leaveRequestsTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ của lớp'**
  String get leaveRequestsTeacherTitle;

  /// No description provided for @leaveRequestsNewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn xin nghỉ'**
  String get leaveRequestsNewTitle;

  /// No description provided for @leaveRequestsNewAction.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn mới'**
  String get leaveRequestsNewAction;

  /// No description provided for @leaveRequestsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn xin nghỉ'**
  String get leaveRequestsEmptyTitle;

  /// No description provided for @leaveRequestsEmptyParentMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khi bé cần nghỉ học, bạn có thể gửi đơn trực tiếp tới nhà trường.'**
  String get leaveRequestsEmptyParentMessage;

  /// No description provided for @leaveRequestsEmptyTeacherMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn xin nghỉ phù hợp trong lớp này.'**
  String get leaveRequestsEmptyTeacherMessage;

  /// No description provided for @leaveRequestsForChild.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ cho bé {name}'**
  String leaveRequestsForChild(String name);

  /// No description provided for @leaveRequestsStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get leaveRequestsStartDate;

  /// No description provided for @leaveRequestsEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get leaveRequestsEndDate;

  /// No description provided for @leaveRequestsDateRange.
  ///
  /// In vi, this message translates to:
  /// **'{start} – {end}'**
  String leaveRequestsDateRange(String start, String end);

  /// No description provided for @leaveRequestsReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do xin nghỉ'**
  String get leaveRequestsReason;

  /// No description provided for @leaveRequestsReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Bé bị sốt nhẹ, gia đình xin phép cho bé nghỉ ở nhà theo dõi.'**
  String get leaveRequestsReasonHint;

  /// No description provided for @leaveRequestsReasonError.
  ///
  /// In vi, this message translates to:
  /// **'Lý do cần từ 5 đến 500 ký tự'**
  String get leaveRequestsReasonError;

  /// No description provided for @leaveRequestsDateOrderError.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu'**
  String get leaveRequestsDateOrderError;

  /// No description provided for @leaveRequestsNoSchoolDayError.
  ///
  /// In vi, this message translates to:
  /// **'Khoảng ngày cần có ít nhất một ngày học (Thứ Hai – Thứ Sáu)'**
  String get leaveRequestsNoSchoolDayError;

  /// No description provided for @leaveRequestsSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn xin nghỉ'**
  String get leaveRequestsSubmit;

  /// No description provided for @leaveRequestsSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn xin nghỉ tới nhà trường.'**
  String get leaveRequestsSubmitted;

  /// No description provided for @leaveRequestsRequester.
  ///
  /// In vi, this message translates to:
  /// **'Người gửi: {name}'**
  String leaveRequestsRequester(String name);

  /// No description provided for @leaveRequestsReviewSection.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi duyệt đơn'**
  String get leaveRequestsReviewSection;

  /// No description provided for @leaveRequestsReviewer.
  ///
  /// In vi, this message translates to:
  /// **'Người duyệt: {name}'**
  String leaveRequestsReviewer(String name);

  /// No description provided for @leaveRequestsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get leaveRequestsFilterAll;

  /// No description provided for @leaveRequestsTeacherReadOnlyHint.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên xem để nắm lịch nghỉ của lớp; việc duyệt đơn do Ban giám hiệu thực hiện.'**
  String get leaveRequestsTeacherReadOnlyHint;

  /// No description provided for @leaveRequestsMaxDaysError.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ tối đa 60 ngày học.'**
  String get leaveRequestsMaxDaysError;

  /// No description provided for @notificationsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notificationsTitle;

  /// No description provided for @notificationsFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get notificationsFilterAll;

  /// No description provided for @notificationsFilterUnread.
  ///
  /// In vi, this message translates to:
  /// **'Chưa đọc'**
  String get notificationsFilterUnread;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In vi, this message translates to:
  /// **'Đọc tất cả'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsAllMarkedRead.
  ///
  /// In vi, this message translates to:
  /// **'Đã đánh dấu tất cả thông báo là đã đọc.'**
  String get notificationsAllMarkedRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nào'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyUnreadTitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có thông báo chưa đọc'**
  String get notificationsEmptyUnreadTitle;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo mới từ nhà trường và lớp học sẽ hiển thị tại đây.'**
  String get notificationsEmptyMessage;

  /// No description provided for @notificationsDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết thông báo'**
  String get notificationsDetailTitle;

  /// No description provided for @nutritionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần'**
  String get nutritionTitle;

  /// No description provided for @nutritionWeekLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week}'**
  String nutritionWeekLabel(int week);

  /// No description provided for @nutritionDateRange.
  ///
  /// In vi, this message translates to:
  /// **'{start} – {end}'**
  String nutritionDateRange(String start, String end);

  /// No description provided for @nutritionEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thực đơn'**
  String get nutritionEmptyTitle;

  /// No description provided for @nutritionEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường chưa công bố thực đơn cho lớp này.'**
  String get nutritionEmptyMessage;

  /// No description provided for @nutritionEmptyDays.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn tuần này chưa có chi tiết món ăn theo ngày.'**
  String get nutritionEmptyDays;

  /// No description provided for @nutritionCalories.
  ///
  /// In vi, this message translates to:
  /// **'{calories} kcal'**
  String nutritionCalories(int calories);

  /// No description provided for @nutritionMealBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Bữa sáng'**
  String get nutritionMealBreakfast;

  /// No description provided for @nutritionMealMorningSnack.
  ///
  /// In vi, this message translates to:
  /// **'Bữa phụ sáng'**
  String get nutritionMealMorningSnack;

  /// No description provided for @nutritionMealLunch.
  ///
  /// In vi, this message translates to:
  /// **'Bữa trưa'**
  String get nutritionMealLunch;

  /// No description provided for @nutritionMealAfternoonSnack.
  ///
  /// In vi, this message translates to:
  /// **'Bữa xế chiều'**
  String get nutritionMealAfternoonSnack;

  /// No description provided for @nutritionLunchMain.
  ///
  /// In vi, this message translates to:
  /// **'Món mặn'**
  String get nutritionLunchMain;

  /// No description provided for @nutritionLunchStirFry.
  ///
  /// In vi, this message translates to:
  /// **'Món xào'**
  String get nutritionLunchStirFry;

  /// No description provided for @nutritionLunchSoup.
  ///
  /// In vi, this message translates to:
  /// **'Canh'**
  String get nutritionLunchSoup;

  /// No description provided for @nutritionLunchDessert.
  ///
  /// In vi, this message translates to:
  /// **'Tráng miệng'**
  String get nutritionLunchDessert;

  /// No description provided for @nutritionDayMonday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai'**
  String get nutritionDayMonday;

  /// No description provided for @nutritionDayTuesday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Ba'**
  String get nutritionDayTuesday;

  /// No description provided for @nutritionDayWednesday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Tư'**
  String get nutritionDayWednesday;

  /// No description provided for @nutritionDayThursday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Năm'**
  String get nutritionDayThursday;

  /// No description provided for @nutritionDayFriday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Sáu'**
  String get nutritionDayFriday;

  /// No description provided for @nutritionDaySaturday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Bảy'**
  String get nutritionDaySaturday;

  /// No description provided for @nutritionDietStandard.
  ///
  /// In vi, this message translates to:
  /// **'Tiêu chuẩn'**
  String get nutritionDietStandard;

  /// No description provided for @nutritionDietAllergyAdjusted.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh dị ứng'**
  String get nutritionDietAllergyAdjusted;

  /// No description provided for @nutritionDietMedical.
  ///
  /// In vi, this message translates to:
  /// **'Chế độ y tế'**
  String get nutritionDietMedical;

  /// No description provided for @nutritionDietCustom.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh'**
  String get nutritionDietCustom;

  /// No description provided for @nutritionDietaryAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng của lớp'**
  String get nutritionDietaryAlertsTitle;

  /// No description provided for @nutritionDietaryAlertsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} trẻ cần lưu ý'**
  String nutritionDietaryAlertsCount(int count);

  /// No description provided for @nutritionDietaryAlertsNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh nào khai báo dị ứng hoặc chế độ y tế đặc biệt.'**
  String get nutritionDietaryAlertsNone;

  /// No description provided for @nutritionBlockedAllergens.
  ///
  /// In vi, this message translates to:
  /// **'Dị nguyên cần tránh'**
  String get nutritionBlockedAllergens;

  /// No description provided for @nutritionMedicalReviewBadge.
  ///
  /// In vi, this message translates to:
  /// **'Cần lưu ý y tế'**
  String get nutritionMedicalReviewBadge;

  /// No description provided for @nutritionSeverityMild.
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ'**
  String get nutritionSeverityMild;

  /// No description provided for @nutritionSeverityModerate.
  ///
  /// In vi, this message translates to:
  /// **'Trung bình'**
  String get nutritionSeverityModerate;

  /// No description provided for @nutritionSeveritySevere.
  ///
  /// In vi, this message translates to:
  /// **'Nặng'**
  String get nutritionSeveritySevere;

  /// No description provided for @nutritionStatusPublished.
  ///
  /// In vi, this message translates to:
  /// **'Đã công bố'**
  String get nutritionStatusPublished;

  /// No description provided for @nutritionStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get nutritionStatusDraft;

  /// No description provided for @nutritionStatusPendingApproval.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get nutritionStatusPendingApproval;

  /// No description provided for @nutritionStatusArchived.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu trữ'**
  String get nutritionStatusArchived;

  /// No description provided for @nutritionServingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận suất ăn của lớp'**
  String get nutritionServingTitle;

  /// No description provided for @nutritionServingPlanned.
  ///
  /// In vi, this message translates to:
  /// **'Dự kiến: {count} suất'**
  String nutritionServingPlanned(int count);

  /// No description provided for @nutritionServingCooked.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã nấu: {count} suất'**
  String nutritionServingCooked(int count);

  /// No description provided for @nutritionServingDelivered.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã giao: {count} suất'**
  String nutritionServingDelivered(int count);

  /// No description provided for @nutritionServingReceived.
  ///
  /// In vi, this message translates to:
  /// **'Lớp đã nhận: {count} suất'**
  String nutritionServingReceived(int count);

  /// No description provided for @nutritionServingWaitingKitchen.
  ///
  /// In vi, this message translates to:
  /// **'Bếp chưa giao suất ăn cho lớp hôm nay.'**
  String get nutritionServingWaitingKitchen;

  /// No description provided for @nutritionServingReadyConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bếp đã giao suất — chờ giáo viên xác nhận.'**
  String get nutritionServingReadyConfirm;

  /// No description provided for @nutritionServingConfirmedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận nhận suất'**
  String get nutritionServingConfirmedBadge;

  /// No description provided for @nutritionServingConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận nhận suất'**
  String get nutritionServingConfirmAction;

  /// No description provided for @nutritionServingCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số suất thực nhận'**
  String get nutritionServingCountLabel;

  /// No description provided for @nutritionServingCountInvalid.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số nguyên từ 0 đến {max} suất bếp đã giao'**
  String nutritionServingCountInvalid(int max);

  /// No description provided for @nutritionServingNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (bắt buộc nếu lệch số suất)'**
  String get nutritionServingNoteLabel;

  /// No description provided for @nutritionServingNoteRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do khi số suất nhận khác số bếp giao'**
  String get nutritionServingNoteRequired;

  /// No description provided for @nutritionServingConfirmSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận nhận suất ăn cho lớp.'**
  String get nutritionServingConfirmSuccess;

  /// No description provided for @nutritionServingTodayOnly.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ xác nhận nhận suất cho ngày hôm nay.'**
  String get nutritionServingTodayOnly;

  /// No description provided for @parentHomeNotificationsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get parentHomeNotificationsTooltip;

  /// No description provided for @parentHomeUnreadCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} thông báo chưa đọc'**
  String parentHomeUnreadCount(int count);

  /// No description provided for @parentHomeAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh hôm nay'**
  String get parentHomeAttendanceTitle;

  /// No description provided for @parentHomeCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đến: {time}'**
  String parentHomeCheckIn(String time);

  /// No description provided for @parentHomeCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ về: {time}'**
  String parentHomeCheckOut(String time);

  /// No description provided for @parentHomeAttendanceEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu điểm danh hôm nay.'**
  String get parentHomeAttendanceEmpty;

  /// No description provided for @parentHomeCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc hôm nay'**
  String get parentHomeCareTitle;

  /// No description provided for @parentHomeCareEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên chưa cập nhật sổ chăm sóc hôm nay.'**
  String get parentHomeCareEmpty;

  /// No description provided for @parentHomeCareActivities.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get parentHomeCareActivities;

  /// No description provided for @parentHomeCareMeals.
  ///
  /// In vi, this message translates to:
  /// **'Bữa ăn'**
  String get parentHomeCareMeals;

  /// No description provided for @parentHomeCareSleep.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get parentHomeCareSleep;

  /// No description provided for @parentHomeCareHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get parentHomeCareHealth;

  /// No description provided for @parentHomeCarePrivateNote.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý riêng cho bé'**
  String get parentHomeCarePrivateNote;

  /// No description provided for @parentHomeMenuTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn hôm nay'**
  String get parentHomeMenuTitle;

  /// No description provided for @parentHomeMenuEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thực đơn cho hôm nay.'**
  String get parentHomeMenuEmpty;

  /// No description provided for @parentHomeMenuBreakfast.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get parentHomeMenuBreakfast;

  /// No description provided for @parentHomeMenuLunch.
  ///
  /// In vi, this message translates to:
  /// **'Trưa'**
  String get parentHomeMenuLunch;

  /// No description provided for @parentHomeMenuSnack.
  ///
  /// In vi, this message translates to:
  /// **'Xế'**
  String get parentHomeMenuSnack;

  /// No description provided for @parentHomeMenuCalories.
  ///
  /// In vi, this message translates to:
  /// **'{kcal} kcal'**
  String parentHomeMenuCalories(int kcal);

  /// No description provided for @parentHomeTuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí cần đóng'**
  String get parentHomeTuitionTitle;

  /// No description provided for @parentHomeTuitionAllPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất học phí'**
  String get parentHomeTuitionAllPaid;

  /// No description provided for @parentHomeTuitionEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn học phí.'**
  String get parentHomeTuitionEmpty;

  /// No description provided for @parentHomeTuitionUnpaidCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn chưa hoàn tất'**
  String parentHomeTuitionUnpaidCount(int count);

  /// No description provided for @parentHomeTuitionNearestDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn gần nhất: {date}'**
  String parentHomeTuitionNearestDue(String date);

  /// No description provided for @parentHomeAnnouncementsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp mới'**
  String get parentHomeAnnouncementsTitle;

  /// No description provided for @parentHomeAnnouncementsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo lớp mới.'**
  String get parentHomeAnnouncementsEmpty;

  /// No description provided for @parentHomeQuickAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy cập nhanh'**
  String get parentHomeQuickAccessTitle;

  /// No description provided for @parentHomeQuickLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ'**
  String get parentHomeQuickLeave;

  /// No description provided for @parentHomeQuickAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get parentHomeQuickAttendance;

  /// No description provided for @parentHomeQuickCare.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get parentHomeQuickCare;

  /// No description provided for @parentHomeQuickPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get parentHomeQuickPickups;

  /// No description provided for @parentHomeQuickMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get parentHomeQuickMenu;

  /// No description provided for @parentHomeQuickTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get parentHomeQuickTuition;

  /// No description provided for @parentHomeQuickHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get parentHomeQuickHealth;

  /// No description provided for @parentHomeQuickFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý'**
  String get parentHomeQuickFeedback;

  /// No description provided for @parentHomeChatTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Tin nhắn'**
  String get parentHomeChatTooltip;

  /// No description provided for @parentHomeTodayTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay của bé'**
  String get parentHomeTodayTitle;

  /// No description provided for @parentHomeSeeDetail.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết'**
  String get parentHomeSeeDetail;

  /// No description provided for @parentHomeArrivedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đến trường'**
  String get parentHomeArrivedLabel;

  /// No description provided for @parentHomeMealsShort.
  ///
  /// In vi, this message translates to:
  /// **'Ăn uống'**
  String get parentHomeMealsShort;

  /// No description provided for @parentHomeSleepShort.
  ///
  /// In vi, this message translates to:
  /// **'Giấc ngủ'**
  String get parentHomeSleepShort;

  /// No description provided for @parentHomeActivityShort.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get parentHomeActivityShort;

  /// No description provided for @parentHomeNotYetShort.
  ///
  /// In vi, this message translates to:
  /// **'Chưa ghi'**
  String get parentHomeNotYetShort;

  /// No description provided for @parentHomeExploreBannerLine1.
  ///
  /// In vi, this message translates to:
  /// **'Cùng bé khám phá'**
  String get parentHomeExploreBannerLine1;

  /// No description provided for @parentHomeExploreBannerLine2.
  ///
  /// In vi, this message translates to:
  /// **'mỗi ngày tại Hoa Nắng'**
  String get parentHomeExploreBannerLine2;

  /// No description provided for @parentHomeUnverifiedBadge.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh'**
  String get parentHomeUnverifiedBadge;

  /// No description provided for @parentHomeUnverifiedAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác minh trạng thái điểm danh'**
  String get parentHomeUnverifiedAttendanceTitle;

  /// No description provided for @parentHomeUnverifiedAttendanceBody.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được điểm danh hôm nay — vui lòng thử lại'**
  String get parentHomeUnverifiedAttendanceBody;

  /// No description provided for @parentHomeUnverifiedCareBody.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được nhật ký hôm nay — vui lòng thử lại'**
  String get parentHomeUnverifiedCareBody;

  /// No description provided for @parentHomeLoadErrorBadge.
  ///
  /// In vi, this message translates to:
  /// **'Lỗi tải dữ liệu'**
  String get parentHomeLoadErrorBadge;

  /// No description provided for @parentHomeQuickProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé'**
  String get parentHomeQuickProfile;

  /// No description provided for @parentHomeQuickHealthGrowth.
  ///
  /// In vi, this message translates to:
  /// **'Y tế & Cân đo'**
  String get parentHomeQuickHealthGrowth;

  /// No description provided for @parentHomeQuickSchoolFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý trường'**
  String get parentHomeQuickSchoolFeedback;

  /// No description provided for @personalProfileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get personalProfileTitle;

  /// No description provided for @personalProfileEditAction.
  ///
  /// In vi, this message translates to:
  /// **'Chỉnh sửa hồ sơ'**
  String get personalProfileEditAction;

  /// No description provided for @personalProfileEditTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật hồ sơ cá nhân'**
  String get personalProfileEditTitle;

  /// No description provided for @personalProfileSaveSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu cập nhật hồ sơ cá nhân.'**
  String get personalProfileSaveSuccess;

  /// No description provided for @personalProfileSectionBasic.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin cá nhân'**
  String get personalProfileSectionBasic;

  /// No description provided for @personalProfileSectionFamily.
  ///
  /// In vi, this message translates to:
  /// **'Gia đình & liên hệ khẩn cấp'**
  String get personalProfileSectionFamily;

  /// No description provided for @personalProfileSectionWork.
  ///
  /// In vi, this message translates to:
  /// **'Công tác & hợp đồng'**
  String get personalProfileSectionWork;

  /// No description provided for @personalProfileSectionLegal.
  ///
  /// In vi, this message translates to:
  /// **'Giấy tờ pháp lý & bảo hiểm'**
  String get personalProfileSectionLegal;

  /// No description provided for @personalProfileSectionBank.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản ngân hàng & lương'**
  String get personalProfileSectionBank;

  /// No description provided for @personalProfileSectionClasses.
  ///
  /// In vi, this message translates to:
  /// **'Lớp phụ trách'**
  String get personalProfileSectionClasses;

  /// No description provided for @personalProfileSectionChildren.
  ///
  /// In vi, this message translates to:
  /// **'Con đang theo học'**
  String get personalProfileSectionChildren;

  /// No description provided for @personalProfileFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get personalProfileFullName;

  /// No description provided for @personalProfileGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get personalProfileGender;

  /// No description provided for @personalProfileGenderMale.
  ///
  /// In vi, this message translates to:
  /// **'Nam'**
  String get personalProfileGenderMale;

  /// No description provided for @personalProfileGenderFemale.
  ///
  /// In vi, this message translates to:
  /// **'Nữ'**
  String get personalProfileGenderFemale;

  /// No description provided for @personalProfileGenderOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get personalProfileGenderOther;

  /// No description provided for @personalProfileBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get personalProfileBirthDate;

  /// No description provided for @personalProfileAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ hiện tại'**
  String get personalProfileAddress;

  /// No description provided for @personalProfileHometown.
  ///
  /// In vi, this message translates to:
  /// **'Quê quán'**
  String get personalProfileHometown;

  /// No description provided for @personalProfileEthnicity.
  ///
  /// In vi, this message translates to:
  /// **'Dân tộc'**
  String get personalProfileEthnicity;

  /// No description provided for @personalProfileIdCard.
  ///
  /// In vi, this message translates to:
  /// **'Số CCCD / CMND'**
  String get personalProfileIdCard;

  /// No description provided for @personalProfileIdCardDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày cấp CCCD'**
  String get personalProfileIdCardDate;

  /// No description provided for @personalProfileIdCardPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi cấp CCCD'**
  String get personalProfileIdCardPlace;

  /// No description provided for @personalProfileTaxCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã số thuế'**
  String get personalProfileTaxCode;

  /// No description provided for @personalProfileSocialInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Số sổ BHXH'**
  String get personalProfileSocialInsurance;

  /// No description provided for @personalProfileLegalReadOnlyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin pháp lý và bằng cấp do bộ phận Nhân sự quản lý, không tự chỉnh sửa tại đây.'**
  String get personalProfileLegalReadOnlyNote;

  /// No description provided for @personalProfileMaritalStatus.
  ///
  /// In vi, this message translates to:
  /// **'Tình trạng hôn nhân'**
  String get personalProfileMaritalStatus;

  /// No description provided for @personalProfileSpouseName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên vợ / chồng'**
  String get personalProfileSpouseName;

  /// No description provided for @personalProfileSpousePhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT vợ / chồng'**
  String get personalProfileSpousePhone;

  /// No description provided for @personalProfileChildrenCount.
  ///
  /// In vi, this message translates to:
  /// **'Số con'**
  String get personalProfileChildrenCount;

  /// No description provided for @personalProfileEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ khẩn cấp'**
  String get personalProfileEmergencyName;

  /// No description provided for @personalProfileEmergencyRelation.
  ///
  /// In vi, this message translates to:
  /// **'Mối quan hệ'**
  String get personalProfileEmergencyRelation;

  /// No description provided for @personalProfileEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'SĐT liên hệ khẩn cấp'**
  String get personalProfileEmergencyPhone;

  /// No description provided for @personalProfileFamilyNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú gia đình'**
  String get personalProfileFamilyNote;

  /// No description provided for @personalProfileEmployeeCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhân sự'**
  String get personalProfileEmployeeCode;

  /// No description provided for @personalProfilePosition.
  ///
  /// In vi, this message translates to:
  /// **'Chức danh'**
  String get personalProfilePosition;

  /// No description provided for @personalProfileDepartment.
  ///
  /// In vi, this message translates to:
  /// **'Phòng ban / Tổ'**
  String get personalProfileDepartment;

  /// No description provided for @personalProfileCampus.
  ///
  /// In vi, this message translates to:
  /// **'Cơ sở'**
  String get personalProfileCampus;

  /// No description provided for @personalProfileContract.
  ///
  /// In vi, this message translates to:
  /// **'Hợp đồng'**
  String get personalProfileContract;

  /// No description provided for @personalProfileQualification.
  ///
  /// In vi, this message translates to:
  /// **'Trình độ chuyên môn'**
  String get personalProfileQualification;

  /// No description provided for @personalProfileBankName.
  ///
  /// In vi, this message translates to:
  /// **'Ngân hàng'**
  String get personalProfileBankName;

  /// No description provided for @personalProfileBankAccount.
  ///
  /// In vi, this message translates to:
  /// **'Số tài khoản'**
  String get personalProfileBankAccount;

  /// No description provided for @personalProfileBankHolder.
  ///
  /// In vi, this message translates to:
  /// **'Chủ tài khoản'**
  String get personalProfileBankHolder;

  /// No description provided for @personalProfileBaseSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get personalProfileBaseSalary;

  /// No description provided for @personalProfileErrorFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên phải từ 2 đến 120 ký tự.'**
  String get personalProfileErrorFullName;

  /// No description provided for @personalProfileErrorPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại chưa đúng định dạng (8–20 ký tự).'**
  String get personalProfileErrorPhone;

  /// No description provided for @personalProfileErrorEmail.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ email chưa đúng định dạng.'**
  String get personalProfileErrorEmail;

  /// No description provided for @personalProfileErrorBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh không hợp lệ hoặc nằm trong tương lai.'**
  String get personalProfileErrorBirthDate;

  /// No description provided for @pickupsParentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón trẻ'**
  String get pickupsParentTitle;

  /// No description provided for @pickupsTeacherTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao trả trẻ'**
  String get pickupsTeacherTitle;

  /// No description provided for @pickupsCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký người đón'**
  String get pickupsCreateTitle;

  /// No description provided for @pickupsAuthorizedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get pickupsAuthorizedTitle;

  /// No description provided for @pickupsAuthorizedEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có người được ủy quyền đón bé trong hồ sơ.'**
  String get pickupsAuthorizedEmpty;

  /// No description provided for @pickupsAuthorizedGuide.
  ///
  /// In vi, this message translates to:
  /// **'Để thêm hoặc chỉnh sửa người được phép đón bé, vui lòng gửi yêu cầu cập nhật hồ sơ tới nhà trường.'**
  String get pickupsAuthorizedGuide;

  /// No description provided for @pickupsRequestChangePickers.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu đổi danh sách đón'**
  String get pickupsRequestChangePickers;

  /// No description provided for @pickupsPickersLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách người được phép đón'**
  String get pickupsPickersLoadError;

  /// No description provided for @pickupsRecordsLoadError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được lịch đón trẻ'**
  String get pickupsRecordsLoadError;

  /// No description provided for @pickupsSectionUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay / Sắp tới'**
  String get pickupsSectionUpcoming;

  /// No description provided for @pickupsSectionHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get pickupsSectionHistory;

  /// No description provided for @pickupsUpcomingEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có lịch đón đang chờ trong ngày đã chọn.'**
  String get pickupsUpcomingEmpty;

  /// No description provided for @pickupsHistoryEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch sử bàn giao hoặc lịch đã hủy trong ngày đã chọn.'**
  String get pickupsHistoryEmpty;

  /// No description provided for @pickupsRegisterAction.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký người đón'**
  String get pickupsRegisterAction;

  /// No description provided for @pickupsTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Ngày mai'**
  String get pickupsTomorrow;

  /// No description provided for @pickupsPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ngày'**
  String get pickupsPickDate;

  /// No description provided for @pickupsDateLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đón'**
  String get pickupsDateLabel;

  /// No description provided for @pickupsExpectedTimeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giờ dự kiến (không bắt buộc)'**
  String get pickupsExpectedTimeLabel;

  /// No description provided for @pickupsExpectedTimeHint.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ dự kiến'**
  String get pickupsExpectedTimeHint;

  /// No description provided for @pickupsClearTime.
  ///
  /// In vi, this message translates to:
  /// **'Xóa giờ'**
  String get pickupsClearTime;

  /// No description provided for @pickupsPickerLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người đón'**
  String get pickupsPickerLabel;

  /// No description provided for @pickupsSelectPickerPrompt.
  ///
  /// In vi, this message translates to:
  /// **'Chọn người được ủy quyền đón bé'**
  String get pickupsSelectPickerPrompt;

  /// No description provided for @pickupsNoteLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú cho giáo viên'**
  String get pickupsNoteLabel;

  /// No description provided for @pickupsNoteHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Đón tại cổng chính (tối đa 500 ký tự)'**
  String get pickupsNoteHint;

  /// No description provided for @pickupsSubmitCreate.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đăng ký đón'**
  String get pickupsSubmitCreate;

  /// No description provided for @pickupsCreateSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã đăng ký người đón trẻ thành công.'**
  String get pickupsCreateSuccess;

  /// No description provided for @pickupsCancelAction.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lịch đón'**
  String get pickupsCancelAction;

  /// No description provided for @pickupsCancelTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hủy lịch đón trẻ?'**
  String get pickupsCancelTitle;

  /// No description provided for @pickupsCancelMessage.
  ///
  /// In vi, this message translates to:
  /// **'Nhà trường sẽ nhận được thông báo hủy lịch đón này.'**
  String get pickupsCancelMessage;

  /// No description provided for @pickupsCancelReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hủy lịch'**
  String get pickupsCancelReasonLabel;

  /// No description provided for @pickupsCancelSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy lịch đón trẻ.'**
  String get pickupsCancelSuccess;

  /// No description provided for @pickupsConfirmedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người bàn giao'**
  String get pickupsConfirmedBy;

  /// No description provided for @pickupsConfirmedAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian bàn giao'**
  String get pickupsConfirmedAt;

  /// No description provided for @pickupsCancellationReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hủy'**
  String get pickupsCancellationReason;

  /// No description provided for @pickupsSummaryTotal.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số lớp'**
  String get pickupsSummaryTotal;

  /// No description provided for @pickupsSummaryPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get pickupsSummaryPresent;

  /// No description provided for @pickupsSummaryDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get pickupsSummaryDeparted;

  /// No description provided for @pickupsSummaryWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get pickupsSummaryWaiting;

  /// No description provided for @pickupsFilterWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ'**
  String get pickupsFilterWaiting;

  /// No description provided for @pickupsFilterUnmarked.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh'**
  String get pickupsFilterUnmarked;

  /// No description provided for @pickupsFilterDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get pickupsFilterDeparted;

  /// No description provided for @pickupsFilterAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get pickupsFilterAbsent;

  /// No description provided for @pickupsUnmarkedNotice.
  ///
  /// In vi, this message translates to:
  /// **'Có {count} học sinh chưa điểm danh hôm nay — xem mục \"Chưa điểm danh\" để đối chiếu trước khi bàn giao.'**
  String pickupsUnmarkedNotice(int count);

  /// No description provided for @pickupsSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm tên hoặc mã học sinh'**
  String get pickupsSearchHint;

  /// No description provided for @pickupsScheduledBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lịch: {name}'**
  String pickupsScheduledBadge(String name);

  /// No description provided for @pickupsDepartedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người đón: {name}'**
  String pickupsDepartedBy(String name);

  /// No description provided for @pickupsHandoverAction.
  ///
  /// In vi, this message translates to:
  /// **'Bàn giao'**
  String get pickupsHandoverAction;

  /// No description provided for @pickupsHandoverSheetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao trẻ'**
  String get pickupsHandoverSheetTitle;

  /// No description provided for @pickupsScheduledOptionLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phụ huynh đã đăng ký'**
  String get pickupsScheduledOptionLabel;

  /// No description provided for @pickupsOtherPickersLabel.
  ///
  /// In vi, this message translates to:
  /// **'Người đón trong hồ sơ bé'**
  String get pickupsOtherPickersLabel;

  /// No description provided for @pickupsNoPickerOptions.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé chưa có thông tin người đón.'**
  String get pickupsNoPickerOptions;

  /// No description provided for @pickupsVerifyIdentityLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu danh tính người đón'**
  String get pickupsVerifyIdentityLabel;

  /// No description provided for @pickupsVerifyIdentityHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc xác nhận đã kiểm tra trực tiếp người đón trước khi bàn giao bé.'**
  String get pickupsVerifyIdentityHelp;

  /// No description provided for @pickupsPhotoComparedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu ảnh người đón'**
  String get pickupsPhotoComparedLabel;

  /// No description provided for @pickupsVehicleComparedLabel.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối chiếu phương tiện / biển số'**
  String get pickupsVehicleComparedLabel;

  /// No description provided for @pickupsVehicleInfo.
  ///
  /// In vi, this message translates to:
  /// **'Phương tiện: {info}'**
  String pickupsVehicleInfo(String info);

  /// No description provided for @pickupsRequiredByProfile.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc theo hồ sơ người đón'**
  String get pickupsRequiredByProfile;

  /// No description provided for @pickupsConfirmHandoverButton.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao'**
  String get pickupsConfirmHandoverButton;

  /// No description provided for @pickupsHandoverSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận bàn giao trẻ.'**
  String get pickupsHandoverSuccess;

  /// No description provided for @pickupsAbsentWarningBanner.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh đang được điểm danh vắng hôm nay. Hãy kiểm tra kỹ trước khi bàn giao.'**
  String get pickupsAbsentWarningBanner;

  /// No description provided for @pickupsAbsentConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh đang điểm danh vắng'**
  String get pickupsAbsentConfirmTitle;

  /// No description provided for @pickupsAbsentConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'{name} đang được điểm danh vắng mặt hôm nay. Bạn có chắc chắn bé có đến lớp và muốn xác nhận bàn giao ngoại lệ không?'**
  String pickupsAbsentConfirmMessage(String name);

  /// No description provided for @pickupsAbsentConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bàn giao ngoại lệ'**
  String get pickupsAbsentConfirmAction;

  /// No description provided for @pickupsUndoAction.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác'**
  String get pickupsUndoAction;

  /// No description provided for @pickupsUndoTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tác bàn giao trẻ?'**
  String get pickupsUndoTitle;

  /// No description provided for @pickupsUndoMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bắt buộc nhập lý do hoàn tác (ví dụ: bấm nhầm học sinh hoặc nhầm người đón). Phụ huynh sẽ nhận thông báo đính chính.'**
  String get pickupsUndoMessage;

  /// No description provided for @pickupsUndoReasonLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lý do hoàn tác (bắt buộc)'**
  String get pickupsUndoReasonLabel;

  /// No description provided for @pickupsUndoSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tác bàn giao trẻ.'**
  String get pickupsUndoSuccess;

  /// No description provided for @pickupsUnknownOutcomeMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả bàn giao do lỗi kết nối. Vui lòng tải lại danh sách để kiểm tra trước khi thao tác lại.'**
  String get pickupsUnknownOutcomeMessage;

  /// No description provided for @pickupsReloadCheck.
  ///
  /// In vi, this message translates to:
  /// **'Tải lại kiểm tra'**
  String get pickupsReloadCheck;

  /// No description provided for @pickupsRosterEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có học sinh nào trong mục này.'**
  String get pickupsRosterEmpty;

  /// No description provided for @pickupsNoChildSelected.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông tin bé để xem lịch đón.'**
  String get pickupsNoChildSelected;

  /// No description provided for @pickupsNoClassAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa được phân công lớp nào.'**
  String get pickupsNoClassAssigned;

  /// No description provided for @pickupsErrorPickerRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng chọn người được phép đón trẻ.'**
  String get pickupsErrorPickerRequired;

  /// No description provided for @pickupsErrorPastDate.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ có thể đăng ký lịch đón từ hôm nay trở đi.'**
  String get pickupsErrorPastDate;

  /// No description provided for @pickupsErrorInvalidTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ dự kiến phải có định dạng HH:mm.'**
  String get pickupsErrorInvalidTime;

  /// No description provided for @pickupsErrorNoteTooLong.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú tối đa 500 ký tự.'**
  String get pickupsErrorNoteTooLong;

  /// No description provided for @pickupsErrorIdentityRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng tích xác nhận đã đối chiếu danh tính người đón.'**
  String get pickupsErrorIdentityRequired;

  /// No description provided for @pickupsErrorUndoReasonRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập lý do hoàn tác bàn giao.'**
  String get pickupsErrorUndoReasonRequired;

  /// No description provided for @pickupsPickerPhotoLabel.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh người đón đã đăng ký'**
  String get pickupsPickerPhotoLabel;

  /// No description provided for @pickupsPickerNoPhoto.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có ảnh đăng ký — đối chiếu giấy tờ tùy thân.'**
  String get pickupsPickerNoPhoto;

  /// No description provided for @pickupsPickerPhotoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được ảnh — vui lòng đối chiếu giấy tờ tùy thân.'**
  String get pickupsPickerPhotoFailed;

  /// No description provided for @pickupsConflictReloaded.
  ///
  /// In vi, this message translates to:
  /// **'Trạng thái bàn giao đã thay đổi trên thiết bị khác. Danh sách vừa được tải lại.'**
  String get pickupsConflictReloaded;

  /// No description provided for @pickupsUpcomingSection.
  ///
  /// In vi, this message translates to:
  /// **'Lịch đón sắp tới (hôm nay & ngày mai)'**
  String get pickupsUpcomingSection;

  /// No description provided for @pickupsOtpTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón hộ qua mã OTP'**
  String get pickupsOtpTitle;

  /// No description provided for @pickupsOtpSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP 6 số tới phụ huynh để xác minh người đón chưa có trong danh sách.'**
  String get pickupsOtpSubtitle;

  /// No description provided for @pickupsOtpPickerName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón hộ'**
  String get pickupsOtpPickerName;

  /// No description provided for @pickupsOtpPickerPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người đón hộ'**
  String get pickupsOtpPickerPhone;

  /// No description provided for @pickupsOtpRelationship.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ với bé'**
  String get pickupsOtpRelationship;

  /// No description provided for @pickupsOtpIdLast4.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD (không bắt buộc)'**
  String get pickupsOtpIdLast4;

  /// No description provided for @pickupsOtpSendAction.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã OTP tới phụ huynh'**
  String get pickupsOtpSendAction;

  /// No description provided for @pickupsOtpSentHint.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi mã OTP tới phụ huynh (SĐT đuôi {last4}, hiệu lực tới {expiry}). Nhập 6 số phụ huynh cung cấp.'**
  String pickupsOtpSentHint(String last4, String expiry);

  /// No description provided for @pickupsOtpCodeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP 6 chữ số'**
  String get pickupsOtpCodeLabel;

  /// No description provided for @pickupsOtpVerifyAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác minh OTP'**
  String get pickupsOtpVerifyAction;

  /// No description provided for @pickupsOtpVerifiedSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh OTP đón hộ. Chọn học sinh để hoàn tất bàn giao.'**
  String get pickupsOtpVerifiedSuccess;

  /// No description provided for @pickupsOtpErrorName.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập họ tên người đón hộ hợp lệ.'**
  String get pickupsOtpErrorName;

  /// No description provided for @pickupsOtpErrorPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại người đón hộ chưa hợp lệ (8–20 ký tự).'**
  String get pickupsOtpErrorPhone;

  /// No description provided for @pickupsOtpErrorIdLast4.
  ///
  /// In vi, this message translates to:
  /// **'4 số cuối CCCD phải gồm đúng 4 chữ số.'**
  String get pickupsOtpErrorIdLast4;

  /// No description provided for @pickupsOtpErrorCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP phải gồm đúng 6 chữ số.'**
  String get pickupsOtpErrorCode;

  /// No description provided for @pickupsOtpChangeStudent.
  ///
  /// In vi, this message translates to:
  /// **'Đổi học sinh'**
  String get pickupsOtpChangeStudent;

  /// No description provided for @pickupsOtpSearchEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy học sinh phù hợp.'**
  String get pickupsOtpSearchEmpty;

  /// No description provided for @pickupsOtpLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm học sinh'**
  String get pickupsOtpLoadMore;

  /// No description provided for @pickupsOtpCountdown.
  ///
  /// In vi, this message translates to:
  /// **'Còn hiệu lực: {remaining}'**
  String pickupsOtpCountdown(String remaining);

  /// No description provided for @pickupsOtpExpired.
  ///
  /// In vi, this message translates to:
  /// **'Mã OTP đã hết hạn. Vui lòng quay lại để gửi mã mới.'**
  String get pickupsOtpExpired;

  /// No description provided for @pickupsOtpHandoverSeparationNotice.
  ///
  /// In vi, this message translates to:
  /// **'Lưu ý: Xác minh OTP chỉ tạo lịch đón hộ (Đã đăng ký). Sau khi xác minh, giáo viên vẫn cần xác nhận bàn giao trẻ trên danh sách lớp.'**
  String get pickupsOtpHandoverSeparationNotice;

  /// No description provided for @pickupsOtpUnknownOutcome.
  ///
  /// In vi, this message translates to:
  /// **'Chưa rõ kết quả gửi/xác minh OTP do lỗi kết nối. Hãy kiểm tra với phụ huynh hoặc tải lại danh sách lớp trước khi gửi lại.'**
  String get pickupsOtpUnknownOutcome;

  /// No description provided for @profileReqTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get profileReqTitle;

  /// No description provided for @profileReqCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu cập nhật'**
  String get profileReqCreateTitle;

  /// No description provided for @profileReqNewButton.
  ///
  /// In vi, this message translates to:
  /// **'Tạo yêu cầu'**
  String get profileReqNewButton;

  /// No description provided for @profileReqEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có yêu cầu nào'**
  String get profileReqEmptyTitle;

  /// No description provided for @profileReqEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Khi cần cập nhật địa chỉ, dị ứng, liên hệ khẩn cấp hoặc người đón, bạn có thể gửi yêu cầu để nhà trường duyệt.'**
  String get profileReqEmptyMessage;

  /// No description provided for @profileReqChangesHeader.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin đề nghị thay đổi'**
  String get profileReqChangesHeader;

  /// No description provided for @profileReqReviewNote.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi nhà trường'**
  String get profileReqReviewNote;

  /// No description provided for @profileReqPrefillWarning.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được hồ sơ hiện tại. Bạn vẫn có thể nhập thông tin cần cập nhật.'**
  String get profileReqPrefillWarning;

  /// No description provided for @profileReqFormIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ các mục bạn chỉnh sửa mới được gửi tới nhà trường phê duyệt.'**
  String get profileReqFormIntro;

  /// No description provided for @profileReqAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get profileReqAddress;

  /// No description provided for @profileReqBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get profileReqBloodType;

  /// No description provided for @profileReqBloodTypeUnset.
  ///
  /// In vi, this message translates to:
  /// **'Chưa xác định'**
  String get profileReqBloodTypeUnset;

  /// No description provided for @profileReqAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách dị ứng'**
  String get profileReqAllergies;

  /// No description provided for @profileReqAllergiesHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập các dị nguyên, ngăn cách bằng dấu phẩy (vd: Tôm, Sữa bò)'**
  String get profileReqAllergiesHint;

  /// No description provided for @profileReqDisease.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền / lưu ý y tế'**
  String get profileReqDisease;

  /// No description provided for @profileReqDiseaseHint.
  ///
  /// In vi, this message translates to:
  /// **'Mô tả ngắn nếu có bệnh nền cần nhà trường lưu ý'**
  String get profileReqDiseaseHint;

  /// No description provided for @profileReqEmergencySection.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get profileReqEmergencySection;

  /// No description provided for @profileReqEmergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người liên hệ'**
  String get profileReqEmergencyName;

  /// No description provided for @profileReqEmergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại khẩn cấp'**
  String get profileReqEmergencyPhone;

  /// No description provided for @profileReqPickersSection.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get profileReqPickersSection;

  /// No description provided for @profileReqAddPicker.
  ///
  /// In vi, this message translates to:
  /// **'Thêm người đón'**
  String get profileReqAddPicker;

  /// No description provided for @profileReqRemovePicker.
  ///
  /// In vi, this message translates to:
  /// **'Xóa người đón'**
  String get profileReqRemovePicker;

  /// No description provided for @profileReqPickerName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên người đón'**
  String get profileReqPickerName;

  /// No description provided for @profileReqPickerPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get profileReqPickerPhone;

  /// No description provided for @profileReqPickerRelation.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ (Bố, Mẹ, Ông, Bà…)'**
  String get profileReqPickerRelation;

  /// No description provided for @profileReqSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi yêu cầu duyệt'**
  String get profileReqSubmit;

  /// No description provided for @profileReqSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi yêu cầu cập nhật hồ sơ. Nhà trường sẽ phê duyệt trước khi áp dụng.'**
  String get profileReqSubmitSuccess;

  /// No description provided for @profileReqNoChangesError.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa thay đổi thông tin nào so với hồ sơ hiện tại.'**
  String get profileReqNoChangesError;

  /// No description provided for @profileReqInvalidPickerError.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi người được phép đón cần có họ tên hợp lệ (tối đa 10 người).'**
  String get profileReqInvalidPickerError;

  /// No description provided for @profileReqFieldFullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get profileReqFieldFullName;

  /// No description provided for @profileReqFieldBirthDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get profileReqFieldBirthDate;

  /// No description provided for @profileReqFieldGender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get profileReqFieldGender;

  /// No description provided for @profileReqFieldAddress.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get profileReqFieldAddress;

  /// No description provided for @profileReqFieldNationality.
  ///
  /// In vi, this message translates to:
  /// **'Quốc tịch'**
  String get profileReqFieldNationality;

  /// No description provided for @profileReqFieldEthnicity.
  ///
  /// In vi, this message translates to:
  /// **'Dân tộc'**
  String get profileReqFieldEthnicity;

  /// No description provided for @profileReqFieldBirthPlace.
  ///
  /// In vi, this message translates to:
  /// **'Nơi sinh'**
  String get profileReqFieldBirthPlace;

  /// No description provided for @profileReqFieldHealthInsuranceCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã BHYT'**
  String get profileReqFieldHealthInsuranceCode;

  /// No description provided for @profileReqFieldBloodType.
  ///
  /// In vi, this message translates to:
  /// **'Nhóm máu'**
  String get profileReqFieldBloodType;

  /// No description provided for @profileReqFieldAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng'**
  String get profileReqFieldAllergies;

  /// No description provided for @profileReqFieldDisease.
  ///
  /// In vi, this message translates to:
  /// **'Bệnh nền'**
  String get profileReqFieldDisease;

  /// No description provided for @profileReqFieldEmergencyContact.
  ///
  /// In vi, this message translates to:
  /// **'Liên hệ khẩn cấp'**
  String get profileReqFieldEmergencyContact;

  /// No description provided for @profileReqFieldAuthorizedPickers.
  ///
  /// In vi, this message translates to:
  /// **'Người được phép đón'**
  String get profileReqFieldAuthorizedPickers;

  /// No description provided for @profileReqPickerVehicleType.
  ///
  /// In vi, this message translates to:
  /// **'Loại phương tiện'**
  String get profileReqPickerVehicleType;

  /// No description provided for @profileReqPickerVehiclePlate.
  ///
  /// In vi, this message translates to:
  /// **'Biển số xe'**
  String get profileReqPickerVehiclePlate;

  /// No description provided for @settingsRoleParent.
  ///
  /// In vi, this message translates to:
  /// **'Phụ huynh'**
  String get settingsRoleParent;

  /// No description provided for @settingsRoleTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get settingsRoleTeacher;

  /// No description provided for @settingsUsernameLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tên đăng nhập'**
  String get settingsUsernameLabel;

  /// No description provided for @settingsPhoneLabel.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get settingsPhoneLabel;

  /// No description provided for @settingsEmailLabel.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get settingsEmailLabel;

  /// No description provided for @settingsSchoolLabel.
  ///
  /// In vi, this message translates to:
  /// **'Trường'**
  String get settingsSchoolLabel;

  /// No description provided for @settingsSectionParent.
  ///
  /// In vi, this message translates to:
  /// **'Tiện ích phụ huynh'**
  String get settingsSectionParent;

  /// No description provided for @settingsSectionTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Công việc giáo viên'**
  String get settingsSectionTeacher;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt ứng dụng'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionSecuritySupport.
  ///
  /// In vi, this message translates to:
  /// **'Bảo mật & hỗ trợ'**
  String get settingsSectionSecuritySupport;

  /// No description provided for @settingsPersonalProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ cá nhân'**
  String get settingsPersonalProfile;

  /// No description provided for @settingsChildProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ bé'**
  String get settingsChildProfile;

  /// No description provided for @settingsChildHealth.
  ///
  /// In vi, this message translates to:
  /// **'Sức khỏe'**
  String get settingsChildHealth;

  /// No description provided for @settingsProfileRequests.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu cập nhật hồ sơ'**
  String get settingsProfileRequests;

  /// No description provided for @settingsFeedback.
  ///
  /// In vi, this message translates to:
  /// **'Góp ý nhà trường'**
  String get settingsFeedback;

  /// No description provided for @settingsTuition.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get settingsTuition;

  /// No description provided for @settingsNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get settingsNotifications;

  /// No description provided for @settingsClassAnnouncements.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get settingsClassAnnouncements;

  /// No description provided for @settingsTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get settingsTimekeeping;

  /// No description provided for @settingsSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get settingsSchedule;

  /// No description provided for @settingsTimesheets.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công cần xác nhận'**
  String get settingsTimesheets;

  /// No description provided for @settingsPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get settingsPayroll;

  /// No description provided for @settingsStaffLeave.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ cá nhân'**
  String get settingsStaffLeave;

  /// No description provided for @settingsInternalNotices.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get settingsInternalNotices;

  /// No description provided for @settingsTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo hệ thống'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVi;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsHaptics.
  ///
  /// In vi, this message translates to:
  /// **'Rung phản hồi'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Rung nhẹ khi xác nhận thao tác'**
  String get settingsHapticsSubtitle;

  /// No description provided for @settingsPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsPrivacy;

  /// No description provided for @settingsSupport.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & liên hệ nhà trường'**
  String get settingsSupport;

  /// No description provided for @settingsSupportMessage.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng liên hệ trực tiếp văn phòng hoặc ban quản lý nhà trường khi cần hỗ trợ tài khoản, hồ sơ học sinh hoặc học phí.'**
  String get settingsSupportMessage;

  /// No description provided for @settingsSupportSchool.
  ///
  /// In vi, this message translates to:
  /// **'Đơn vị: {name} ({code})'**
  String settingsSupportSchool(String name, String code);

  /// No description provided for @settingsAppVersion.
  ///
  /// In vi, this message translates to:
  /// **'Phiên bản {version}'**
  String settingsAppVersion(String version);

  /// No description provided for @settingsPrivacyIntro.
  ///
  /// In vi, this message translates to:
  /// **'Ứng dụng chỉ hiển thị dữ liệu thuộc phạm vi tài khoản và trường của bạn do hệ thống nhà trường quản lý.'**
  String get settingsPrivacyIntro;

  /// No description provided for @settingsPrivacyStorageTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu lưu trên thiết bị'**
  String get settingsPrivacyStorageTitle;

  /// No description provided for @settingsPrivacyStorageBody.
  ///
  /// In vi, this message translates to:
  /// **'Thiết bị chỉ lưu phiên đăng nhập trong kho bảo mật của hệ điều hành và các tùy chọn hiển thị (giao diện, ngôn ngữ, rung phản hồi).'**
  String get settingsPrivacyStorageBody;

  /// No description provided for @settingsPrivacyNoCacheTitle.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu nhạy cảm không lưu xuống đĩa'**
  String get settingsPrivacyNoCacheTitle;

  /// No description provided for @settingsPrivacyNoCacheBody.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh, thông tin sức khỏe, tin nhắn trao đổi và dữ liệu học phí không được lưu trữ lâu dài trên máy và sẽ được xóa khỏi bộ nhớ khi bạn đăng xuất.'**
  String get settingsPrivacyNoCacheBody;

  /// No description provided for @settingsPrivacyAccessTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm soát quyền truy cập'**
  String get settingsPrivacyAccessTitle;

  /// No description provided for @settingsPrivacyAccessBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi yêu cầu dữ liệu đều được máy chủ nhà trường xác thực theo vai trò và phạm vi học sinh/lớp được phân công. Ứng dụng không thu thập dữ liệu quảng cáo và không thực hiện thanh toán trực tuyến.'**
  String get settingsPrivacyAccessBody;

  /// No description provided for @settingsPrivacyContactTitle.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu chỉnh sửa hoặc hỗ trợ'**
  String get settingsPrivacyContactTitle;

  /// No description provided for @settingsPrivacyContactBody.
  ///
  /// In vi, this message translates to:
  /// **'Khi cần cập nhật quyền truy cập, cấp lại mật khẩu hoặc xóa tài khoản, vui lòng liên hệ trực tiếp văn phòng nhà trường.'**
  String get settingsPrivacyContactBody;

  /// No description provided for @settingsPrivacyDeletionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quyền dữ liệu & xóa tài khoản'**
  String get settingsPrivacyDeletionTitle;

  /// No description provided for @settingsPrivacyDeletionBody.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản người lớn (phụ huynh, giáo viên, nhân sự) do nhà trường cấp có thể yêu cầu khóa hoặc xóa qua văn phòng nhà trường hoặc đường dẫn xóa tài khoản chính thức. Hồ sơ học sinh, điểm danh và sức khỏe do nhà trường quản lý theo quy định lưu trữ giáo dục và không tự động bị xóa khi khóa tài khoản phụ huynh.'**
  String get settingsPrivacyDeletionBody;

  /// No description provided for @settingsOfficialLinksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Liên kết chính thức của nhà trường'**
  String get settingsOfficialLinksTitle;

  /// No description provided for @settingsOfficialLinksNotConfigured.
  ///
  /// In vi, this message translates to:
  /// **'Các đường dẫn web công khai (Chính sách quyền riêng tư, Điều khoản, Hỗ trợ, Yêu cầu xóa tài khoản) chưa được cấu hình trong bản dựng này. Vui lòng liên hệ văn phòng nhà trường khi cần bản đầy đủ.'**
  String get settingsOfficialLinksNotConfigured;

  /// No description provided for @settingsLinkPrivacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư (Web)'**
  String get settingsLinkPrivacyPolicy;

  /// No description provided for @settingsLinkTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng (Web)'**
  String get settingsLinkTerms;

  /// No description provided for @settingsLinkSupport.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm hỗ trợ (Web)'**
  String get settingsLinkSupport;

  /// No description provided for @settingsLinkAccountDeletion.
  ///
  /// In vi, this message translates to:
  /// **'Yêu cầu xóa tài khoản (Web)'**
  String get settingsLinkAccountDeletion;

  /// No description provided for @settingsTerms.
  ///
  /// In vi, this message translates to:
  /// **'Điều khoản sử dụng'**
  String get settingsTerms;

  /// No description provided for @settingsTermsIntro.
  ///
  /// In vi, this message translates to:
  /// **'Quy định sử dụng cổng thông tin Hoa Nắng School dành cho phụ huynh và nhân sự nhà trường.'**
  String get settingsTermsIntro;

  /// No description provided for @settingsTermsAccountsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản do nhà trường cấp'**
  String get settingsTermsAccountsTitle;

  /// No description provided for @settingsTermsAccountsBody.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi tài khoản gắn với một vai trò và phạm vi học sinh/lớp cụ thể do nhà trường phân công. Vui lòng giữ bí mật mật khẩu và không chia sẻ tài khoản cho người khác.'**
  String get settingsTermsAccountsBody;

  /// No description provided for @settingsTermsMessagingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chuẩn mực trao đổi nội bộ'**
  String get settingsTermsMessagingTitle;

  /// No description provided for @settingsTermsMessagingBody.
  ///
  /// In vi, this message translates to:
  /// **'Tính năng nhắn tin chỉ kết nối phụ huynh đã xác minh và giáo viên chủ nhiệm liên quan đến học sinh. Hãy trao đổi lịch sự, tôn trọng; khi phát hiện nội dung không phù hợp, bạn có thể lưu trữ cuộc trò chuyện và phản ánh trực tiếp với Ban Giám hiệu hoặc văn phòng nhà trường.'**
  String get settingsTermsMessagingBody;

  /// No description provided for @settingsTermsHealthDisclaimerTitle.
  ///
  /// In vi, this message translates to:
  /// **'Miễn trừ y tế đối với hồ sơ sức khỏe'**
  String get settingsTermsHealthDisclaimerTitle;

  /// No description provided for @settingsTermsHealthDisclaimerBody.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin sức khỏe, dị ứng, cân đo và sổ chăm sóc hằng ngày chỉ phục vụ theo dõi sinh hoạt tại trường, KHÔNG phải chẩn đoán hay tư vấn y khoa. Khi trẻ có dấu hiệu bất thường về sức khỏe, vui lòng tham vấn bác sĩ hoặc cơ sở y tế có chuyên môn.'**
  String get settingsTermsHealthDisclaimerBody;

  /// No description provided for @settingsTermsSupportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỗ trợ & liên hệ'**
  String get settingsTermsSupportTitle;

  /// No description provided for @settingsTermsSupportBody.
  ///
  /// In vi, this message translates to:
  /// **'Mọi yêu cầu hỗ trợ kỹ thuật, điều chỉnh hồ sơ, khiếu nại nội dung hoặc yêu cầu quyền dữ liệu được tiếp nhận trực tiếp tại văn phòng nhà trường.'**
  String get settingsTermsSupportBody;

  /// No description provided for @settingsMenuYourShortcuts.
  ///
  /// In vi, this message translates to:
  /// **'Lối tắt của bạn'**
  String get settingsMenuYourShortcuts;

  /// No description provided for @settingsMenuAllShortcuts.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả lối tắt'**
  String get settingsMenuAllShortcuts;

  /// No description provided for @settingsMenuSearchResults.
  ///
  /// In vi, this message translates to:
  /// **'Kết quả tìm kiếm ({count})'**
  String settingsMenuSearchResults(int count);

  /// No description provided for @settingsMenuSearchEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy mục phù hợp với \"{query}\".'**
  String settingsMenuSearchEmpty(String query);

  /// No description provided for @settingsMenuSeeMore.
  ///
  /// In vi, this message translates to:
  /// **'Xem thêm ({count})'**
  String settingsMenuSeeMore(int count);

  /// No description provided for @settingsMenuQuickSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt nhanh'**
  String get settingsMenuQuickSettings;

  /// No description provided for @settingsMenuSearchOpen.
  ///
  /// In vi, this message translates to:
  /// **'Tìm trong Menu'**
  String get settingsMenuSearchOpen;

  /// No description provided for @settingsMenuSearchClose.
  ///
  /// In vi, this message translates to:
  /// **'Đóng tìm kiếm'**
  String get settingsMenuSearchClose;

  /// No description provided for @settingsMenuSearchHint.
  ///
  /// In vi, this message translates to:
  /// **'Tìm chức năng, mục quản lý...'**
  String get settingsMenuSearchHint;

  /// No description provided for @settingsMenuClearQuery.
  ///
  /// In vi, this message translates to:
  /// **'Xóa từ khóa'**
  String get settingsMenuClearQuery;

  /// No description provided for @settingsViewPersonalProfile.
  ///
  /// In vi, this message translates to:
  /// **'Xem hồ sơ cá nhân'**
  String get settingsViewPersonalProfile;

  /// No description provided for @menuGroupDaily.
  ///
  /// In vi, this message translates to:
  /// **'Hằng ngày'**
  String get menuGroupDaily;

  /// No description provided for @menuGroupAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Chuyên cần'**
  String get menuGroupAttendance;

  /// No description provided for @menuGroupNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Dinh dưỡng'**
  String get menuGroupNutrition;

  /// No description provided for @menuGroupMyClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp tôi'**
  String get menuGroupMyClass;

  /// No description provided for @menuGroupClassroom.
  ///
  /// In vi, this message translates to:
  /// **'Lớp học'**
  String get menuGroupClassroom;

  /// No description provided for @menuGroupClassAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Dị ứng lớp'**
  String get menuGroupClassAllergies;

  /// No description provided for @menuGroupOperations.
  ///
  /// In vi, this message translates to:
  /// **'Điều hành'**
  String get menuGroupOperations;

  /// No description provided for @menuGroupQuickAction.
  ///
  /// In vi, this message translates to:
  /// **'Xử lý nhanh'**
  String get menuGroupQuickAction;

  /// No description provided for @menuGroupSchool.
  ///
  /// In vi, this message translates to:
  /// **'Trường học'**
  String get menuGroupSchool;

  /// No description provided for @menuGroupAnalytics.
  ///
  /// In vi, this message translates to:
  /// **'Thống kê'**
  String get menuGroupAnalytics;

  /// No description provided for @menuGroupAccounting.
  ///
  /// In vi, this message translates to:
  /// **'Kế toán'**
  String get menuGroupAccounting;

  /// No description provided for @menuGroupTuition.
  ///
  /// In vi, this message translates to:
  /// **'Thu học phí'**
  String get menuGroupTuition;

  /// No description provided for @menuGroupExpenses.
  ///
  /// In vi, this message translates to:
  /// **'Chi phí'**
  String get menuGroupExpenses;

  /// No description provided for @menuGroupReconciliation.
  ///
  /// In vi, this message translates to:
  /// **'Đối soát'**
  String get menuGroupReconciliation;

  /// No description provided for @menuGroupServings.
  ///
  /// In vi, this message translates to:
  /// **'Suất ăn'**
  String get menuGroupServings;

  /// No description provided for @menuGroupFoodSamples.
  ///
  /// In vi, this message translates to:
  /// **'Lưu mẫu'**
  String get menuGroupFoodSamples;

  /// No description provided for @menuGroupTasks.
  ///
  /// In vi, this message translates to:
  /// **'Công việc'**
  String get menuGroupTasks;

  /// No description provided for @menuGroupRecords.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get menuGroupRecords;

  /// No description provided for @menuGroupClassShifts.
  ///
  /// In vi, this message translates to:
  /// **'Lớp & Ca'**
  String get menuGroupClassShifts;

  /// No description provided for @menuGroupSchoolWide.
  ///
  /// In vi, this message translates to:
  /// **'Toàn trường'**
  String get menuGroupSchoolWide;

  /// No description provided for @menuGroupInternal.
  ///
  /// In vi, this message translates to:
  /// **'Nội bộ'**
  String get menuGroupInternal;

  /// No description provided for @menuGroupOverview.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan'**
  String get menuGroupOverview;

  /// No description provided for @menuGroupVerification.
  ///
  /// In vi, this message translates to:
  /// **'Xác thực'**
  String get menuGroupVerification;

  /// No description provided for @menuGroupGateLog.
  ///
  /// In vi, this message translates to:
  /// **'Sổ cổng'**
  String get menuGroupGateLog;

  /// No description provided for @menuGroupSecurity.
  ///
  /// In vi, this message translates to:
  /// **'An ninh'**
  String get menuGroupSecurity;

  /// No description provided for @menuGroupChildRecord.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của bé'**
  String get menuGroupChildRecord;

  /// No description provided for @menuGroupHealthTracking.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi y tế'**
  String get menuGroupHealthTracking;

  /// No description provided for @menuGroupAdmin.
  ///
  /// In vi, this message translates to:
  /// **'Hành chính'**
  String get menuGroupAdmin;

  /// No description provided for @menuGroupSchoolContact.
  ///
  /// In vi, this message translates to:
  /// **'Trao đổi trường'**
  String get menuGroupSchoolContact;

  /// No description provided for @menuGroupFinance.
  ///
  /// In vi, this message translates to:
  /// **'Tài chính'**
  String get menuGroupFinance;

  /// No description provided for @menuGroupUpdates.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật mới'**
  String get menuGroupUpdates;

  /// No description provided for @menuGroupClassNews.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin lớp'**
  String get menuGroupClassNews;

  /// No description provided for @menuGroupBoarding.
  ///
  /// In vi, this message translates to:
  /// **'Bán trú'**
  String get menuGroupBoarding;

  /// No description provided for @menuGroupTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công & Bù công'**
  String get menuGroupTimekeeping;

  /// No description provided for @menuGroupSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phân công'**
  String get menuGroupSchedule;

  /// No description provided for @menuGroupTimesheets.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu công'**
  String get menuGroupTimesheets;

  /// No description provided for @menuGroupMyPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Lương của tôi'**
  String get menuGroupMyPayroll;

  /// No description provided for @menuGroupPersonalLeave.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép cá nhân'**
  String get menuGroupPersonalLeave;

  /// No description provided for @menuGroupSchoolNews.
  ///
  /// In vi, this message translates to:
  /// **'Bản tin trường'**
  String get menuGroupSchoolNews;

  /// No description provided for @menuGroupInternalWork.
  ///
  /// In vi, this message translates to:
  /// **'Công việc nội bộ'**
  String get menuGroupInternalWork;

  /// No description provided for @menuGroupClassComms.
  ///
  /// In vi, this message translates to:
  /// **'Truyền thông lớp'**
  String get menuGroupClassComms;

  /// No description provided for @menuGroupInbox.
  ///
  /// In vi, this message translates to:
  /// **'Trung tâm tin'**
  String get menuGroupInbox;

  /// No description provided for @menuGroupStudentsClass.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh & Lớp học'**
  String get menuGroupStudentsClass;

  /// No description provided for @menuShortcutStudents.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get menuShortcutStudents;

  /// No description provided for @menuShortcutExpensesPayroll.
  ///
  /// In vi, this message translates to:
  /// **'Chi & Lương'**
  String get menuShortcutExpensesPayroll;

  /// No description provided for @menuShortcutKitchenToday.
  ///
  /// In vi, this message translates to:
  /// **'Bếp hôm nay'**
  String get menuShortcutKitchenToday;

  /// No description provided for @menuShortcutKitchenSafety.
  ///
  /// In vi, this message translates to:
  /// **'Kho & ATTP'**
  String get menuShortcutKitchenSafety;

  /// No description provided for @menuShortcutPayrollNotices.
  ///
  /// In vi, this message translates to:
  /// **'Lương & Tin'**
  String get menuShortcutPayrollNotices;

  /// No description provided for @menuShortcutVisitorsGoods.
  ///
  /// In vi, this message translates to:
  /// **'Khách & Hàng'**
  String get menuShortcutVisitorsGoods;

  /// No description provided for @menuShortcutIncidentsShifts.
  ///
  /// In vi, this message translates to:
  /// **'Sự cố & Ca'**
  String get menuShortcutIncidentsShifts;

  /// No description provided for @menuShortcutMonthlyAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh tháng'**
  String get menuShortcutMonthlyAttendance;

  /// No description provided for @menuShortcutMenuNutrition.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn & Dinh dưỡng'**
  String get menuShortcutMenuNutrition;

  /// No description provided for @menuShortcutAssignDeptTasks.
  ///
  /// In vi, this message translates to:
  /// **'Giao việc các bộ phận'**
  String get menuShortcutAssignDeptTasks;

  /// No description provided for @menuShortcutPrincipalTasks.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ Ban Giám hiệu'**
  String get menuShortcutPrincipalTasks;

  /// No description provided for @menuShortcutClassAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh lớp'**
  String get menuShortcutClassAttendance;

  /// No description provided for @menuShortcutStudentPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả trẻ'**
  String get menuShortcutStudentPickups;

  /// No description provided for @menuShortcutClassMenuAllergies.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn & Dị ứng lớp'**
  String get menuShortcutClassMenuAllergies;

  /// No description provided for @menuShortcutStudentLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ học sinh'**
  String get menuShortcutStudentLeaves;

  /// No description provided for @payrollTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương của tôi'**
  String get payrollTitle;

  /// No description provided for @payrollPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String payrollPeriodLabel(int month, int year);

  /// No description provided for @payrollEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu lương'**
  String get payrollEmptyTitle;

  /// No description provided for @payrollEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu lương đã xác nhận cho kỳ này.'**
  String get payrollEmptyMessage;

  /// No description provided for @payrollNetSalary.
  ///
  /// In vi, this message translates to:
  /// **'Thực lĩnh'**
  String get payrollNetSalary;

  /// No description provided for @payrollBaseSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get payrollBaseSalary;

  /// No description provided for @payrollWorkDays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get payrollWorkDays;

  /// No description provided for @payrollWorkDaysValue.
  ///
  /// In vi, this message translates to:
  /// **'{actual} / {standard} ngày'**
  String payrollWorkDaysValue(String actual, String standard);

  /// No description provided for @payrollOvertimePay.
  ///
  /// In vi, this message translates to:
  /// **'Tiền làm thêm giờ'**
  String get payrollOvertimePay;

  /// No description provided for @payrollAllowancesSection.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp'**
  String get payrollAllowancesSection;

  /// No description provided for @payrollAllowancePosition.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp chức vụ'**
  String get payrollAllowancePosition;

  /// No description provided for @payrollAllowanceLunch.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp ăn trưa'**
  String get payrollAllowanceLunch;

  /// No description provided for @payrollAllowanceOther.
  ///
  /// In vi, this message translates to:
  /// **'Phụ cấp khác'**
  String get payrollAllowanceOther;

  /// No description provided for @payrollAllowanceTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phụ cấp'**
  String get payrollAllowanceTotal;

  /// No description provided for @payrollDeductionsSection.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ'**
  String get payrollDeductionsSection;

  /// No description provided for @payrollDeductionInsurance.
  ///
  /// In vi, this message translates to:
  /// **'Bảo hiểm'**
  String get payrollDeductionInsurance;

  /// No description provided for @payrollDeductionAdvance.
  ///
  /// In vi, this message translates to:
  /// **'Tạm ứng'**
  String get payrollDeductionAdvance;

  /// No description provided for @payrollDeductionOther.
  ///
  /// In vi, this message translates to:
  /// **'Khấu trừ khác'**
  String get payrollDeductionOther;

  /// No description provided for @payrollDeductionTotal.
  ///
  /// In vi, this message translates to:
  /// **'Tổng khấu trừ'**
  String get payrollDeductionTotal;

  /// No description provided for @payrollDetailsSection.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin chi trả'**
  String get payrollDetailsSection;

  /// No description provided for @payrollPaymentMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức chi trả'**
  String get payrollPaymentMethod;

  /// No description provided for @payrollMethodCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get payrollMethodCash;

  /// No description provided for @payrollMethodBank.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản'**
  String get payrollMethodBank;

  /// No description provided for @payrollPaymentRef.
  ///
  /// In vi, this message translates to:
  /// **'Mã chứng từ'**
  String get payrollPaymentRef;

  /// No description provided for @payrollPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Ngày chi trả'**
  String get payrollPaidAt;

  /// No description provided for @payrollStatusPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã chi trả'**
  String get payrollStatusPaid;

  /// No description provided for @payrollStatusConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get payrollStatusConfirmed;

  /// No description provided for @payrollStatusReviewed.
  ///
  /// In vi, this message translates to:
  /// **'Đã đối soát'**
  String get payrollStatusReviewed;

  /// No description provided for @payrollStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get payrollStatusDraft;

  /// No description provided for @payrollPrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin lương chỉ hiển thị trong phiên làm việc và không lưu xuống bộ nhớ thiết bị.'**
  String get payrollPrivacyNote;

  /// No description provided for @staffLeaveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ phép của tôi'**
  String get staffLeaveTitle;

  /// No description provided for @staffLeaveCreateTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tạo đơn nghỉ phép'**
  String get staffLeaveCreateTitle;

  /// No description provided for @staffLeaveNewButton.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ phép'**
  String get staffLeaveNewButton;

  /// No description provided for @staffLeaveEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn nghỉ phép'**
  String get staffLeaveEmptyTitle;

  /// No description provided for @staffLeaveEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa gửi đơn xin nghỉ phép nào.'**
  String get staffLeaveEmptyMessage;

  /// No description provided for @staffLeaveTypeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Loại nghỉ phép'**
  String get staffLeaveTypeLabel;

  /// No description provided for @staffLeaveTypeAnnual.
  ///
  /// In vi, this message translates to:
  /// **'Phép năm'**
  String get staffLeaveTypeAnnual;

  /// No description provided for @staffLeaveTypeSick.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ ốm'**
  String get staffLeaveTypeSick;

  /// No description provided for @staffLeaveTypeMaternity.
  ///
  /// In vi, this message translates to:
  /// **'Thai sản'**
  String get staffLeaveTypeMaternity;

  /// No description provided for @staffLeaveTypePersonal.
  ///
  /// In vi, this message translates to:
  /// **'Việc riêng'**
  String get staffLeaveTypePersonal;

  /// No description provided for @staffLeaveTypeUnpaid.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ không lương'**
  String get staffLeaveTypeUnpaid;

  /// No description provided for @staffLeaveTypeCompensatory.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ bù'**
  String get staffLeaveTypeCompensatory;

  /// No description provided for @staffLeaveStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get staffLeaveStartDate;

  /// No description provided for @staffLeaveEndDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get staffLeaveEndDate;

  /// No description provided for @staffLeaveDaysCount.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày công'**
  String staffLeaveDaysCount(String days);

  /// No description provided for @staffLeaveReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do nghỉ phép'**
  String get staffLeaveReason;

  /// No description provided for @staffLeaveReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lý do cụ thể (5–500 ký tự)'**
  String get staffLeaveReasonHint;

  /// No description provided for @staffLeaveReasonLengthError.
  ///
  /// In vi, this message translates to:
  /// **'Lý do phải từ 5 đến 500 ký tự.'**
  String get staffLeaveReasonLengthError;

  /// No description provided for @staffLeaveDateOrderError.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải lớn hơn hoặc bằng ngày bắt đầu.'**
  String get staffLeaveDateOrderError;

  /// No description provided for @staffLeaveNoEmployeeError.
  ///
  /// In vi, this message translates to:
  /// **'Không tìm thấy hồ sơ nhân sự liên kết. Vui lòng thử lại hoặc liên hệ HR.'**
  String get staffLeaveNoEmployeeError;

  /// No description provided for @staffLeaveSubmit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn nghỉ phép'**
  String get staffLeaveSubmit;

  /// No description provided for @staffLeaveSubmitSuccess.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn xin nghỉ phép chờ phê duyệt.'**
  String get staffLeaveSubmitSuccess;

  /// No description provided for @staffLeaveRejectionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do từ chối'**
  String get staffLeaveRejectionReason;

  /// No description provided for @staffLeaveApprovedBy.
  ///
  /// In vi, this message translates to:
  /// **'Người duyệt'**
  String get staffLeaveApprovedBy;

  /// No description provided for @timekeepingTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công của tôi'**
  String get timekeepingTitle;

  /// No description provided for @timekeepingRecordsTab.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử công'**
  String get timekeepingRecordsTab;

  /// No description provided for @timekeepingCorrectionsTab.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh'**
  String get timekeepingCorrectionsTab;

  /// No description provided for @timekeepingEmptyRecords.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chấm công gần đây.'**
  String get timekeepingEmptyRecords;

  /// No description provided for @timekeepingEmptyCorrections.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu điều chỉnh chấm công nào.'**
  String get timekeepingEmptyCorrections;

  /// No description provided for @timekeepingCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào'**
  String get timekeepingCheckIn;

  /// No description provided for @timekeepingCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ra'**
  String get timekeepingCheckOut;

  /// No description provided for @timekeepingWorkdayValue.
  ///
  /// In vi, this message translates to:
  /// **'{days} công'**
  String timekeepingWorkdayValue(String days);

  /// No description provided for @timekeepingFinalized.
  ///
  /// In vi, this message translates to:
  /// **'Đã chốt'**
  String get timekeepingFinalized;

  /// No description provided for @timekeepingIncomplete.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu lượt'**
  String get timekeepingIncomplete;

  /// No description provided for @timekeepingLateMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Muộn {minutes} phút'**
  String timekeepingLateMinutes(int minutes);

  /// No description provided for @timekeepingEarlyMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Về sớm {minutes} phút'**
  String timekeepingEarlyMinutes(int minutes);

  /// No description provided for @timekeepingOvertimeMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca {minutes} phút'**
  String timekeepingOvertimeMinutes(int minutes);

  /// No description provided for @timekeepingAddCorrection.
  ///
  /// In vi, this message translates to:
  /// **'Gửi điều chỉnh công'**
  String get timekeepingAddCorrection;

  /// No description provided for @timekeepingCorrectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đề nghị chấm công bù'**
  String get timekeepingCorrectionTitle;

  /// No description provided for @timekeepingCorrectionDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công'**
  String get timekeepingCorrectionDate;

  /// No description provided for @timekeepingCorrectionType.
  ///
  /// In vi, this message translates to:
  /// **'Loại điều chỉnh'**
  String get timekeepingCorrectionType;

  /// No description provided for @timekeepingMissingCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Quên chấm vào'**
  String get timekeepingMissingCheckIn;

  /// No description provided for @timekeepingMissingCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Quên chấm ra'**
  String get timekeepingMissingCheckOut;

  /// No description provided for @timekeepingRequestedTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ đề nghị'**
  String get timekeepingRequestedTime;

  /// No description provided for @timekeepingCorrectionReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do điều chỉnh'**
  String get timekeepingCorrectionReason;

  /// No description provided for @timekeepingCorrectionReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Nêu rõ lý do quên chấm công hoặc sự cố thiết bị'**
  String get timekeepingCorrectionReasonHint;

  /// No description provided for @timekeepingCorrectionSubmitted.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi phiếu điều chỉnh công chờ phê duyệt.'**
  String get timekeepingCorrectionSubmitted;

  /// No description provided for @timekeepingStatusDraft.
  ///
  /// In vi, this message translates to:
  /// **'Bản nháp'**
  String get timekeepingStatusDraft;

  /// No description provided for @timekeepingStatusExpired.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn'**
  String get timekeepingStatusExpired;

  /// No description provided for @timekeepingStatusRevoked.
  ///
  /// In vi, this message translates to:
  /// **'Đã thu hồi'**
  String get timekeepingStatusRevoked;

  /// No description provided for @timekeepingScheduleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch phân công'**
  String get timekeepingScheduleTitle;

  /// No description provided for @timekeepingScheduleEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có phân công nào trong ngày này.'**
  String get timekeepingScheduleEmpty;

  /// No description provided for @timekeepingClassroomsSection.
  ///
  /// In vi, this message translates to:
  /// **'Lớp phụ trách'**
  String get timekeepingClassroomsSection;

  /// No description provided for @timekeepingShiftsSection.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm việc'**
  String get timekeepingShiftsSection;

  /// No description provided for @timekeepingReplacementsSection.
  ///
  /// In vi, this message translates to:
  /// **'Phân công dạy thay / thay ca'**
  String get timekeepingReplacementsSection;

  /// No description provided for @timekeepingDutiesSection.
  ///
  /// In vi, this message translates to:
  /// **'Nhiệm vụ trực'**
  String get timekeepingDutiesSection;

  /// No description provided for @timekeepingCoveringBadge.
  ///
  /// In vi, this message translates to:
  /// **'Dạy thay'**
  String get timekeepingCoveringBadge;

  /// No description provided for @timekeepingDayOffBadge.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nghỉ lớp'**
  String get timekeepingDayOffBadge;

  /// No description provided for @timekeepingQuotaSufficient.
  ///
  /// In vi, this message translates to:
  /// **'Đủ nhân sự'**
  String get timekeepingQuotaSufficient;

  /// No description provided for @timekeepingQuotaShortage.
  ///
  /// In vi, this message translates to:
  /// **'Thiếu nhân sự'**
  String get timekeepingQuotaShortage;

  /// No description provided for @timekeepingQuotaSurplus.
  ///
  /// In vi, this message translates to:
  /// **'Dư nhân sự'**
  String get timekeepingQuotaSurplus;

  /// No description provided for @timekeepingReplacingLabel.
  ///
  /// In vi, this message translates to:
  /// **'Thay cho {name}'**
  String timekeepingReplacingLabel(String name);

  /// No description provided for @timekeepingTimesheetsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công tháng'**
  String get timekeepingTimesheetsTitle;

  /// No description provided for @timekeepingTimesheetsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có bảng công nào được gửi xác nhận.'**
  String get timekeepingTimesheetsEmpty;

  /// No description provided for @timekeepingTimesheetPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ công {period}'**
  String timekeepingTimesheetPeriod(String period);

  /// No description provided for @timekeepingTimesheetTotalDays.
  ///
  /// In vi, this message translates to:
  /// **'Tổng cộng: {days} công'**
  String timekeepingTimesheetTotalDays(String days);

  /// No description provided for @timekeepingTimesheetRevision.
  ///
  /// In vi, this message translates to:
  /// **'Lần gửi #{revision}'**
  String timekeepingTimesheetRevision(int revision);

  /// No description provided for @timekeepingTimesheetDisputed.
  ///
  /// In vi, this message translates to:
  /// **'Có phản hồi'**
  String get timekeepingTimesheetDisputed;

  /// No description provided for @timekeepingTimesheetConfirmed.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác nhận'**
  String get timekeepingTimesheetConfirmed;

  /// No description provided for @timekeepingTimesheetConfirmAction.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đúng'**
  String get timekeepingTimesheetConfirmAction;

  /// No description provided for @timekeepingTimesheetDisputeAction.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi sai lệch'**
  String get timekeepingTimesheetDisputeAction;

  /// No description provided for @timekeepingTimesheetConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận bảng công?'**
  String get timekeepingTimesheetConfirmTitle;

  /// No description provided for @timekeepingTimesheetConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Bạn xác nhận số ngày công của kỳ {period} là chính xác?'**
  String timekeepingTimesheetConfirmMessage(String period);

  /// No description provided for @timekeepingTimesheetDisputeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi bảng công'**
  String get timekeepingTimesheetDisputeTitle;

  /// No description provided for @timekeepingTimesheetDisputeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung cần HR kiểm tra'**
  String get timekeepingTimesheetDisputeLabel;

  /// No description provided for @timekeepingTimesheetDisputeConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi phản hồi tới HR?'**
  String get timekeepingTimesheetDisputeConfirmTitle;

  /// No description provided for @timekeepingTimesheetDisputeConfirmMessage.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi của bạn sẽ được chuyển cho bộ phận nhân sự rà soát lại bảng công kỳ {period}.'**
  String timekeepingTimesheetDisputeConfirmMessage(String period);

  /// No description provided for @timekeepingTimesheetResponded.
  ///
  /// In vi, this message translates to:
  /// **'Đã ghi nhận phản hồi bảng công.'**
  String get timekeepingTimesheetResponded;

  /// No description provided for @timekeepingTimesheetShowDays.
  ///
  /// In vi, this message translates to:
  /// **'Xem chi tiết {count} ngày'**
  String timekeepingTimesheetShowDays(int count);

  /// No description provided for @timekeepingTimesheetYourNote.
  ///
  /// In vi, this message translates to:
  /// **'Phản hồi của bạn'**
  String get timekeepingTimesheetYourNote;

  /// No description provided for @timekeepingNoticesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo nội bộ'**
  String get timekeepingNoticesTitle;

  /// No description provided for @timekeepingNoticesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo nội bộ nào.'**
  String get timekeepingNoticesEmpty;

  /// No description provided for @timekeepingNoticeCategoryShift.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm'**
  String get timekeepingNoticeCategoryShift;

  /// No description provided for @timekeepingNoticeCategoryMeeting.
  ///
  /// In vi, this message translates to:
  /// **'Họp'**
  String get timekeepingNoticeCategoryMeeting;

  /// No description provided for @timekeepingNoticeCategoryGeneral.
  ///
  /// In vi, this message translates to:
  /// **'Chung'**
  String get timekeepingNoticeCategoryGeneral;

  /// No description provided for @timekeepingNoticeCategoryDirective.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ đạo'**
  String get timekeepingNoticeCategoryDirective;

  /// No description provided for @timekeepingNoticePriorityUrgent.
  ///
  /// In vi, this message translates to:
  /// **'Khẩn'**
  String get timekeepingNoticePriorityUrgent;

  /// No description provided for @timekeepingNoticePriorityHigh.
  ///
  /// In vi, this message translates to:
  /// **'Quan trọng'**
  String get timekeepingNoticePriorityHigh;

  /// No description provided for @timekeepingNoticeLocation.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get timekeepingNoticeLocation;

  /// No description provided for @timekeepingNoticeEventTime.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian'**
  String get timekeepingNoticeEventTime;

  /// No description provided for @timekeepingLoadMore.
  ///
  /// In vi, this message translates to:
  /// **'Tải thêm'**
  String get timekeepingLoadMore;

  /// No description provided for @studentsSwitchChild.
  ///
  /// In vi, this message translates to:
  /// **'Chọn bé'**
  String get studentsSwitchChild;

  /// No description provided for @studentsNoChildren.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa được liên kết với học sinh nào. Vui lòng liên hệ nhà trường.'**
  String get studentsNoChildren;

  /// No description provided for @studentsLoadChildrenError.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được danh sách con'**
  String get studentsLoadChildrenError;

  /// No description provided for @teacherHomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get teacherHomeTitle;

  /// No description provided for @teacherHomeNotificationsTooltip.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get teacherHomeNotificationsTooltip;

  /// No description provided for @teacherHomeNotificationsUnread.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo ({count} chưa đọc)'**
  String teacherHomeNotificationsUnread(int count);

  /// No description provided for @teacherHomeQuickActionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy cập nhanh'**
  String get teacherHomeQuickActionsTitle;

  /// No description provided for @teacherHomeQuickAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get teacherHomeQuickAttendance;

  /// No description provided for @teacherHomeQuickCare.
  ///
  /// In vi, this message translates to:
  /// **'Sổ chăm sóc'**
  String get teacherHomeQuickCare;

  /// No description provided for @teacherHomeQuickPickups.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả'**
  String get teacherHomeQuickPickups;

  /// No description provided for @teacherHomeQuickAnnouncement.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo lớp'**
  String get teacherHomeQuickAnnouncement;

  /// No description provided for @teacherHomeQuickMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn'**
  String get teacherHomeQuickMenu;

  /// No description provided for @teacherHomeQuickTimekeeping.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công'**
  String get teacherHomeQuickTimekeeping;

  /// No description provided for @teacherHomeClassOverviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tổng quan lớp'**
  String get teacherHomeClassOverviewTitle;

  /// No description provided for @teacherHomeOpenAttendance.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh'**
  String get teacherHomeOpenAttendance;

  /// No description provided for @teacherHomeTotalStudents.
  ///
  /// In vi, this message translates to:
  /// **'Sĩ số: {count}'**
  String teacherHomeTotalStudents(int count);

  /// No description provided for @teacherHomeNotRecordedCount.
  ///
  /// In vi, this message translates to:
  /// **'Chưa điểm danh: {count}'**
  String teacherHomeNotRecordedCount(int count);

  /// No description provided for @teacherHomePickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đón trả hôm nay'**
  String get teacherHomePickupTitle;

  /// No description provided for @teacherHomePickupDeparted.
  ///
  /// In vi, this message translates to:
  /// **'Đã về'**
  String get teacherHomePickupDeparted;

  /// No description provided for @teacherHomePickupWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Đang chờ đón'**
  String get teacherHomePickupWaiting;

  /// No description provided for @teacherHomePickupPresentSummary.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt hôm nay: {present}/{total} học sinh'**
  String teacherHomePickupPresentSummary(int present, int total);

  /// No description provided for @teacherHomePendingLeavesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ chờ duyệt'**
  String get teacherHomePendingLeavesTitle;

  /// No description provided for @teacherHomePendingLeavesCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} đơn chờ duyệt (chỉ xem)'**
  String teacherHomePendingLeavesCount(int count);

  /// No description provided for @teacherHomeNoPendingLeaves.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn xin nghỉ chờ duyệt cho lớp này.'**
  String get teacherHomeNoPendingLeaves;

  /// No description provided for @teacherHomeDietaryAlertsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cảnh báo dị ứng lớp'**
  String get teacherHomeDietaryAlertsTitle;

  /// No description provided for @teacherHomeOpenMenu.
  ///
  /// In vi, this message translates to:
  /// **'Xem thực đơn'**
  String get teacherHomeOpenMenu;

  /// No description provided for @teacherHomeDietaryAlertsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} học sinh cần lưu ý dị ứng / y tế'**
  String teacherHomeDietaryAlertsCount(int count);

  /// No description provided for @teacherHomeNoDietaryAlerts.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng trong lớp.'**
  String get teacherHomeNoDietaryAlerts;

  /// No description provided for @teacherHomeTasksTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get teacherHomeTasksTitle;

  /// No description provided for @teacherHomeNoTasks.
  ///
  /// In vi, this message translates to:
  /// **'Hiện không có nhắc việc vận hành nào.'**
  String get teacherHomeNoTasks;

  /// No description provided for @teacherHomeRoleLabel.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get teacherHomeRoleLabel;

  /// No description provided for @teacherHomeEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'{date} · Giáo viên'**
  String teacherHomeEyebrow(String date);

  /// No description provided for @teacherHomeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Theo dõi sĩ số, chăm sóc và đón trả lớp hôm nay'**
  String get teacherHomeSubtitle;

  /// No description provided for @teacherHomeTodayAttendanceEyebrow.
  ///
  /// In vi, this message translates to:
  /// **'SĨ SỐ HÔM NAY'**
  String get teacherHomeTodayAttendanceEyebrow;

  /// No description provided for @teacherHomePresentCountLabel.
  ///
  /// In vi, this message translates to:
  /// **'{present}/{total} bé có mặt'**
  String teacherHomePresentCountLabel(int present, int total);

  /// No description provided for @teacherHomePresentSuffix.
  ///
  /// In vi, this message translates to:
  /// **'bé có mặt'**
  String get teacherHomePresentSuffix;

  /// No description provided for @teacherHomeStudentsFraction.
  ///
  /// In vi, this message translates to:
  /// **'{recorded}/{total} bé'**
  String teacherHomeStudentsFraction(int recorded, int total);

  /// No description provided for @teacherHomeStudentsCountChip.
  ///
  /// In vi, this message translates to:
  /// **'{count} bé'**
  String teacherHomeStudentsCountChip(int count);

  /// No description provided for @teacherHomeCompleteBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đủ'**
  String get teacherHomeCompleteBadge;

  /// No description provided for @teacherHomeAttendanceCompleted.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất điểm danh hôm nay'**
  String get teacherHomeAttendanceCompleted;

  /// No description provided for @teacherHomeNoStudentsYet.
  ///
  /// In vi, this message translates to:
  /// **'Lớp chưa có danh sách học sinh hôm nay'**
  String get teacherHomeNoStudentsYet;

  /// No description provided for @teacherHomeChecklistTitle.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm hôm nay'**
  String get teacherHomeChecklistTitle;

  /// No description provided for @teacherHomeChecklistRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count} đầu việc cần xử lý'**
  String teacherHomeChecklistRemaining(int count);

  /// No description provided for @teacherHomeChecklistAttendanceTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điểm danh sáng'**
  String get teacherHomeChecklistAttendanceTitle;

  /// No description provided for @teacherHomeChecklistAttendanceSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'{recorded}/{total} bé đã ghi nhận'**
  String teacherHomeChecklistAttendanceSubtitle(int recorded, int total);

  /// No description provided for @teacherHomeChecklistAttendanceFallback.
  ///
  /// In vi, this message translates to:
  /// **'Mở bảng điểm danh lớp'**
  String get teacherHomeChecklistAttendanceFallback;

  /// No description provided for @teacherHomeChecklistCareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ghi sổ chăm sóc'**
  String get teacherHomeChecklistCareTitle;

  /// No description provided for @teacherHomeChecklistCareSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Cập nhật ăn, ngủ và hoạt động cho phụ huynh'**
  String get teacherHomeChecklistCareSubtitle;

  /// No description provided for @teacherHomeChecklistPickupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận đón trả'**
  String get teacherHomeChecklistPickupTitle;

  /// No description provided for @teacherHomeChecklistPickupFallback.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu người đón và bàn giao trẻ an toàn'**
  String get teacherHomeChecklistPickupFallback;

  /// No description provided for @teacherHomeTagDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong'**
  String get teacherHomeTagDone;

  /// No description provided for @teacherHomeTagRemaining.
  ///
  /// In vi, this message translates to:
  /// **'Còn {count}'**
  String teacherHomeTagRemaining(int count);

  /// No description provided for @teacherHomeTagTodo.
  ///
  /// In vi, this message translates to:
  /// **'Cần làm'**
  String get teacherHomeTagTodo;

  /// No description provided for @teacherHomeTagOpen.
  ///
  /// In vi, this message translates to:
  /// **'Mở'**
  String get teacherHomeTagOpen;

  /// No description provided for @teacherHomeTagWaiting.
  ///
  /// In vi, this message translates to:
  /// **'Chờ {count}'**
  String teacherHomeTagWaiting(int count);

  /// No description provided for @teacherHomeQuickSectionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác nhanh'**
  String get teacherHomeQuickSectionTitle;

  /// No description provided for @teacherHomeQuickClassMenu.
  ///
  /// In vi, this message translates to:
  /// **'Thực đơn lớp'**
  String get teacherHomeQuickClassMenu;

  /// No description provided for @teacherHomeQuickLeaveRequests.
  ///
  /// In vi, this message translates to:
  /// **'Đơn xin nghỉ'**
  String get teacherHomeQuickLeaveRequests;

  /// No description provided for @teacherHomeQuickStudentList.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách bé'**
  String get teacherHomeQuickStudentList;

  /// No description provided for @teacherHomeQuickWorkSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch làm việc'**
  String get teacherHomeQuickWorkSchedule;

  /// No description provided for @teacherHomePickupVerifyHint.
  ///
  /// In vi, this message translates to:
  /// **'Đối chiếu danh tính người đón trước khi bàn giao'**
  String get teacherHomePickupVerifyHint;

  /// No description provided for @teacherHomePendingLeavesNotice.
  ///
  /// In vi, this message translates to:
  /// **'Ban Giám hiệu phụ trách duyệt đơn; giáo viên xem để chủ động sĩ số lớp.'**
  String get teacherHomePendingLeavesNotice;

  /// No description provided for @teacherHomeDietaryLoadFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tải được cảnh báo dị ứng của lớp. Cần tải lại trước giờ ăn của bé.'**
  String get teacherHomeDietaryLoadFailed;

  /// No description provided for @teacherHomeDietaryLoadFailedWithError.
  ///
  /// In vi, this message translates to:
  /// **'{error} Cần tải lại trước giờ ăn của bé.'**
  String teacherHomeDietaryLoadFailedWithError(String error);

  /// No description provided for @teacherHomeNoDietaryAlertsSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Không có cảnh báo dị ứng đang ghi nhận'**
  String get teacherHomeNoDietaryAlertsSubtitle;

  /// No description provided for @teacherHomeDietaryCheckPortions.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra kỹ khẩu phần ăn hôm nay.'**
  String get teacherHomeDietaryCheckPortions;

  /// No description provided for @teacherHomeDietaryAvoid.
  ///
  /// In vi, this message translates to:
  /// **'Cần tránh: {allergens}'**
  String teacherHomeDietaryAvoid(String allergens);

  /// No description provided for @teacherHomeDietaryDetailsLabel.
  ///
  /// In vi, this message translates to:
  /// **'Danh sách bé dị ứng'**
  String get teacherHomeDietaryDetailsLabel;

  /// No description provided for @teacherHomeOperationalFallbackTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc việc vận hành'**
  String get teacherHomeOperationalFallbackTitle;

  /// No description provided for @teacherHomeOperationalFallbackBody.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra tiến độ công việc lớp hôm nay.'**
  String get teacherHomeOperationalFallbackBody;

  /// No description provided for @teacherHomeOperationalOpenAction.
  ///
  /// In vi, this message translates to:
  /// **'Mở xử lý'**
  String get teacherHomeOperationalOpenAction;

  /// No description provided for @tuitionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Học phí'**
  String get tuitionTitle;

  /// No description provided for @tuitionDetailTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết hóa đơn'**
  String get tuitionDetailTitle;

  /// No description provided for @tuitionSummaryDueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tổng số tiền còn phải đóng'**
  String get tuitionSummaryDueLabel;

  /// No description provided for @tuitionSummaryAllPaid.
  ///
  /// In vi, this message translates to:
  /// **'Đã hoàn tất các khoản học phí'**
  String get tuitionSummaryAllPaid;

  /// No description provided for @tuitionSummaryUnpaidCount.
  ///
  /// In vi, this message translates to:
  /// **'{count} hóa đơn chưa đóng đủ'**
  String tuitionSummaryUnpaidCount(int count);

  /// No description provided for @tuitionReadOnlyNotice.
  ///
  /// In vi, this message translates to:
  /// **'Thông tin học phí chỉ để theo dõi. Vui lòng liên hệ văn phòng nhà trường khi cần đóng phí.'**
  String get tuitionReadOnlyNotice;

  /// No description provided for @tuitionEmptyTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hóa đơn học phí'**
  String get tuitionEmptyTitle;

  /// No description provided for @tuitionEmptyMessage.
  ///
  /// In vi, this message translates to:
  /// **'Hóa đơn học phí của bé sẽ hiển thị tại đây khi nhà trường phát hành.'**
  String get tuitionEmptyMessage;

  /// No description provided for @tuitionPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ {period}'**
  String tuitionPeriod(String period);

  /// No description provided for @tuitionPeriodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ học phí'**
  String get tuitionPeriodLabel;

  /// No description provided for @tuitionTotalAmount.
  ///
  /// In vi, this message translates to:
  /// **'Tổng phải đóng'**
  String get tuitionTotalAmount;

  /// No description provided for @tuitionPaidAmount.
  ///
  /// In vi, this message translates to:
  /// **'Đã đóng'**
  String get tuitionPaidAmount;

  /// No description provided for @tuitionRemainingAmount.
  ///
  /// In vi, this message translates to:
  /// **'Còn lại'**
  String get tuitionRemainingAmount;

  /// No description provided for @tuitionDueDate.
  ///
  /// In vi, this message translates to:
  /// **'Hạn đóng'**
  String get tuitionDueDate;

  /// No description provided for @tuitionBreakdownTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chi tiết các khoản'**
  String get tuitionBreakdownTitle;

  /// No description provided for @tuitionBaseFee.
  ///
  /// In vi, this message translates to:
  /// **'Học phí cơ bản'**
  String get tuitionBaseFee;

  /// No description provided for @tuitionMealFee.
  ///
  /// In vi, this message translates to:
  /// **'Tiền ăn'**
  String get tuitionMealFee;

  /// No description provided for @tuitionBusFee.
  ///
  /// In vi, this message translates to:
  /// **'Xe đưa đón'**
  String get tuitionBusFee;

  /// No description provided for @tuitionExtraFee.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu'**
  String get tuitionExtraFee;

  /// No description provided for @tuitionDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ'**
  String get tuitionDiscount;

  /// No description provided for @tuitionPaymentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử thanh toán'**
  String get tuitionPaymentsTitle;

  /// No description provided for @tuitionPaymentsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giao dịch thanh toán nào.'**
  String get tuitionPaymentsEmpty;

  /// No description provided for @tuitionTapToViewReceipt.
  ///
  /// In vi, this message translates to:
  /// **'Chạm để xem biên lai'**
  String get tuitionTapToViewReceipt;

  /// No description provided for @tuitionAdjustmentsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Điều chỉnh học phí'**
  String get tuitionAdjustmentsTitle;

  /// No description provided for @tuitionAdjustmentsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Không có điều chỉnh nào cho hóa đơn này.'**
  String get tuitionAdjustmentsEmpty;

  /// No description provided for @tuitionAdjustmentDiscount.
  ///
  /// In vi, this message translates to:
  /// **'Giảm trừ'**
  String get tuitionAdjustmentDiscount;

  /// No description provided for @tuitionAdjustmentSurcharge.
  ///
  /// In vi, this message translates to:
  /// **'Phụ thu'**
  String get tuitionAdjustmentSurcharge;

  /// No description provided for @tuitionAdjustmentRefund.
  ///
  /// In vi, this message translates to:
  /// **'Hoàn tiền'**
  String get tuitionAdjustmentRefund;

  /// No description provided for @tuitionReceiptTitle.
  ///
  /// In vi, this message translates to:
  /// **'Biên lai thu tiền'**
  String get tuitionReceiptTitle;

  /// No description provided for @tuitionReceiptNumber.
  ///
  /// In vi, this message translates to:
  /// **'Số biên lai'**
  String get tuitionReceiptNumber;

  /// No description provided for @tuitionReceiptPaidAt.
  ///
  /// In vi, this message translates to:
  /// **'Thời gian thu'**
  String get tuitionReceiptPaidAt;

  /// No description provided for @tuitionReceiptMethod.
  ///
  /// In vi, this message translates to:
  /// **'Hình thức'**
  String get tuitionReceiptMethod;

  /// No description provided for @tuitionReceiptTxnRef.
  ///
  /// In vi, this message translates to:
  /// **'Mã giao dịch'**
  String get tuitionReceiptTxnRef;

  /// No description provided for @tuitionReceiptAmount.
  ///
  /// In vi, this message translates to:
  /// **'Số tiền đã thu'**
  String get tuitionReceiptAmount;

  /// No description provided for @tuitionReceiptStudent.
  ///
  /// In vi, this message translates to:
  /// **'Học sinh'**
  String get tuitionReceiptStudent;

  /// No description provided for @tuitionReceiptClass.
  ///
  /// In vi, this message translates to:
  /// **'Lớp'**
  String get tuitionReceiptClass;

  /// No description provided for @tuitionMethodCash.
  ///
  /// In vi, this message translates to:
  /// **'Tiền mặt'**
  String get tuitionMethodCash;

  /// No description provided for @tuitionMethodBankTransfer.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển khoản'**
  String get tuitionMethodBankTransfer;

  /// No description provided for @tuitionMethodEwallet.
  ///
  /// In vi, this message translates to:
  /// **'Ví điện tử'**
  String get tuitionMethodEwallet;

  /// No description provided for @tuitionMethodOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get tuitionMethodOther;

  /// No description provided for @tuitionStatusOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get tuitionStatusOverdue;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
