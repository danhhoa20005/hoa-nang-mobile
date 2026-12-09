# Bảng đánh giá Kindexa Mobile — 09/12/2026

**Phạm vi:** mã mobile, UI/UX và tích hợp theo API hiện có. Đánh giá này không yêu cầu xây dựng hoặc sửa backend. Kết quả cổng và commit bàn giao nằm trong [README](README.md); phạm vi từng chức năng nằm trong [ma trận 28 phân hệ, 7 vai trò](MOBILE_ACCEPTANCE_MATRIX.md).

Điểm dưới đây là **đánh giá chuyên môn dựa trên bằng chứng hiện có**, không phải kết quả do công cụ tự tính. Điểm không thay trạng thái PASS/FAIL và không chứng nhận mọi tổ hợp dữ liệu, quyền, thiết bị đều đã được kiểm tra. Không lấy trung bình các mục đã chấm để che phần chưa đủ bằng chứng.

## 1. Thang đánh giá

Chấm theo bước 0,5 điểm. Độ tin cậy được ghi riêng; thiếu bằng chứng không tự động có nghĩa là mã có lỗi.

| Mức | Điều kiện |
|---|---|
| Dưới 7 | Còn lỗi đã xác nhận hoặc thiếu chức năng quan trọng ảnh hưởng đến quyền, dữ liệu hoặc khả năng hoàn thành thao tác. |
| 7–8 | Có luồng chính và kiểm thử; tình huống lỗi, sự nhất quán hoặc kiểm chứng trải nghiệm còn hạn chế. |
| 8–8,5 | Có bằng chứng cụ thể cho tình huống lỗi và hồi phục, regression phát hiện lỗi trước sửa, giới hạn được công bố. |
| 9–9,5 | Bằng chứng đủ rộng cho chính hạng mục được chấm, cổng bắt buộc đạt trên bản bàn giao, review độc lập hoàn tất và không còn lỗi nghiêm trọng đã biết trong phạm vi. Yếu tố phụ thuộc thiết bị/API thật có kiểm chứng tương ứng. |
| 10 | Mức gần hoàn chỉnh trong phạm vi công bố, với bằng chứng đặc biệt mạnh và đại diện. Không tự đạt chỉ vì test xanh hoặc coverage cao. |

## 2. Đánh giá theo hạng mục

**Mốc đánh giá cuối:** focused regression, full local gate, review độc lập và hai workflow CI đã hoàn tất cho commit mã `a64c010`. Canonical golden, Android debug và iOS Simulator đều đạt. Bằng chứng cuối và giới hạn sử dụng điểm nằm trong README; các phép thử build không thay nghiệm thu hành trình trên thiết bị/API thật.

| Hạng mục | Điểm | Độ tin cậy | Căn cứ và phần cần thêm để đạt 9 |
|---|---:|---|---|
| Chức năng, hành trình mobile | **8,0** | Trung bình | Ma trận đủ 28 feature/7 vai trò; có contract và test hành vi, quyền, lỗi, đổi phạm vi. Để đạt 9 cần biên bản hành trình đại diện trên bản chạy, gồm thao tác liên phân hệ và module/chức danh khác nhau. Số test không thay biên bản sử dụng. |
| Tích hợp API và an toàn thao tác ghi | **8,5** | Khá trong phạm vi fixture | Khóa unknown-write, payload/key bất biến, ACK chat, danh sách đối soát nhiều trang và metadata confidence có regression cụ thể. Cần đối chiếu với môi trường API kiểm thử được phép để xác nhận các khả năng idempotency/response thực tế mà mobile đang dựa vào. |
| Phân quyền, cô lập dữ liệu phiên | **8,5** | Khá trong phạm vi mã và test | Quyền con thay đổi trong cùng tài khoản làm mất hiệu lực selection/cache/deep link/response cũ. Có kiểm tra role/module và push binding giữa tài khoản. Cần nghiệm thu thu hồi quyền, đăng xuất/đổi tài khoản và push trên môi trường tích hợp. Đây không phải điểm bảo mật toàn hệ thống. |
| UI/UX và khả năng hoàn thành thao tác | **8,5** | Khá với màn và fixture đã kiểm tra | Đã sửa chữ co ngược OS, điều hướng/segmented tabs, lịch thiếu vùng chạm, FAB che Retry và thu tiền sau đóng/mở form. Để đạt 9 cần review sử dụng trên thiết bị đại diện với bàn phím, dữ liệu dài, chuyển nền/quay lại và hành trình liên màn. Golden chỉ bao phủ các ảnh fixture được chọn. |
| Khả năng tiếp cận, ngôn ngữ | **8,0** | Trung bình–khá | Có VI/EN, 320dp/200%, OS TextScaler, vùng chạm và semantic actions ở các thành phần đã sửa. Để đạt 9 cần TalkBack/VoiceOver thật, thứ tự focus xuyên trang/modal, bàn phím và đọc hết nội dung trong hành trình đại diện. |
| Kiến trúc, khả năng bảo trì, đặc tả | **9,0** | Cao trong phạm vi mã đã review | BLoC/repository, component chung và Spec Kit có truy vết; contradiction về public API Guard BLoC đã sửa. Full local gate và CI đạt; review 6 nguyên tắc/25 FR/8 SC cùng 29 task mới không còn gap mobile có thể xử lý được phát hiện. Điểm 9 áp dụng cho hạng mục mã/đặc tả, không thay kết quả trải nghiệm thực tế. |
| Kiểm thử và khả năng tái lập | **9,0** | Cao trong phạm vi tự động | RED→GREEN, mutation positive controls, 4-tier/28-feature floors giữ nguyên, hash/provenance và golden; local cùng CI trên source có tree khớp đều đạt. CI có 1.727 test và 14 golden; không cộng suite trùng lặp hoặc xem coverage là chứng minh mọi nghiệp vụ. |
| Native và môi trường tích hợp thực | **Chưa đủ bằng chứng để chấm trải nghiệm** | Cao cho build, chưa đủ cho sử dụng | Android debug, 7/7 ELF 64-bit, chặn release thiếu keystore, iOS Simulator và privacy manifest đã PASS. Quyền camera/QR, FCM/APNs, background/resume, installer và hiệu năng vẫn cần kiểm tra sử dụng. Build thành công không chứng nhận các thao tác này đã chạy đúng trên điện thoại. |

## 3. Những giới hạn cần giữ đúng khi nghiệm thu

- **Finance:** GET lịch sử không chứng minh POST timeout đã hoàn tất; gửi lại chỉ do người dùng chủ động, đúng payload/key cũ và đúng hợp đồng hiện có. Pending nằm trong RAM theo lifetime BLoC; không cam kết sống qua process restart. API payment trả `Future<void>` nên không tự thêm yêu cầu body `success`.
- **Guard:** nếu API chưa có read receipt chứng minh xác minh OTP, mobile giữ trạng thái chưa rõ. Không suy ra OTP đã được xác minh chỉ từ roster tải lại thành công.
- **Hồ sơ học sinh:** metadata phân trang hợp lệ cho phép đối soát đủ các trang mà API khai báo; test client không chứng minh server luôn trả tổng trung thực hoặc snapshot nhất quán giữa nhiều request.
- **Công việc:** API hiện có dùng `limit: 50`, chưa có contract phân trang. Không tuyên bố đã tải đủ hơn 50 công việc hoặc thêm tham số không được đặc tả.
- **Giao diện:** giữ runtime Sáng hiện hành. Golden/component Tối phục vụ kiểm tra tương thích, không phải tính năng đổi giao diện mới được phát hành.
- **Live và native:** fixture, method-channel double, ảnh chuẩn và static check không thay log trên dịch vụ/thiết bị thật. Các bước này thuộc nghiệm thu mobile, không phải lý do yêu cầu phát triển backend.

## 4. Hồ sơ cần thu để nâng các mục còn lại lên 9

| Nhóm nghiệm thu | Thực hiện | Bằng chứng hoàn tất |
|---|---|---|
| Hành trình bảy vai trò | Dùng tài khoản kiểm thử đã được cấp, đúng API hiện có; đi qua luồng chính và lỗi/module bị tắt của mỗi vai trò. Dữ liệu kiểm thử phải được phép sử dụng. | Commit/build, cấu hình module, kịch bản, kết quả mong đợi/thực tế, ảnh hoặc video đã che dữ liệu nhạy cảm. |
| Nghiệp vụ nhạy cảm | Thu tiền, bàn giao, điểm danh, suất ăn, hồ sơ và thay đổi quyền: kiểm tra mất mạng/timeout/đổi phạm vi/qua ngày; quan sát khóa và cách đối soát. | Request/response đã che dữ liệu, trạng thái UI, chứng cứ không tạo thao tác ghi mới ngoài ý định và kết quả của từng kịch bản. |
| Khả năng tiếp cận và bố cục | Android/iOS đại diện; font lớn, TalkBack/VoiceOver, focus trong sheet/dialog, bàn phím và dữ liệu dài bằng VI/EN. | Video thao tác và checklist lỗi; không chỉ ảnh chụp màn hình tĩnh. |
| Native/lifecycle | Camera/QR, push foreground/background, deep link, quyền bị từ chối, cập nhật, thoát/mở lại và thu hồi phiên. | Device/OS/build, log đã che dữ liệu, trạng thái quyền và kết quả thật. |
| Hiệu năng sử dụng | Chạy hành trình đại diện trên thiết bị mục tiêu, đo frame/jank, bộ nhớ, thời gian tải và phục hồi theo budget của dự án. | Số đo và cấu hình thiết bị/dữ liệu từ cùng bản chạy; không dùng thời gian unit test làm tốc độ ứng dụng. |

Khi thu được bằng chứng, cập nhật đúng hạng mục và độ tin cậy của hạng mục đó. Nếu xuất hiện lỗi nghiêm trọng hoặc một cổng bắt buộc thất bại, xử lý lỗi trước khi chốt điểm. Mục tiêu 9–10 là chuẩn cần chứng minh; hồ sơ này không tự chứng nhận mục tiêu đã đạt.
