# 02 — Nhật ký triển khai Production Hardening (Implementation Log)

Tất cả thay đổi thực hiện tuần tự trên nhánh `fix/production-hardening-v1` (gốc `32b5a0a`), giữ nguyên Clean Architecture feature-first và 100% BLoC Event/State (`0` Cubit), không đụng `backend/`, `main`, hay `Khoa`.

## 1. Chuỗi Commit trên `fix/production-hardening-v1`

| Thứ tự | Commit | Phase | Hạng mục xử lý | Tóm tắt thay đổi chính |
|---|---|---|---|---|
| 1 | `0c91e7f` | Phase 0 | `HN-R01`, `HN-R12` | Gỡ `-e file:///Users/MAC/...` khỏi `tools/asset_pipeline/requirements.lock`; thêm test `T-R01-01`; nâng cấp `.github/workflows/mobile-asset-pipeline-ci.yml` (pin SDK/Python/Node, tách job, coverage artifact, kiểm tra âm tính release signing); tạo `.github/workflows/mobile-release.yml` ký AAB chuẩn production. |
| 2 | `2f168c8` | Phase 1A | `HN-R02`, `HN-R03`, `HN-R04`, `HN-R05` | Thêm `StorageFailure`, tuần tự hóa + fail-closed `SecureTokenStorage` (`_serialize`, `_generation`, `_revokedInSession`), bọc đọc token trong `guardResult`, cô lập `setLastSchoolCode`; thêm `LogoutOutcome` & `RemoteRevocationStatus` + cảnh báo trung thực trên `LoginPage`; thêm `_epoch` thống nhất trong `AuthBloc`, kiểm tra `generation` cho cả `skipAuth` trong `ApiClient`, gắn `userId/tenantId` vào `AuthUserProfileSynced`; hợp nhất kiểm tra bất biến `AuthMapper.session` cho cả `/auth/login` và `/auth/me`. |
| 3 | `59e423d` | Phase 1B | `HN-R06`, `HN-KI04`, `HN-R07` | Thêm `PickupRosterFilter.unmarked`, thống nhất nguồn đếm `totalCount/presentCount/waitingCount/unmarkedCount/departedCount/absentCount` giữa StatTile & FilterChip, thêm `AppNoticeBanner` cảnh báo học sinh chưa điểm danh; tách `ClassSwitcher` khỏi `AppBar` của `TeacherPickupPage`; gia cố `TeacherPickupOtpBloc`/`Sheet` + tách `TeacherPickupOtpVerifyStep` (lỗi/rỗng/phân trang tìm kiếm, reset form & khóa đổi bé khi busy, countdown `expiresAt` đồng bộ clock/resume, `unknownOutcome`, thông báo tách OTP khỏi bàn giao). |
| 4 | `9e2d4aa` | Phase 1C | `HN-R11` | Thêm `MethodChannel('vn.hoanang.school/privacy_shield')`: Android bật/tắt `FLAG_SECURE` (`MainActivity.kt`), iOS gắn blur cover đồng bộ khi `sceneWillResignActive`/`applicationWillResignActive` (`SceneDelegate.swift`, `AppDelegate.swift`), cầu nối `NativePrivacyShield` gắn vào `SchoolApp`; nâng cấp `PrivacyRevealButton` tự động ẩn khi app rời foreground hoặc quá 60s ở `AccountProfileCard`, `PersonalProfileView`, `PayrollView`. |
| 5 | `6e5f8cf` | Phase 2 | `HN-R08`, `HN-R09`, `HN-R10`, `HN-A09` | Thêm `DeliveryState.unknown`, `clientMessageId`, tự đối chiếu tin nhắn timeout trên server khi refresh và nút "Kiểm tra lại"; sửa `markRead` chỉ chốt `_confirmedMarkReadId` sau khi thành công + gộp `_queuedMarkReadId` + khôi phục polling sau lỗi refresh; nâng cấp `RetryPolicyInterceptor` & `parseRetryAfterHeader` (HTTP-date + delta-seconds, không retry `503 MAINTENANCE_MODE`/SSL/mutation, tôn trọng tổng deadline `25s`, `_waitCancellable`); thêm `RedactedLogger`; sửa liên kết chết & số lượng feature trong `mobile/README.md`. |

## 2. File mới tạo trong đợt Hardening

- `.github/workflows/mobile-release.yml`
- `mobile/lib/core/platform/native_privacy_shield.dart`
- `mobile/lib/core/logging/redacted_logger.dart`
- `mobile/lib/features/pickups/presentation/widgets/teacher_pickup_otp_verify_step.dart`
- `mobile/test/core/storage/token_storage_test.dart`
- `mobile/test/core/platform/native_privacy_shield_test.dart`
- `mobile/test/core/network/retry_policy_test.dart`
- `mobile/test/core/logging/redacted_logger_test.dart`
- `mobile/docs/production_hardening/00_BASELINE.md` .. `09_FINAL_SCORECARD.md` + `evidence/verification_summary.md`

## 3. Tuân thủ quy chuẩn `mobile/AGENTS.md`

- Mọi tệp Dart viết tay đều `<= 350` dòng (`check_file_length.sh`: `0` lỗi; tệp lớn nhất `344` dòng).
- Định dạng 120 ký tự/dòng (`dart format -l 120 --output=none --set-exit-if-changed`: `0` sai khác).
- Không có `Cubit`, không có `print()`, không có `TODO`/`FIXME`, không có vòng phụ thuộc (`check_architecture.dart`: `0` vi phạm trên `446` tệp).
- Mọi chuỗi bản địa hóa cập nhật qua `lib/l10n/arb/fragments/*.arb` rồi sinh lại bằng `dart run tools/merge_arb.dart && flutter gen-l10n` (`932` khóa đồng bộ `vi`/`en`).
