# Research References

| Nguồn | Nội dung đã dùng | Quyết định áp dụng |
|---|---|---|
| Source backend `Loc5783/school-management-api@Khoa` (e89df50): `backend/src/saas/routes/*`, `controllers/*`, `services/studentAccessService.js`, `schoolDataAccessService.js`, `saas/utils/saasMode.js`, `saas/middlewares/schoolAuthMiddleware.js` | Hợp đồng API thực tế, mã lỗi, phạm vi quyền, gate module | Nguồn sự thật cho API contract; Swagger chỉ tham khảo |
| `frontend/src/api/*.js`, `pages/ParentPortal.jsx`, `DailyCare.jsx`, `PickupManagement.jsx`, `Messages.jsx` | Luồng nghiệp vụ web hiện hữu | Đối chiếu payload, không sao chép dashboard web |
| `IMPLEMENTATION.md`, `school_mobile_prototype.html` (người dùng cung cấp) | Kế hoạch, ma trận API, token màu, luồng màn hình | Theo token màu/IA; prototype chỉ là visual spec |
| Flutter docs — App architecture recommendations (docs.flutter.dev/app-architecture) | Tách UI/data, repository, DI, test | Áp dụng; dùng BLoC thay ViewModel theo yêu cầu |
| `felangel/bloc` — bloc 9.2.2, flutter_bloc 9.1.2, bloc_concurrency 0.3.1, bloc_test 10.0.1 (pub.dev, phiên bản lock) | Event/State, transformer `restartable/droppable/sequential`, `blocTest` | Toàn bộ state nghiệp vụ; không Cubit |
| `cfug/dio` 5.11.1 | Interceptor, CancelToken, HttpClientAdapter (test) | ApiClient, retry chỉ GET, adapter giả trong test |
| `flutter/packages` — go_router 18.1.4 (`StatefulShellRoute`), animations 3.0.0 | Shell giữ state tab, redirect | Router + guard; motion Material |
| flutter_secure_storage 11.2.0 | Keychain/Keystore, `first_unlock_this_device` | Lưu JWT, không đồng bộ iCloud |
| Material Design 3 (m3.material.io) | Navigation bar/rail, color roles, touch target 48dp | Theme, adaptive layout ≥840dp rail |
| Apple HIG | Cupertino transition, safe area | Chuyển cảnh iOS, SafeArea |
| OWASP MASVS (mas.owasp.org) | Lưu trữ an toàn (MASVS-STORAGE), mạng (MASVS-NETWORK), không log dữ liệu nhạy cảm | Secure storage, HTTPS prod, cleartext chỉ debug, redacted log, allowBackup=false |
| Very Good Templates (VeryGoodOpenSource) | Cấu trúc flavor/l10n/test | Tham khảo cách tách env bằng dart-define; không dùng template (có Cubit) |
| Brightwheel, ClassDojo, Famly, Kinderpedia (sản phẩm công khai) | Mẫu IA: timeline sổ chăm sóc, check-in/out, tin nhắn giáo viên | Chỉ tham khảo mô hình UX; không sao chép thương hiệu/hình ảnh |

Giấy phép: tất cả package dùng giấy phép BSD-3/MIT (pub.dev). Không sao chép mã nguồn bên ngoài vào dự án.
