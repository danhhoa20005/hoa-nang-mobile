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
  /// **'Dành cho Phụ huynh và Giáo viên'**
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
  /// **'Ứng dụng di động hiện dành cho Phụ huynh và Giáo viên. Vai trò \"{role}\" vui lòng sử dụng phiên bản web của nhà trường.'**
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
