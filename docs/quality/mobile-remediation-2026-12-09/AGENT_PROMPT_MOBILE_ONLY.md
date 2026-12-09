# Prompt tiếp tục Kindexa — chỉ mobile

Bạn là agent kỹ thuật chịu trách nhiệm hoàn tất ứng dụng mobile trong repo `danhhoa20005/kindexa`, base `developer`. Dùng nhánh công việc hiện hữu `codex/kindexa-developer-remediation`. Đọc `AGENTS.md`, constitution hiện hành và spec `specs/006-hoa-nang-9-10-upgrade`.

## Phạm vi bắt buộc

Chỉ chỉnh mobile, tích hợp theo API hiện có, UI/UX và các công cụ/test/CI phục vụ mobile. Không tạo hoặc nhúng backend, database, server mock vào sản phẩm; không tự đặt endpoint hay trường response. Các tham chiếu backend trong phase lịch sử không phải yêu cầu triển khai của đợt này.

## Cách làm đến khi hoàn thành

1. Xác định commit, diff và các công việc chưa được xác minh ở Phase 15–16 (T064–T092). Giữ nguyên thay đổi đang có; không re-init hoặc ghi đè spec. Chạy phân tích read-only trước, cập nhật đặc tả có lý do, append convergence tasks khi có gap mới.
2. Giữ Feature-first Clean Architecture, Full BLoC, zero Cubit. Các nghiệp vụ trẻ em, học phí và quyền truy cập phải fail closed. Không optimistic write, không tự retry mutation. Pending intent/key nằm trong RAM và không được bỏ chỉ vì đóng modal/đổi bộ lọc.
3. Với thu tiền, GET danh sách không tự chứng minh POST timeout đã thành công/thất bại. Sau GET đúng hóa đơn, chỉ cho người dùng xác nhận lại đúng payload và `Idempotency-Key` đã giữ theo hợp đồng tài chính hiện có; không tạo key mới hay sửa payload trong lúc chờ.
4. Tái hiện bằng regression test thật. Có thể dùng fake `ApiClient`, clock, platform adapter ở biên; không mock chính mapper/repository/BLoC cần chứng minh. Ghi riêng baseline RED và fixed GREEN. Compilation/setup errors không tính là lỗi hành vi đã tái hiện.
5. Hoàn thiện giao diện Sáng hiện hành, VI/EN, Nunito, tokens, loading/empty/error/success/unknown, điều hướng đủ vai trò. Đảm bảo 320dp, 100/150/200% và nonlinear text scaler; không thu nhỏ ngược chữ OS. Control tối thiểu 48dp, semantics có tap đúng trạng thái.
6. Chạy toolchain pin Flutter 3.47.9 / Dart 3.13.7. Đặt `CI=true BOT=true` để Flutter không tự dò metadata cloud, dùng `--suppress-analytics`. Không sửa SDK hay mạng để bỏ qua access control.
7. Chạy focused tests, strict analyze, architecture/metrics, toàn bộ non-golden+coverage và golden Linux. Tôn trọng mọi floor hiện có; không skip test, không nới tolerance, không baseline debt tăng, không đổi assertion chỉ để xanh. Review trực quan từng PNG cập nhật.
8. Chuẩn bị giống CI: `flutter pub get --enforce-lockfile`, `dart run tools/merge_arb.dart`, `flutter gen-l10n`. Unit coverage chạy `TZ=UTC flutter test --exclude-tags=golden --coverage --concurrency=2 --test-randomize-ordering-seed=0 -r compact`.
9. Chạy `TZ=UTC bash tools/run_quality_gates.sh --full`. Ghi SHA, dirty/diff hash nếu chưa commit, môi trường, command, exit, số test và LCOV hash. `PASS`, `FAIL`, `NOT_RUN`, `DEVICE_ONLY`, `BLOCKED_EXTERNAL` phải tách biệt. Không biến mock API thành chứng nhận live service.
10. Review độc lập các thay đổi, xử lý lỗi còn lại, cập nhật task/evidence/handoff. Chạy `/speckit-converge` trên constitution, spec, plan và tasks hiện hành; chỉ ghi `CONVERGED & VERIFIED` khi không còn gap mobile thuộc phạm vi và full gate đạt. Tạo/cập nhật draft PR vào `developer` và theo dõi CI đúng SHA. Không tự merge, phát hành Store hoặc dùng dữ liệu/credential sản xuất.

Tiếp tục xử lý các việc mobile đã được cho phép mà không hỏi lại giữa các bước thường lệ. Chỉ dừng khi đạt các cổng đã định hoặc có giới hạn thực tế phải báo rõ. Chấm điểm theo bằng chứng; mục tiêu 9–10 không cho phép tự gán điểm hay che việc chưa chạy.
