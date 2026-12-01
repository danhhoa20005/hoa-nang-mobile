# 00 — Baseline & Reconciled Environment Snapshot

- **Ngày chốt baseline:** 01/12/2026
- **Repository làm việc:** `/Users/MAC/Developer/school-management-mobile` (`mobile/` đồng bộ với `danhhoa20005/hoa-nang-mobile`)
- **Nhánh backend chuẩn (chỉ đọc, không sửa):** `Khoa` (`74ca36e`)
- **Commit baseline trước Hardening:** `32b5a0a` (`feature/khoa-mobile-complete`, bao gồm bản đồng bộ `aa8fbdc` trên `danhhoa20005/hoa-nang-mobile` + thiết kế Sunny Garden)
- **Nhánh triển khai Production Hardening:** `fix/production-hardening-v1` (tách từ `32b5a0a`, không sửa `main` hoặc `Khoa`)

## 1. Công cụ & Môi trường thực tế đã xác minh

| Công cụ | Phiên bản thực đo | Ghi chú |
|---|---|---|
| Flutter / Dart | `3.44.4` (stable) / Dart `3.12.2` / DevTools `2.57.0` | Khớp workflow CI pinned `3.44.4` |
| Python / uv | `Python 3.11.15` / `uv` (`/Users/MAC/.local/bin/uv`) | Khớp CI Python `3.11` |
| Node / npm | `Node v22.16.0` / `npm 10.9.2` | `npm audit --prefix tools/asset_pipeline`: 0 lỗ hổng |
| Java (Android Gradle) | OpenJDK `17.0.18` (Homebrew) | Chạy `./gradlew` thành công |
| Xcode | `26.6` (`17F113`) | `swiftc -parse` hợp lệ |
| Thiết bị vật lý Android/iOS kết nối | Không có (chỉ `macos`, `chrome` trên `flutter devices`) | Physical device E2E ghi nhận `BLOCKED_EXTERNAL` |
| Dung lượng đĩa trống | `6.8 GiB` | Tránh build artifact nặng không cần thiết |

## 2. Đối chiếu nhanh hiện trạng ở Commit `32b5a0a`

| Hạng mục | Giá trị baseline (`32b5a0a`) | Giá trị sau Hardening (`fix/production-hardening-v1`) |
|---|---|---|
| Số file Dart viết tay trong `lib/` | `443` | `446` (`+3`: `teacher_pickup_otp_verify_step.dart`, `native_privacy_shield.dart`, `redacted_logger.dart`) |
| Số phân hệ nghiệp vụ (`lib/features/`) | `21` | `21` (giữ nguyên toàn bộ, không thêm ngoài phạm vi) |
| Số lần dùng `Cubit` | `0` | `0` (100% BLoC Event/State) |
| File Dart > 350 dòng | `0` | `0` (`check_file_length.sh` PASS) |
| Vi phạm kiến trúc / vòng phụ thuộc | `0` | `0` (`check_architecture.dart` PASS) |
| `flutter analyze --fatal-infos --fatal-warnings` | `0` | `0` |
| Flutter tests (`flutter test`) | `446 / 446 PASS` | `481 / 481 PASS` (`+35` test hồi quy mới) |
| Python Asset Pipeline tests (`pytest`) | `27 / 27 PASS` (lỗi lockfile trên CI sạch) | `28 / 28 PASS` (xác minh trên venv sạch `uv pip install -r requirements.lock`) |
| Tổng Line Coverage viết tay (`lcov.info`) | Chưa đo tự động | `75.44%` (`13,718 / 18,184` dòng, loại trừ `l10n/gen/`) |
| Tài sản đồ họa phê duyệt (`manifest.json`) | `24` (`21` SVG + `3` WebP, `244.5 KiB`) | `24 / 24 PASS` (`--with-flutter-compiler` + `--strict-unused`) |

## 3. Bằng chứng Git & Bảo toàn nhánh chuẩn

- `Khoa` và `origin/Khoa` giữ nguyên tại `74ca36e` (`0` thay đổi trong `backend/`).
- Không có thay đổi nào trên nhánh `main` hay thao tác `push` / `release` tự động.
