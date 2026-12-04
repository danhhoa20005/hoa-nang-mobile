# Refactoring Guidelines — Chống Overengineering & Tái cấu trúc An toàn

Tài liệu định chuẩn cách phân tích, quyết định tách mô-đun và tái cấu trúc mã nguồn trong `mobile/`, kết hợp: *A Philosophy of Software Design* (Ousterhout), *Clean Code*, *Refactoring* (Fowler), *Working Effectively with Legacy Code* (Feathers), nguyên tắc chống overengineering (Karpathy) và kỷ luật giới hạn kích thước có baseline ratchet (Pelloux).

---

## 1. Trọng tài giải quyết xung đột: APoSD vs Clean Code

Một trong những xung đột phổ biến nhất khi AI viết hoặc tái cấu trúc code là **xé nhỏ hàm máy móc** (từ cách hiểu cực đoan *Clean Code*) đối đầu với **mô-đun sâu dễ đọc** (*APoSD*). Dự án chốt luật phân xử rõ ràng:

| Khía cạnh | Bên thắng | Quy tắc cụ thể |
|---|---|---|
| **Ranh giới mô-đun, tách class/hàm/layer** | **APoSD (Ousterhout)** | Mỗi lớp, UseCase hay hàm mới phải **che giấu nhiều độ phức tạp hơn** chi phí tạo tên và nhảy đọc mà nó sinh ra. Kéo độ phức tạp xuống tầng sở hữu để caller đơn giản nhất. |
| **Chất lượng cục bộ trong hàm** | **Clean Code** | Tên định danh rõ miền nghiệp vụ; tách truy vấn khỏi thay đổi trạng thái (CQS); loại bỏ cờ boolean đổi hành vi; dùng guard clause (early return) giữ luồng chính phẳng. |
| **Chú thích mã nguồn** | **APoSD** | Cấm comment lặp lại *WHAT*; khuyến khích DartDoc `///` tiếng Việt ghi rõ *WHY*, hợp đồng đầu vào/ra, bất biến và trường hợp biên ẩn. |

---

## 2. Quy tắc 3 phương án trước khi sửa hoặc tái cấu trúc (Pelloux Rule 3)

Trước mọi thay đổi phi tầm thường, đối chiếu nhanh 3 hướng:
1. **Sửa trực tiếp tại điểm gốc gây lỗi/phức tạp.**
2. **Đặt workaround ở lớp gọi hoặc vùng lân cận.**
3. **Tạo abstraction, lớp hoặc pipeline mới.**

**Mặc định chọn (1).** Chỉ được chọn (2) hoặc (3) khi nêu rõ được trong 1 câu lý do (1) không thể giải quyết tận gốc.

---

## 3. Quy trình Tái cấu trúc An toàn 4 bước (Fowler + Feathers)

1. **Tách riêng cấu trúc và hành vi:** Không bao giờ vừa tái cấu trúc lớn vừa thêm tính năng mới trong cùng một commit. Thứ tự chuẩn: *Tái cấu trúc chuẩn bị (Preparatory)* → *Thay đổi tính năng/sửa lỗi* → *Dọn dẹp hậu kỳ*.
2. **Khóa hành vi bằng Characterization Tests (Feathers):** Mọi vùng mã chưa có test đều được xem là legacy code. Viết bài test ghi nhận đúng hành vi hiện có và chạy **PASS trước khi sửa 1 dòng mã sản xuất nào**. Khi phụ thuộc IO/UI quá chặt, tách lõi tính toán thuần Dart trước rồi mới tạo seam tối thiểu (constructor DI).
3. **Áp dụng Quy tắc số 3 (Rule of Three):**
   - Lần 1: Viết thẳng, rõ ràng.
   - Lần 2: Chấp nhận lặp nhẹ nếu hai chỗ thuộc hai vai trò/lý do thay đổi khác nhau.
   - Lần 3: Chỉ trích xuất thành hàm/widget/component dùng chung khi các điểm gọi chia sẻ **cùng một tri thức nghiệp vụ** (không gom mã chỉ vì trùng hình thức cú pháp).
4. **Dừng đúng lúc & Siết Baseline Ratchet:** Gỡ xong mùi mã đang chặn đường thì dừng ngay. Nếu đã rút gọn được tệp/hàm cũ vượt ngưỡng trong `mobile/tools/quality_baseline.json`, chạy `dart run tools/check_quality_metrics.dart --seed` trong commit riêng để khóa tiến bộ (chỉ giảm, không bao giờ tăng trần).

---

## 4. Bảng đối chiếu 14 Mẫu Cấm & Cách Refactor Đúng (Flutter / Dart)

### 1) Overengineering & Design pattern không giải quyết bài toán thật
```dart
// XẤU: Strategy + Factory + Config cho 2 nhánh hiển thị cố định
abstract interface class BadgeStrategy { String format(int n); }
class CappedBadgeStrategy implements BadgeStrategy { ... }
class BadgeStrategyFactory { ... }

// TỐT: Hàm thuần ngắn gọn, rõ ràng, dễ test trực tiếp
String formatUnreadBadge(int count) => count > 99 ? '99+' : '$count';
```

### 2) Hàm wrapper vô nghĩa & UseCase pass-through 1-1
```dart
// XẤU: UseCase chỉ forward 1 dòng không có quy tắc miền hay phối hợp nhiều repo
class GetNoticesUseCase {
  const GetNoticesUseCase(this._repo);
  final NoticeRepository _repo;
  Future<Result<List<Notice>>> call({Cancellation? cancellation}) =>
      _repo.fetchNotices(cancellation: cancellation);
}

// TỐT: BLoC gọi thẳng NoticeRepository cho CRUD 1-1 đơn giản;
// chỉ tạo UseCase khi ghép >= 2 repository, có luật miền phức tạp hoặc dùng chung nhiều BLoC.
```

### 3) Chuỗi gọi chồng chéo nhiều tầng & Response wrapper trùng lặp
- **Xấu:** `DioResponse -> NetworkResult -> RepositoryResponse -> UseCaseResponse -> State`.
- **Tốt:** Chỉ dùng duy nhất `Result<T>` (`core/result`) từ `RepositoryImpl` (`guardResult`) tới `BLoC`.

### 4) Phụ thuộc vòng tròn (File cycle & Feature cycle)
- **Xấu:** `feature_routes.dart` import `feature_page.dart`, còn `feature_page.dart` import ngược `feature_routes.dart` để lấy đường dẫn.
- **Tốt:** Gom mọi hằng đường dẫn vào `lib/app/router/app_paths.dart` (tầng leaf không import ngược feature). Kiểm chứng: `dart run tools/check_architecture.dart`.

### 5) Callback Hell & Lồng điều kiện sâu (> 4 tầng)
```dart
// XẤU: Lồng if/else 5 tầng khó theo dõi
if (session != null) {
  if (session.user.role == UserRole.teacher) {
    if (classroomId.isNotEmpty) {
      if (!isSubmitting) { ... }
    }
  }
}

// TỐT: Guard clauses phẳng + async/await tuần tự
if (session == null || session.user.role != UserRole.teacher) return;
if (classroomId.isEmpty || isSubmitting) return;
```

### 6) God Class / God BLoC / God Service
- **Dấu hiệu:** Class ôm nhiều trách nhiệm độc lập (> 18 method), BLoC > 12 `on<Event>` handler, hoặc một `AppService` ôm cả điểm danh, học phí lẫn tin nhắn (không kết luận chỉ từ số dòng file).
- **Cách gỡ:** Tách theo ranh giới chức năng/màn hình gắn kết (mỗi màn hình hoặc luồng độc lập có BLoC riêng; tách mapper, sheet/dialog, section widget riêng khi thực sự tách trách nhiệm; rút pure calculator không giữ state). Kiểm chứng: `dart run tools/check_quality_metrics.dart`.

### 7) Logic nghiệp vụ trong UI
- **Xấu:** Gọi `ApiClient`, lọc quyền vai trò phức tạp, tính công thức học phí hay `.where`/`.sort` dữ liệu gốc ngay trong `Widget.build()`.
- **Tốt:** Đẩy tính toán/lọc/sắp xếp vào BLoC hoặc pure domain helper; Widget chỉ nhận State đã sẵn sàng hiển thị và bắn Event.

### 8) Abstract class & interface dư thừa
- **Xấu:** Bọc mọi utility nội bộ (`DateHelperInterface` + `DateHelperImpl`) dù chỉ có 1 triển khai thuần túy không cần thay thế hay mock ở biên IO.
- **Tốt:** Chỉ định nghĩa interface ở ranh giới thật sự cần đảo chiều phụ thuộc / giả lập biên (`Repository`, `Storage`, `Clock`, `Gateway`).

### 9) Chia nhỏ hàm máy móc & `_buildX()` trong Widget
- **Xấu:** Xé 1 hàm mạch lạc thành `_prepare()`, `_execute()`, `_finalize()` chỉ để giảm số dòng; hoặc tạo chuỗi hàm `Widget _buildHeader()`, `Widget _buildBody()` trong cùng `State`.
- **Tốt:** Giữ handler/hàm logic đọc tuyến tính từ trên xuống dưới (không bị chặn vì > 40 dòng nếu phẳng và gắn kết). Với Flutter UI, tách vùng giao diện thành các **`const StatelessWidget`** riêng khi giảm rebuild hoặc làm rõ cấu trúc.

### 10) Thêm dependency thừa & Cấu hình suy đoán
- **Xấu:** Thêm thư viện mới (`rxdart`, `freezed`, `dartz`, `get`) cho tác vụ mà Dart `3.12` + gói hiện có (`bloc`, `equatable`, `dio`, `Result<T>`) xử lý gọn; hoặc thêm tham số `enableExperimentalCache = false` không ai yêu cầu.
- **Tốt:** Mọi dependency mới phải chứng minh giá trị rõ ràng bằng văn bản và vượt qua rà soát license/bảo trì/kích thước binary.

### 11) Che lỗi bằng vô hiệu hóa lint hoặc test
- **Cấm tuyệt đối:** `// ignore:`, `// ignore_for_file:`, `catch (_) {}`, `skip: true`, xóa test fail hoặc tự ý nâng trần `quality_baseline.json`. Luôn sửa tận gốc nguyên nhân.

---

## 5. Giới hạn định lượng & Tín hiệu Advisory áp dụng trong `mobile/` (CODE-01)

| Chỉ số | Tín hiệu Advisory (không chặn) | Ngưỡng chặn (Error / Ratchet) | Công cụ kiểm chứng |
|---|---|---|---|
| Số dòng tệp Dart viết tay (`lib/`) | `> 250` / `> 350` dòng *(chỉ gợi ý review cohesion)* | Không chặn theo số dòng | `check_file_length.sh` & `check_quality_metrics.dart` |
| Số dòng hiệu dụng hàm logic | `> 40` dòng *(chỉ gợi ý review; miễn `Widget build` & constructor)* | Không chặn theo số dòng | `check_quality_metrics.dart` |
| Độ sâu lồng khối logic | — | `> 4` tầng | `check_quality_metrics.dart` |
| Tham số vị trí hàm (non-constructor) | — | `> 3` tham số | `check_quality_metrics.dart` |
| Số event handler trong 1 BLoC | — | `> 12` `on<...>` | `check_quality_metrics.dart` |
| Số method trong 1 non-Widget class | — | `> 18` method | `check_quality_metrics.dart` |
| Import tương đối sâu | — | `> 4` cấp (`../../../../../`) | `check_quality_metrics.dart` |
