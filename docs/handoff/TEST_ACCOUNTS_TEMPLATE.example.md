# MẪU TÀI KHOẢN KIỂM THỬ CỤC BỘ (`OPS-01` — KHÔNG CHỨA MẬT KHẨU THẬT)

> [!CAUTION]
> - **KHÔNG** điền mật khẩu thật vào tệp `.example.md` này.
> - Để sử dụng cục bộ, sao chép tệp này sang đường dẫn đã được `.gitignore` bảo vệ:
>   ```bash
>   mkdir -p .local
>   cp mobile/docs/handoff/TEST_ACCOUNTS_TEMPLATE.example.md .local/HOA_NANG_TEST_ACCOUNTS.local.md
>   ```
> - Cổng `python3 mobile/tools/scan_secrets.py` sẽ từ chối mọi commit nếu phát hiện tệp `.local/*`, `*.local.md` hoặc bảng chứa mật khẩu thật trong Git.

| Vai trò | Mã trường | Tài khoản | Mật khẩu | Phạm vi dữ liệu tổng hợp (Không dùng dữ liệu trẻ thật) |
|---|---|---|---|---|
| Phụ huynh 1 con (`parent`) | `<SCHOOL_CODE>` | `<PARENT_SINGLE_CHILD_USER>` | `<PASSWORD_FROM_VAULT>` | 1 học sinh giả lập đang theo học |
| Phụ huynh nhiều con (`parent`) | `<SCHOOL_CODE>` | `<PARENT_MULTI_CHILD_USER>` | `<PASSWORD_FROM_VAULT>` | >= 2 học sinh giả lập khác lớp/khối |
| Giáo viên lớp (`teacher`) | `<SCHOOL_CODE>` | `<TEACHER_CLASS_USER>` | `<PASSWORD_FROM_VAULT>` | Phụ trách lớp mẫu, có hồ sơ dị ứng giả lập |
| Hiệu trưởng (`principal`) | `<SCHOOL_CODE>` | `<PRINCIPAL_USER>` | `<PASSWORD_FROM_VAULT>` | Duyệt đơn, KPI trường, chỉ đạo nội bộ |
| Kế toán (`accountant`) | `<SCHOOL_CODE>` | `<ACCOUNTANT_USER>` | `<PASSWORD_FROM_VAULT>` | Công nợ, biên lai, hoàn phí giả lập |
| Nhân sự (`hr`) | `<SCHOOL_CODE>` | `<HR_USER>` | `<PASSWORD_FROM_VAULT>` | Hồ sơ nhân sự, chấm công giả lập |
| Bếp (`chef`) | `<SCHOOL_CODE>` | `<CHEF_USER>` | `<PASSWORD_FROM_VAULT>` | Thực đơn, dị ứng suất ăn, lưu mẫu bếp |
| Bảo vệ (`guard`) | `<SCHOOL_CODE>` | `<GUARD_USER>` | `<PASSWORD_FROM_VAULT>` | Trực cổng, OTP đón trả, sổ khách |
