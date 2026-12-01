# Báo Cáo Đo Đạc Hiệu Năng & Kích Thước Build (PERFORMANCE_REPORT)

- **Ngày đo:** 30/11/2026
- **Nhánh:** `feature/khoa-mobile-complete`
- **Nguồn dữ liệu thô:** `mobile/docs/final_audit/evidence/ios_perf_data.json` (thu thập tự động từ `flutter drive` trên **iPhone 17 Simulator**, iOS 26.5, kết nối backend `Khoa` cô lập trên `127.0.0.1:5056`).
- **Lưu ý minh bạch:** iOS Simulator chạy chế độ Debug JIT (không hỗ trợ AOT `--profile`); Android emulator `Pixel_9` không khởi chạy được ở đầu phiên do giới hạn dung lượng đĩa máy chủ trước khi dọn cache. Toàn bộ số liệu dưới đây là số liệu đo thật không nội suy.

---

## 1. Số Lượng Yêu Cầu API (Chống Gọi Trùng / Over-fetching)

### Parent Home (tải lần đầu sau đăng nhập)
| Endpoint | Số lần gọi | Đánh giá |
|---|---:|---|
| `POST /auth/login` | `1` | Chuẩn |
| `GET /students` | `1` | Chuẩn |
| `GET /notifications` | `1` | Chuẩn |
| `GET /attendance/student/:id` | `1` | Chuẩn |
| `GET /class-communication/care-reports` | `1` | Chuẩn |
| `GET /nutrition/menus` | `1` | Chuẩn |
| `GET /finance/tuition/student/:id` | `1` | Chuẩn |
| `GET /class-communication/announcements` | `1` | Chuẩn |

**Kết luận:** **`0` request trùng lặp** trên luồng khởi động Phụ huynh.

### Teacher Home (tải Lớp Lá 1 sau đó chuyển sang Lớp Mầm 1)
- `POST /auth/login`: `1`, `GET /classrooms`: `1`.
- Các endpoint theo từng lớp (`/reports/class/:id`, `/pickups/class-roster/:id`, `/nutrition/classrooms/:id/dietary-alerts`): đúng **`1` lần cho mỗi lớp được chọn**; request cũ bị hủy sạch qua `restartable()` + `Cancellation` khi chuyển lớp nhanh.
- Các endpoint cấp giáo viên (`/notifications`, `/attendance/leave-requests`, `/reports/dashboard`): `2` lần tương ứng 2 lần nạp lớp (mặc định + sau khi chuyển lớp).

---

## 2. Thời Gian Khung Hình (Frame Timings — 3 Lượt Chuyển Đủ 5 Tab Giáo Viên + Cuộn)

Workload: 3 lần lặp độc lập, mỗi lần chuyển lần lượt 5 tab (`Lớp học` → `Chăm sóc` → `Tin nhắn` → `Cá nhân` → `Hôm nay`) và cuộn danh sách (138 frame/lượt; ngân sách 60 Hz = `16,67 ms`).

| Lượt đo | Số frame | UI p50 (ms) | UI p95 (ms) | Raster p50 (ms) | Raster p95 (ms) | UI jank (>16,67 ms) | Raster jank | Tỷ lệ jank (%) |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Trace 1 | 138 | 1,46 | 8,66 | 0,86 | 1,80 | 4 | 0 | 2,90% |
| Trace 2 | 138 | 1,46 | 8,32 | 0,85 | 1,65 | 3 | 0 | 2,17% |
| Trace 3 | 138 | 1,16 | 8,04 | 0,84 | 1,59 | 4 | 0 | 2,90% |

- **UI p95 (`8,04 – 8,66 ms`)** và **Raster p95 (`1,59 – 1,80 ms`)** đều thấp hơn rất nhiều ngưỡng `16,67 ms` (thậm chí ngay cả trong Debug JIT của Simulator), **`0` raster jank frame**.
- Tối ưu giao diện đã áp dụng: `BlocSelector` / `buildWhen` tách nhỏ vùng rebuild, không phát side effect trong `build()`, dùng `ListView.builder` cho danh sách dài, và hủy request/timer chuẩn xác khi `close()` BLoC.

---

## 3. Ổn Định Bộ Nhớ (Stress Test 20 Vòng Chuyển Tab & Cuộn Liên Tục)

| Chỉ số | Giá trị đo thật |
|---|---:|
| RSS lúc bắt đầu (`rssStartMb`) | `626,86 MB` |
| Chuỗi mẫu mỗi 5 vòng (`rssSamplesEvery5LoopsMb`) | `626,86 → 631,27 → 580,14 → 600,61 → 594,86 MB` |
| RSS khi kết thúc vòng 20 (`rssEndMb`) | `594,86 MB` (`-32,00 MB` so với mốc đầu) |
| Đỉnh tạm thời (`maxRssMb`) | `851,63 MB` |

**Kết luận bộ nhớ:** Không xuất hiện hiện tượng tăng RSS tuyến tính hay rò rỉ bộ nhớ sau 20 vòng lặp chuyển tab liên tục (GC thu hồi ổn định về vùng ~595 MB). `StreamListenable`, `GetIt` singletons và tất cả `BLoC` đều giải phóng tài nguyên sạch.

---

## 4. Kích Thước Gói Cài Đặt (Build Artifacts — Đo Thực Tế)

Tất cả bản Release đều biên dịch với `--dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1`, bật R8 minify + resource shrinking và tree-shake MaterialIcons (giảm `98,1%` dung lượng font icon: `1.645.184 B → 31.080 B`).

| Mục tiêu build | Lệnh thực thi | Thời gian | Kích thước thực tế | Kết quả |
|---|---|---:|---:|---|
| Android Debug APK | `flutter build apk --debug` | 7,5s | `163 MB` | **PASS** |
| Android Universal Release APK | `flutter build apk --release --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://chaosin3d.io.vn/api/v1` | 47,4s | `65,3 MB` | **PASS** |
| Android Split Release (`armeabi-v7a`) | `flutter build apk --release --split-per-abi ...` | 13,3s | `21,0 MB` | **PASS** |
| Android Split Release (`arm64-v8a`) | `flutter build apk --release --split-per-abi ...` | 13,3s | `23,2 MB` | **PASS** |
| Android Split Release (`x86_64`) | `flutter build apk --release --split-per-abi ...` | 13,3s | `24,7 MB` | **PASS** |
| iOS Release App (`--no-codesign`) | `flutter build ios --release --no-codesign ...` | 31,1s | `22,0 MB` (`Runner.app`) | **PASS** |
