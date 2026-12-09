# Kindexa — hoàn thiện mobile ngày 09/12/2026

**Phạm vi do chủ sở hữu chốt:** hoàn thiện chức năng mobile theo API hiện có, sửa UI/UX, kiểm thử và CI phục vụ ứng dụng. Không có mã backend, database, endpoint mới hoặc server được nhúng vào sản phẩm.

**Mốc audit:** 9c9cc7f0deb7463d459aaf276952f933e1131767. **Mốc developer đã tích hợp:** 45d9c0056e1675c86375b076370c2d71f07f4afd. **Nhánh công việc:** codex/kindexa-developer-remediation. Cập nhật developer về kiểm thử và golden đã được giữ; bốn ảnh menu/trang chủ phụ huynh thay đổi tiếp theo bố cục chữ mới.

**Trạng thái kiểm định:** **CONVERGED & VERIFIED trong phạm vi mobile đã chốt**. Full local gate trả exit 0; cả hai workflow Quality và Hardening trên GitHub đã SUCCESS, gồm canonical golden Ubuntu và build Android/iOS Simulator. Điểm và tuyên bố full-stack của hồ sơ cũ là lịch sử, không thay bằng chứng mobile hiện tại.

**Commit mã đã kiểm chứng:** [`a64c010a11fb232f7ee09de1907b704997e713df`](https://github.com/danhhoa20005/kindexa/commit/a64c010a11fb232f7ee09de1907b704997e713df). **Bản review:** [draft PR #15 vào developer](https://github.com/danhhoa20005/kindexa/pull/15). Các commit chốt hồ sơ sau mốc này chỉ cập nhật tài liệu; kết quả dưới đây giữ nguyên attribution cho commit mã đã chạy.

## 1. Tài liệu để sử dụng và review

- [Ma trận nghiệm thu 28 phân hệ và 7 vai trò](MOBILE_ACCEPTANCE_MATRIX.md): chức năng, giới hạn quyền, contract, test và tiêu chuẩn UI/UX theo từng phân hệ.
- [Prompt cho agent làm đến khi hoàn thành](AGENT_PROMPT_MOBILE_ONLY.md): phạm vi mobile, quy trình Spec Kit, chuẩn kiểm chứng và điều kiện kết thúc.
- [Bảng điểm mobile và điều kiện đạt 9–10](SCORECARD_MOBILE.md): rubric, mức đánh giá, độ tin cậy và bằng chứng cần bổ sung cho từng hạng mục.
- [Kết quả kiểm chứng có cấu trúc](verification.json) và [hash của 98 file đầu vào thay đổi](source-manifest.json): kết quả, môi trường, phạm vi, LCOV và source đã kiểm tra.
- [Spec 006](../../../specs/006-hoa-nang-9-10-upgrade/spec.md), [kế hoạch](../../../specs/006-hoa-nang-9-10-upgrade/plan.md), [Phase 15–16, T064–T092](../../../specs/006-hoa-nang-9-10-upgrade/tasks.md): truy vết yêu cầu đến thay đổi và nghiệm thu.

## 2. Chức năng và tính đúng đắn đã sửa

### Bảo vệ, bàn giao trẻ và ngày làm việc

Roster phải khớp lớp, ngày và học sinh; danh sách thiếu/sai dạng, ID học sinh trùng hoặc pickup liên kết sai bị từ chối. Thao tác ghi chưa rõ kết quả giữ khóa chung, không bị undo, arrival, OTP hay GET không liên quan xóa mất. Đối soát handover/undo phải thấy đúng kết quả của đúng đối tượng, không chỉ thấy học sinh xuất hiện trong roster.

Ngày làm việc dùng giờ trường. Timer, resume và kiểm tra ngay trước mutation xử lý việc qua nửa đêm; modal giữ ngày gốc. Ngày lịch sử chỉ đọc. Với OTP mà API chưa có read receipt phù hợp, ứng dụng giữ trạng thái chưa rõ thay vì báo đã xác minh từ roster.

### Thu học phí và khôi phục thao tác đang chờ

Payload và Idempotency-Key của khoản thu được giữ bất biến trong BLoC. Khóa ghi áp dụng xuyên các nhóm event, gồm lúc reload sau ghi; đổi bộ lọc, đọc lỗi hoặc mở hóa đơn khác không tạo intent mới. GET lịch sử thu chỉ xác minh đã đọc đúng hóa đơn, không tự chứng minh POST trước đó thành công/thất bại.

Sau GET đúng phạm vi thành công, người dùng có thể chủ động gửi lại **đúng payload và key cũ** theo hợp đồng idempotency tài chính hiện có. Không tự retry mutation. Người dùng được đóng form khi không còn gửi; trang học phí vẫn có vùng khôi phục, kể cả dashboard tải lỗi. Mở form từ hóa đơn khác khi còn pending sẽ hiển thị yêu cầu gốc ở chế độ chỉ xem.

### Hồ sơ học sinh và đối soát nhiều trang

Đối soát tạo học sinh đọc các trang bằng API hiện có, dùng cùng scope/cancellation, kiểm tra tiến triển và giới hạn tối đa 100 trang. Chỉ dùng danh sách hoàn chỉnh để kết luận không tìm thấy hoặc trình bày ứng viên. Đổi form/đóng BLoC hủy đọc đang chạy; kết quả cũ không cập nhật form mới. Khớp họ tên/ngày sinh không được coi là khóa duy nhất để tự xác nhận.

StudentPage.paginationVerified là thông tin nội bộ mobile, tính từ các trường page, limit, total, totalPages đã có trong contract; không gửi lên API. Response thiếu hoặc mâu thuẫn metadata vẫn có thể phục vụ hiển thị danh sách thường, nhưng không đủ mở khóa đối soát lần tạo chưa rõ kết quả. Cả hai dạng danh sách rỗng hợp lệ với totalPages bằng 0 hoặc 1 đều được hỗ trợ.

### Quyền con, push, chat và cập nhật ứng dụng

- Thay đổi quyền liên kết con trong cùng tài khoản làm mất hiệu lực selection, cache/badge, deep link và response cũ trước khi tải lại. Phân biệt metadata quyền chưa có với danh sách rỗng đã xác nhận; giữ lựa chọn nếu bé vẫn còn quyền.
- Push phân biệt thu hồi đã xác nhận, đang chờ và chưa khả dụng. Không dùng token tài khoản mới để thu hồi binding của tài khoản cũ; lỗi mạng không thành xác nhận đã thu hồi.
- Chat chỉ báo thành công khi ACK hợp lệ: **success: true hoặc reportId không rỗng ở top-level/data**, theo các dạng contract hiện có. Nếu success có mặt nhưng false/null/sai kiểu thì luôn từ chối; reportId có mặt mà sai dạng cũng bị từ chối. BLoC không hiện thành công khi repository trả false.
- Bấm cài đặt cập nhật nhiều lần không hủy operation đã nhận. Vẫn có thể hủy rồi thử lại; operation cũ không ghi đè trạng thái của lượt mới.

## 3. UI/UX đã sửa

AppReadableText sử dụng layout chữ gốc và giữ đầy đủ TextScaler của hệ điều hành. Thanh điều hướng 3/4/5 tab và segmented tabs đo nhãn bằng font/scaler thực, chuyển ô sang nhiều hàng khi thiếu chỗ; không thu nhỏ chữ để che lỗi tràn. Regression dùng font Nunito, VI/EN, 320dp và 200%, kiểm tra cả vùng vẽ chữ, vùng chạm và semantics.

Lịch điểm danh chỉ dùng lưới khi đủ vùng chạm tối thiểu 48dp. Ở màn hẹp/chữ lớn, bộ chọn ngày vẫn chứa cả ngày chưa có dữ liệu và ngày tương lai. Shared chip thực sự vô hiệu hóa callback và semantics khi bị khóa.

Nút tạo lớp của hiệu trưởng chỉ hiện khi có nội dung, tránh che nút Thử lại trong trạng thái lỗi. Nhãn tab dài ở màn hình bếp không làm tràn đáy khi tiếng Anh 200%. Test báo cáo ngoài màn hình dùng thao tác cuộn thật, giữ assertion dữ liệu/quyền.

Giữ giao diện Sáng đang được sản phẩm chọn. Test/golden Tối hiện có kiểm tra tương thích component, không thêm lựa chọn giao diện Tối vào ứng dụng.

## 4. Bằng chứng kiểm thử tập trung

Các bộ dưới đây có phạm vi giao nhau; không cộng số test để suy ra tổng toàn ứng dụng.

| Nhóm | Trước sửa tương ứng | Sau sửa tập trung |
|---|---|---|
| Guard | Baseline 24 lỗi hành vi/3 ca đạt; thêm ca đối soát đúng kết quả và qua nửa đêm | 123/123 test guard đạt; 160/160 khi chạy cùng ba suite QA liên quan |
| Quyền con, updater, push | Baseline 8 lỗi hành vi/3 ca đạt | 25/25 ca đạt |
| Chữ lớn, điều hướng, lịch | Baseline 10 lỗi hành vi/1 ca đạt | 52/52 test liên quan đạt |
| Thu tiền, chat | Baseline 7 lỗi hành vi/2 ca đạt | 79/79 accounting/chat liên quan đạt; UI thu tiền 11/11 đạt |
| Chat reportId | Hai ca reportId-only thất bại trên bản chỉ nhận boolean | 30/30 repository và safety tests đạt |
| Đọc nhiều trang học sinh | 10/10 regression thất bại trước sửa | 18/18 ca đối soát đạt |
| Tin cậy metadata phân trang | 12 lỗi hành vi/13 ca đạt trước sửa confidence | 46/46 raw-repository/reconcile/list tests đạt |
| Bố cục quản lý và bếp | Full run phát hiện FAB che Retry, tràn chữ và test chưa cuộn đến nội dung lazy | 52/52 test liên quan đạt, gồm 4 regression segmented tabs mới |
| Asset pipeline | Security, vector, density, lockfile, CLI và registry | 28/28 test đạt; validate/registry strict đạt |
| Mutation controls | Positive control phải đạt trước khi thay đúng một điều kiện | 8/8 mutation được chọn bị phát hiện đúng diagnostic |

Mutation harness không coi lỗi cú pháp, thiếu tool hoặc lỗi setup là một phép thử thành công. Ca allergy thực thi parser Dart thật; tám ca được chọn không được gọi là mutation testing toàn repository. LCOV hợp record trùng tệp theo line ID và từ chối summary mơ hồ, giữ mọi floor. Chưa có bằng chứng bug LCOV này gây chênh lệch artifact lịch sử.

CI thống nhất lockfile/l10n, timezone UTC, seed 0, concurrency 2 và giữ LCOV/provenance khi gate thất bại. Floors không thay đổi: total ≥78,5%; handwritten ≥84%; domain/data/BLoC ≥85,5%; critical paths ≥90%; 28 feature giữ floor riêng 80–90%. Guard/accounting/health/nutrition/classrooms được báo riêng, không gộp vào mẫu số critical lịch sử.

## 5. Cổng toàn bộ đã chạy đạt

Lệnh `CI=true BOT=true TZ=UTC bash tools/run_quality_gates.sh --full` trả **exit 0** trên Debian 13, Flutter 3.47.9 / Dart 3.13.7, framework revision `c197ca5199e9ee5661e865596c9c07294dfab51c`. Đây là source đã sửa trên base developer `45d9c0056e1675c86375b076370c2d71f07f4afd`, không phải kết quả của base chưa sửa. Mọi đầu vào thay đổi được đối chiếu SHA-256 trong source-manifest; việc chốt tài liệu không thay mã đã kiểm tra.

| Cổng | Kết quả cuối local |
|---|---|
| Format / strict analyze | 1.268 file, 0 thay đổi format; 0 issues |
| Kiến trúc và structural ratchet | 0 vi phạm, 0 file/feature cycle, 0 vi phạm mới/tăng |
| Unit/BLoC/widget, UTC, seed 0, concurrency 2 | **1.727/1.727 PASS** |
| Golden | **14/14 PASS**, 16 phép so sánh PNG, tolerance 0% |
| Múi giờ Asia/Ho_Chi_Minh | **5/5 PASS** |
| Múi giờ America/Los_Angeles | **5/5 PASS** |
| Tổng coverage | **80,37%**, floor 78,50% |
| Mã viết tay | **85,50%**, floor 84,00% |
| Domain/data/BLoC | **87,57%**, floor 85,50% |
| Critical paths theo mẫu số hiện hành | **90,73%**, floor 90,00% |
| Ngưỡng riêng theo feature | **28/28 đạt**; nhóm safety/money bổ sung đạt 85,58% |

LCOV SHA-256: `9c1f053257f7cf6451256bdcd7ea99c9ce92a11db8c5597142a1676b9c75b76f`. Source-manifest SHA-256: `c88bbab40d4034eb74ac0e629e5bb9e2ff99eade23c65fe0fcf6ac5463853e6e`.

Local OS là Debian 13; canonical golden CI dùng Ubuntu 24.04. Hai kết quả được ghi riêng. Kết quả API thật, thiết bị thật và ký phát hành vẫn cần bằng chứng đúng môi trường.

## 6. Kết quả GitHub CI trên commit mã bàn giao

- [Mobile Engineering Quality Gates — SUCCESS](https://github.com/danhhoa20005/kindexa/actions/runs/48288541326).
- [Mobile Production Hardening & Asset Pipeline CI — SUCCESS](https://github.com/danhhoa20005/kindexa/actions/runs/48288541310).

Cả hai run có head `a64c010a11fb232f7ee09de1907b704997e713df`. Theo cơ chế pull request, runner checkout merge thử `fa05583dfbdbf56ed0b4e9cab688ade824a6c3b9`. Git-data API xác nhận hai commit có cùng toàn bộ tree `49e8850d0e721aa6dc75bea698b0768bc37341ec`. Đây là bằng chứng source đã công bố khớp source mà CI kiểm tra.

| Kiểm tra CI | Kết quả |
|---|---|
| Unit/BLoC/widget | **1.727/1.727 PASS** |
| Golden Ubuntu 24.04 | **14/14 PASS**, so sánh với tolerance 0%, không cập nhật baseline |
| Static/architecture/structural ratchet | **PASS**, 0 issues/violations/cycles mới |
| Mutation controls được chọn | **8/8**, có positive control và diagnostic phù hợp |
| Asset pipeline | **28/28 Python tests**, 25 assets validation và registry đạt |
| Flutter SVG compiler | **25/25 SVG** biên dịch thành `.vec` |
| Android debug APK | **Build PASS** |
| Android ELF | **7/7 thư viện 64-bit đạt**; 3 thư viện 32-bit không thuộc phép kiểm này |
| Android release khi thiếu khóa | **Bị chặn đúng HN-005**, có diagnostic yêu cầu keystore; không suy ra PASS từ một lỗi build bất kỳ |
| iOS Simulator | **Build debug/no-codesign PASS**, Xcode 26.6 (17F113) |
| Privacy manifest iOS | **PrivacyInfo.xcprivacy: OK** |

| Mẫu số coverage | CI | Floor |
|---|---:|---:|
| Total | **80,14%** | 78,50% |
| Handwritten | **85,24%** | 84,00% |
| Domain/data/BLoC | **86,86%** | 85,50% |
| Critical paths | **90,48%** | 90,00% |

**28/28 feature đạt floor riêng** trên CI; safety/money bổ sung đạt **85,32%**. Số đo CI và local không bị gộp hoặc thay thế bằng số cao hơn. [LCOV/provenance artifact của Quality CI](https://github.com/danhhoa20005/kindexa/actions/runs/48288541326/artifacts/16276193282) và verification.json giữ traceability. Job manual export golden bị skip đúng điều kiện; job so sánh golden thực sự đã chạy đạt. Các suite lặp giữa hai workflow không được cộng thành số test mới.

## 7. Cách chạy lại

    export CI=true BOT=true
    flutter --suppress-analytics pub get --enforce-lockfile
    TZ=UTC bash tools/run_quality_gates.sh --full
    python3 tools/record_coverage_provenance.py

Toolchain pin Flutter 3.47.9 / Dart 3.13.7. CI/BOT giữ Flutter ở chế độ CI và tránh tự dò cloud metadata. Cổng local gồm strict analyze, architecture, structural ratchet, l10n, non-golden coverage, golden 0% sai khác và hai múi giờ bổ sung. Kết quả CI theo commit được GitHub công bố trong checks của nhánh/PR; không suy ra PASS từ việc có artifact.

## 8. Ranh giới kiểm chứng trong phạm vi mobile

1. **Finance ACK:** POST payment hiện trả `Future<void>` và không yêu cầu body success. Không thêm ACK schema cho finance; test BLoC nhận MalformedResponseFailure không chứng minh mọi body 2xx lỗi của dịch vụ thật đều được phát hiện.
2. **Vòng đời pending:** intent/key khoản thu được giữ trong RAM theo lifetime BLoC, gồm đóng/mở modal và đổi bộ lọc. Không bổ sung lưu dữ liệu tài chính xuống đĩa hoặc cam kết giữ qua process restart/hủy BLoC.
3. **Công việc:** request hiện có limit: 50, filter và scope/cancellation. Contract chưa mô tả page/hasMore; không tự thêm pagination hoặc nói đã tải đủ hơn 50 nhiệm vụ.
4. **Dịch vụ thật:** synthetic API fixtures chứng minh xử lý mobile, không chứng nhận idempotency, push delivery hay snapshot server. API chưa đủ bằng chứng thì mobile giữ trạng thái chưa rõ.
5. **Thiết bị/phát hành:** TalkBack/VoiceOver trên điện thoại, camera/QR, push thật, installer, pin/nhiệt/jank và ký/phát hành Store cần môi trường tương ứng. Ghi riêng các bước này, không biến thành yêu cầu xây backend hoặc giả làm local PASS.

## 9. Spec Kit và nguyên tắc chấm điểm

Tiếp tục Spec Kit 1.4.8 đang có, spec 006, Phase 15–16 T064–T092. Không tạo dự án spec mới. Constitution 2.0.0 đồng bộ quyết định Light-only đã có, giữ chuẩn chữ OS 100% và vùng chạm 48dp. Checkbox full-stack lịch sử được giữ để truy vết, có scope amendment rõ theo chỉ đạo chỉ làm mobile.

Mục tiêu 9–10 được chuyển thành tiêu chí kiểm chứng trong ma trận nghiệm thu. Không sao chép điểm lịch sử hoặc gán 10/10 cho phần chưa chạy. Nghiệm thu cuối dựa trên source đã kiểm tra, kết quả cổng, review độc lập và giới hạn nêu trên.

Review độc lập đã đối chiếu 6 nguyên tắc constitution, 25 yêu cầu chức năng, 8 tiêu chí thành công, 6 nghĩa vụ client giao nhau và 29 task mới T064–T092. Không còn gap mã mobile có thể xử lý được phát hiện trong vòng review này. **29/29 task đã hoàn thành**; T078 có canonical Ubuntu golden, T088 có checks đúng commit/cùng tree và T089 có bảng đánh giá, evidence, handoff cùng đối chiếu convergence. Kết luận `CONVERGED & VERIFIED` áp dụng cho các công việc mobile này; không chứng nhận API thật, thiết bị thật hoặc bản Store đã phát hành.
