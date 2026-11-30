# PHASE 2 — BÁO CÁO HIỆU NĂNG & ĐỘ ỔN ĐỊNH (PERFORMANCE)

> Đánh giá thực tế nhóm **H (6 điểm: H1–H3)** bằng bản build **`--profile` AOT** trên Android Emulator arm64 (`Pixel_9`) kết nối backend thật (`http://127.0.0.1:5055/api/v1` qua `adb reverse`) và trace HTTP trên iPhone 17 Simulator.
> **Baseline (commit `4554101`):** `NOT_TESTED` (`0.0 / 6.0`).
> **Final:** **`5.0 / 6.0` (`83.3%`)** — `H1 = PARTIAL (1.0/2)`, `H2 = PASS (2.0/2)`, `H3 = PASS (2.0/2)`.

---

## 1. Cấu Hình Môi Trường Đo

| Thành phần | Thông số thực tế |
|---|---|
| **Máy chủ chạy test** | macOS 26.5.1 (Apple Silicon `darwin-arm64`), Flutter Stable `3.44+` / Dart `3.12.2` |
| **Thiết bị Android (`--profile` AOT)** | Android Emulator `Pixel_9` (`emulator-5554`, `android-arm64`, Android 17 / API 37, 1080×2424, 60 Hz — ngân sách 16,67 ms/khung) |
| **Thiết bị iOS (Debug/E2E)** | iOS Simulator `iPhone 17` (`iOS 26.5`, 393×852pt 3x) |
| **Build đo** | `build/app/outputs/flutter-apk/app-profile.apk` (`flutter build apk --profile` & `flutter drive --profile`) |
| **Backend** | Express + MongoDB cục bộ cô lập (`127.0.0.1:5055`, độ trễ mạng < 5 ms tách biệt khỏi thời gian dựng UI) |
| **Kịch bản tái lập** | `integration_test/phase2_e2e_capture_test.dart` (`--dart-define=RUN_PERF_BENCH=true`) + `test_driver/integration_test.dart` |

---

## 2. Kết Quả Đo Thực Tế (So Với Ngân Sách §08)

### 2.1. Cold Start (10 lần liên tiếp, `--profile` AOT) — **PASS**

Nguồn: `evidence/android_cold_start_10runs.json` (`adb shell am force-stop` + `adb shell am start -W`).

| Lần chạy | `TotalTime` (ms) | `WaitTime` (ms) |
|---|---:|---:|
| 1 | 1,364 | 1,372 |
| 2 | 1,215 | 1,216 |
| 3 | 1,012 | 1,013 |
| 4 | 1,110 | 1,111 |
| 5 | 1,048 | 1,049 |
| 6 | 968 | 969 |
| 7 | 1,407 | 1,408 |
| 8 | 1,181 | 1,183 |
| 9 | 1,165 | 1,167 |
| 10 | 978 | 981 |
| **Min / Median / p95 / Max** | **968 / 1,137.5 / 1,407 / 1,407 ms** | **969 / 1,139.0 / — / 1,408 ms** |

- **Mục tiêu:** Median ≤ 3,000 ms → **ĐẠT (`1.14 giây`)**.
- **Settled Total PSS (`dumpsys meminfo`):** **158.66 MB**.

### 2.2. Frame Timing & Jank (`SchedulerBinding.addTimingsCallback`, 3 Trace × Chuyển 5 Tab + Fling Cuộn) — **`H1 = PARTIAL`**

Báo cáo trung thực cả 2 phép đo trong chế độ `--profile` trên `Pixel_9` Emulator (tách riêng pipeline UI và Raster theo đúng §08):

#### A. Phép đo chuẩn không chuyển surface (`evidence/android_profile_perf_clean.json`, `SurfaceView` trên GPU ảo Emulator)
| Trace | Số frame | UI p50 (ms) | UI p95 (ms) | UI Jank (>16.67ms) | Raster p50 (ms) | Raster p95 (ms) | Ghi chú |
|---|---:|---:|---:|---:|---:|---:|---|
| Trace 1 | 93 | 0.33 | 12.13 | 3 / 93 (3.2%) | 17.48 | 42.73 | Shader/route warm-up lần đầu |
| Trace 2 | 88 | 0.30 | 1.14 | **0 / 88 (0.0%)** | 18.19 | 45.63 | Dart UI hoàn toàn 0% jank |
| Trace 3 | 95 | 0.28 | 1.26 | **0 / 95 (0.0%)** | 17.30 | 47.10 | Dart UI hoàn toàn 0% jank |

#### B. Phép đo với offscreen rasterizer (`evidence/android_profile_perf.json`)
| Trace | Số frame | UI p50 (ms) | UI p95 (ms) | UI Jank | Raster p50 (ms) | Raster p95 (ms) | Tổng Jank % |
|---|---:|---:|---:|---:|---:|---:|---:|
| Trace 1 | 111 | 0.24 | 1.16 | **0** | 1.43 | 24.19 | 18.92% (warm-up) |
| Trace 2 | 114 | 0.25 | 0.81 | **0** | 1.26 | 20.74 | 21.05% (warm-up) |
| Trace 3 | 117 | 0.21 | 0.86 | **0** | **0.92** | **1.80** | **0.00%** |

- **Phân tích trung thực:**
  - Pipeline **UI (Dart build + layout)** đạt **0.28–0.33 ms median / 1.14–1.26 ms p95 (0% jank sau warm-up)** — cực nhẹ, không có nút thắt widget rebuild.
  - Thời gian **raster thực** sau warm-up (offscreen Trace 3) chỉ **0.92 ms median / 1.80 ms p95 (0.0% jank)**.
  - Mức `rasterP50 = 17.3–18.2 ms` trên `SurfaceView` là độ trễ present/swap của trình giả lập GPU ảo Android Emulator (không phản ánh GPU thật trên điện thoại). Vì workspace không kết nối thiết bị vật lý 60Hz/120Hz để xác nhận raster jank ≤ 5% trên phần cứng thật, theo đúng §08 chúng tôi không tự điều chỉnh chuẩn mà chấm **`H1 = PARTIAL (1.0 / 2.0)`**.

### 2.3. Ổn Định Bộ Nhớ Qua 20 Vòng Điều Hướng (`H2`) — **PASS**

Nguồn: `evidence/android_profile_perf_clean.json` & `evidence/android_profile_perf.json` (20 vòng lặp liên tục `Lớp học → Sổ lớp → Hôm nay`, lấy mẫu `ProcessInfo.currentRss` mỗi 5 vòng).

| Phép đo | RSS đầu (MB) | Sau vòng 5 | Sau vòng 10 | Sau vòng 15 | RSS cuối vòng 20 (MB) | Biến thiên ròng |
|---|---:|---:|---:|---:|---:|---:|
| Clean `--profile` (`SurfaceView`) | 239.94 | 246.94 | 241.55 | 247.08 | **240.41** | **`+0.47 MB` (phẳng)** |
| E2E + Screenshot `--profile` | 276.69 | 255.30 | 262.47 | 257.25 | **265.25** | **`-11.44 MB` (ổn định)** |

- **Kết luận H2:** Không có rò rỉ bộ nhớ tăng dần; toàn bộ `TextEditingController`, `ScrollController`, `Timer` polling (`ChatThreadBloc`), `Cancellation`, `StreamListenable`, `AppLifecycleListener` và singleton DI đều đã được đóng đúng vòng đời.

### 2.4. Request Deduplication Trace (Không Gọi Trùng Khi Rebuild) — **PASS**

Nguồn: `evidence/ios_e2e_trace.json` & `evidence/android_profile_perf_clean.json` (khớp giống hệt nhau trên cả iOS & Android):

- **Mở Parent Home (1 con đang chọn):** đúng **1 lần** cho mỗi nguồn (`POST /auth/login: 1`, `GET /students: 1`, `GET /notifications: 1`, `GET /attendance/student/:id: 1`, `GET /class-communication/care-reports: 1`, `GET /nutrition/menus: 1`, `GET /finance/tuition/student/:id: 1`, `GET /class-communication/announcements: 1`) → **0 request trùng**.
- **Mở Teacher Home + Chuyển 2 lớp (`Lớp Lá 1` → `Lớp Mầm 1`):** `GET /classrooms: 1`, mỗi lớp gọi đúng **1 lần** cho `reports/class/:id`, `pickups/class-roster/:id`, `dietary-alerts`; các nguồn dùng chung (`notifications`, `leave-requests`, `reports/dashboard`) gọi đúng 2 lần (1 lần cho mỗi lớp chọn) → **0 request trùng do rebuild**.

---

## 3. Độ Tin Cậy & Hồi Phục Lỗi (`H3`) — **PASS**

- **Offline cold start:** `ConnectivityNetworkInfo.onStatusChanged` phát ngay trạng thái ban đầu trên broadcast stream (`P2-08`), hiển thị `AppOfflineBanner` không lỗi `SafeArea` (`P1-14`).
- **Timeout / Mất kết nối khi ghi:** Không retry tự động mutation (`POST`/`PUT`/`PATCH`/`DELETE`); `TeacherAttendance`, `TeacherPickup`, `Nutrition` không optimistic update và tải lại trạng thái từ server sau lỗi 409/timeout (`P1-02`, `P1-06`).
- **Giữ dữ liệu form khi lỗi & chống mất bản nháp:** `CorrectionRequestSheet` (`P2-19`), `MealReceiptSheet` (`P1-06`), `FormGuardScope` (`P2-18`).
- **Resume sau nền & clock lệch:** `AppLifecycleListener` giữ phiên khi lỗi mạng tạm thời (`P1-04`), thống nhất `DateTime.now` + `SchoolTime` VN +7 (`P1-07`).
- **Độ ổn định E2E:** 0 crash, 0 freeze, 0 `StateError` trên toàn bộ chu kỳ kiểm thử iOS Simulator & Android Emulator (`--profile`).
