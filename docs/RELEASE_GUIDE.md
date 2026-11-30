# Release Guide — School Mobile

## 1. Yêu cầu môi trường

- Flutter Stable `3.44.4+` (Dart `3.12+`)
- Android SDK (chấp nhận license bằng `flutter doctor --android-licenses`)
- macOS + Xcode 26+ (nếu build iOS)

## 2. Cấu hình môi trường (`--dart-define`)

Ứng dụng **không** hard-code địa chỉ máy chủ. Truyền cấu hình lúc chạy/build:

| Biến | Giá trị | Ghi chú |
|---|---|---|
| `APP_ENV` | `dev` \| `staging` \| `prod` | `staging`/`prod` **bắt buộc HTTPS** |
| `API_BASE_URL` | VD `https://api.example.vn/api/v1` | Đường dẫn gốc có `/api/v1` |

Ví dụ chạy phát triển:
```bash
cd mobile
flutter pub get
# Máy thật cùng mạng Wi-Fi LAN:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://192.168.1.150:5001/api/v1
# Android Emulator trỏ tới backend chạy trên chính máy host:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1
# iOS Simulator trỏ tới backend cục bộ:
flutter run --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5001/api/v1
```

## 3. Cổng kiểm tra trước khi phát hành

```bash
cd mobile
dart run tools/merge_arb.dart && flutter gen-l10n
dart format --output=none --set-exit-if-changed lib test integration_test tools
flutter analyze
./tools/check_file_length.sh
flutter test --coverage
# Kiểm thử hợp đồng API thật trên máy chủ staging/local dữ liệu giả (KHÔNG dùng production):
flutter test test/integration/live_api_contract_test.dart --dart-define=LIVE_API_URL=http://127.0.0.1:5055/api/v1
```

## 4. Build phát hành

### Android
```bash
# Debug APK (chỉ debug mới bật cleartext HTTP cho LAN):
flutter build apk --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://10.0.2.2:5001/api/v1

# Release APK / AppBundle (HTTPS bắt buộc; cấu hình signingConfig keystore trước khi phát hành Store):
flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
flutter build appbundle --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```

### iOS
```bash
# Simulator:
flutter build ios --simulator --debug --dart-define=APP_ENV=dev --dart-define=API_BASE_URL=http://127.0.0.1:5001/api/v1
# Release (cần Team ID & Provisioning Profile trong Xcode):
flutter build ipa --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1
```

## 5. Checklist trước khi mở production

- [ ] Backend đã deploy bản sửa `fix/class-care-report-upsert` (`PUT /class-communication/care-reports`).
- [ ] Backend đã đổi mật khẩu mặc định (`admin/123456`) và thiết lập `JWT_SECRET` đủ mạnh (≥ 32 ký tự).
- [ ] Kiểm tra CORS/TLS hợp lệ cho `API_BASE_URL` (chứng chỉ hợp lệ, không self-signed).
- [ ] Ký release APK/AAB bằng keystore bảo mật (không commit `keystore.properties` hay `.jks` lên Git).
- [ ] Smoke test thủ công trên thiết bị thật hai vai trò `parent` và `teacher` với tài khoản staging.
