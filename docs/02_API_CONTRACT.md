# 02 — API Contract (Mobile Scope — `v0.2.0+2`)

> [!IMPORTANT]
> **Nguồn sự thật đầy đủ hiện hành (`2026-12-07`, `v0.2.0+2`):** Xem ma trận toàn bộ **`239` endpoint SaaS** cho đủ **7 vai trò** (`parent`, `teacher`, `principal`, `accountant`, `chef`, `hr`, `guard` + nhân viên hỗ trợ) tại [05_API_CONTRACT_MATRIX.md](./release_readiness/05_API_CONTRACT_MATRIX.md).  
> Tài liệu dưới đây giữ lại đặc tả envelope/shape cốt lõi đã kiểm chứng từ giai đoạn nền tảng (`Parent` + `Teacher`) và cập nhật các điểm thay đổi ở `v0.2.0+2`.

- **Nhánh hiện hành:** `feat/green-sunshine-rebuild-v3` (Monorepo `492a50a6e8fee6a44d15f98351cc552d69f4609b` + bản sửa `v0.2.0+2` / Standalone `main` `12c098c26b1bc560fdc0296401283c5d9eda237e`).
- **Base path:** `/api/v1` (alias `/api` cũng được mount trong `assembleSaasApp.js`).
- **Điểm gọi ngoài SaaS duy nhất (tắt mặc định trên Store build — `HN-REL-09`):** `GET https://api.github.com/repos/danhhoa20005/hoa-nang-mobile/releases/latest` chỉ hoạt động khi truyền tường minh `--dart-define=ENABLE_GITHUB_SELF_UPDATE=true` cho kênh nội bộ; trên Store build (`production` / `kReleaseMode` mặc định `false`), `AppUpdateBloc` không được đăng ký và không gửi bất kỳ request nào tới `api.github.com`.

## Trạng thái kiểm chứng

| Ký hiệu | Ý nghĩa |
|---|---|
| **VERIFIED-LOCAL** | Đã gọi thật trên backend chạy cục bộ (`SAAS_MODE=phase1e`, MongoDB cục bộ, dữ liệu giả từ `seedDemoFull.js`), đúng source commit trên. Response shape bên dưới lấy từ response thật. |
| **SOURCE** | Đọc router + controller, chưa gọi runtime. |
| **LAN-UNVERIFIED** | Server `192.168.1.150:5001` truy cập được (health 200, OpenAPI 200) nhưng **không có tài khoản test** được cấp → chưa gọi endpoint có xác thực trên LAN. Không ghi dữ liệu lên server dùng chung. |

> [!IMPORTANT]
> `GET /api/v1/health` luôn trả chuỗi tĩnh `mode: "saas_phase1a"` (hard-code trong `assembleSaasApp.js:107`) nên **không** phản ánh `SAAS_MODE` thật. `server.js` mặc định chạy phase1e. App phải xử lý 404/501 khi module bị tắt thay vì suy luận từ health.

OpenAPI LAN (`/api-docs.json`) chỉ mô tả 64 path, thiếu nhiều route mobile dùng (chat messages, care-reports, pickups cancel/confirm, notifications read...). **Nguồn sự thật là router/controller**, không phải Swagger. Gap được liệt kê ở cuối.

## Envelope & lỗi

- Hầu hết: `{ success?: bool, message?: string, data: T, pagination?: {page,limit,total,totalPages} }`.
- Ngoại lệ: auth login trả `token, tenant, user` ở top-level; `/attendance/*`, `/finance/*`, `/chat/*`, `/reports/*` **không có `success`**; chat messages trả `{data, hasMore}`; notifications trả thêm `unread`; dietary alerts trả `classroomName,count,blockedAllergens` top-level.
- Lỗi: `{ success:false?, message, code? }`. Mã `code` đã thấy: `SCHOOL_CODE_REQUIRED`(401), `ACCOUNT_LOCKED`(401), `TENANT_SUSPENDED`(403), `TOKEN_INVALID`, `SESSION_REVOKED`, `USER_INACTIVE`, `AUTH_VERSION_MISMATCH`, `TENANT_NOT_FOUND`(401), `TENANT_MISMATCH`, `TENANT_AUTH_REVOKED`, `INVALID_TOKEN_PURPOSE`(403), `MODULE_DISABLED_BY_SUPERADMIN`(403), `MAINTENANCE_MODE`(503), `BOT_DETECTED`(403), `SUPPORT_ACCESS_NOT_IMPLEMENTED`(501).
- Module bị gate bởi `SAAS_MODE` → `next('router')` ⇒ **404** (không phải 501). `tenantFeatureGate` (501 `MODULE_NOT_IMPLEMENTED_IN_PHASE_1A`) không được mount cho route mobile.
- `_id` là ObjectId string. Ngày nghiệp vụ: `YYYY-MM-DD` (string) cho leave/pickup/dateKey; ISO-UTC cho timestamp. Tiền: số nguyên VND.

## Auth — VERIFIED-LOCAL

| Method | Path | Body | Response |
|---|---|---|---|
| POST | `/auth/login` | `{username, password, schoolCode?}` | 200 `{success,message,token,tenant:{_id,id,code,name,status,enabledModules[],moduleGateConfigured,quotas},user:{_id,username,role,profile:{fullName,phone,email,address},employeeInfo,tenantId,schoolCode}}`; 401 sai thông tin; 401 `SCHOOL_CODE_REQUIRED` khi username trùng nhiều trường; 401 `ACCOUNT_LOCKED`; 403 `TENANT_SUSPENDED`; 429 rate-limit |
| GET | `/auth/me` | — | `{success,data:{_id,username,role,status,profile,employeeInfo,parentInfo:{studentIds[]},…},tenant}` |
| POST | `/auth/me/password` | `{currentPassword,newPassword}` (8–72 ký tự, khác cũ) | 200; 422 validate; 400 sai mật khẩu hiện tại; 409 tài khoản vừa đổi. Tăng `authVersion` ⇒ token cũ bị `AUTH_VERSION_MISMATCH` → bắt buộc đăng nhập lại |
| POST | `/auth/logout` | `{}` | `{success,globalLogout:false}`; token bị thu hồi (`/auth/me` sau đó → 401 `SESSION_REVOKED`) |
| POST | `/auth/register` | — | luôn 403 (đã tắt) |

Không có refresh token. JWT `exp` mặc định 8h (`JWT_EXPIRES_IN`).

## Students — VERIFIED-LOCAL

- `GET /students?classroomId=&search=&page=&limit=` — parent: chỉ con liên kết; teacher: lớp được giao. Item: `_id,studentCode,fullName,birthDate,gender,classroomId,className,currentClassroomId,currentClassName,status,avatar,admissionDate`.
- `GET /students/:id` — thêm `address,bloodType,healthInsuranceCode,vaccinations[],growthRecords[],allergies[],disease{},emergencyContact{},authorizedPickers[{_id,fullName,phone,relationship,photoURL,vehicleType,vehiclePlate,isActive}],notes,parents[]` (teacher). Trái quyền/khác tenant ⇒ **404** (không lộ tồn tại) hoặc 403.
- `GET /students/:id/daily-reports` (parent/teacher) → `data:[{_id,reportDate,activities,meals,sleep,health,photos[],recordedByName,sentAt}]`.
- `PUT /students/:id/daily-reports` (teacher) body `{reportDate,activities,meals,sleep,health}` (≤1000 ký tự, không ngày tương lai) → 200.
- `POST /students/:id/growth-records`, `POST /students/:id/vaccinations` (teacher) — đã nối thật trên `StudentGrowthSheet` & `StudentVaccinationSheet` (`v0.2.0+2`).

## Classrooms — VERIFIED-LOCAL (teacher)

- `GET /classrooms` → `data:[{_id,name,fullName,ageGroup,campus,schoolYear,homeroomTeacherId,teachers[],statistics:{currentStudents,male,female},status}]`. Parent → 403.

## Attendance — VERIFIED-LOCAL

- Status enum: `present | late | absent | absent_permission`.
- `GET /attendance/student/:studentId?startDate=YYYY-MM-DD&endDate=YYYY-MM-DD` → `data:[{_id,attendanceDateKey,status,checkInTime,checkOutTime?,pickerName?,note,recordedByName,attendanceMethod}]`.
- `GET /attendance/class/:classroomId?date=YYYY-MM-DD` (teacher) → bản ghi đã có.
- `POST /attendance/bulk` body `{classroomId, attendDate:'YYYY-MM-DD', records:[{studentId,status,note}]}` — **chỉ tạo bản ghi mới**. Học sinh đã có bản ghi bị bỏ qua: trả 200 `{message:"Các học sinh này đã có bản ghi…", data:[]}`; tạo mới 201 `{data:[...]}`. 400 ngày tương lai/ID trùng/học sinh khác lớp; 403 lớp không được giao; 409 race.
- `PUT /attendance/:id` body subset `{status,checkInTime,checkOutTime,pickerName,note}` → 200 `{data}`.
- ⇒ Mobile: tách diff → bulk cho học sinh chưa có bản ghi, PUT từng bản ghi thay đổi; tổng hợp kết quả từng dòng; reload từ server sau khi lưu.

## Leave requests (học sinh) — VERIFIED-LOCAL

- `POST /attendance/leave-requests` (parent) `{studentId,startDate,endDate,reason}` → 201; 409 khi trùng khoảng đã có đơn pending/approved; 400 nếu không có ngày học T2–T6.
- `GET /attendance/leave-requests?status=` → `data:[{_id,studentId,studentName,className,startDate,endDate,reason,status(pending|approved|rejected|cancelled),reviewNote,reviewerName,requesterName,createdAt}]`. Parent lọc theo `requesterId`; teacher theo lớp. Giới hạn 100, không phân trang.
- Review: chỉ admin/principal (teacher → 403 đã kiểm chứng).

## Class communication — VERIFIED-LOCAL

- `GET /class-communication/care-reports?classroomId=` → `data:[{_id,classroomId,className,dateKey,reportDate,activities,meals,sleep,health,studentNotes:[{studentId,studentName,note}],recordedByName,sentAt}]` (≤60, mới nhất trước). Với parent, server **lọc studentNotes** chỉ còn con liên kết (đã kiểm chứng).
- `PUT /class-communication/care-reports` (teacher) `{classroomId,reportDate,activities,meals,sleep,health,studentNotes:[{studentId,note}]}` → 200. **Bug backend đã sửa** (xem Gap #1).
- `GET /class-communication/announcements?classroomId=` → `data:[{_id,title,content,className,createdByName,publishedAt}]`.
- `POST /class-communication/announcements` (teacher) `{classroomId,title(≤160),content(≤2000)}` → 201.

## Pickups — VERIFIED-LOCAL

- `GET /pickups?pickupDate=&studentId=&classroomId=` → `data:[{_id,studentId,studentName,className,pickupDate,expectedPickupTime,picker:{pickerId,fullName,phone,relationship},status(scheduled|confirmed|cancelled),note,confirmedByName,confirmedAt,cancellationReason,pickupQrPayload?}]`.
- `POST /pickups` (parent) `{studentId,pickerId,pickupDate>=today,expectedPickupTime?:'HH:mm',note?≤500}` → 201.
- `PATCH /pickups/:id/cancel` (parent) `{reason?}` → 200; 409 nếu không còn `scheduled`.
- `GET /pickups/classrooms` (teacher) → lớp được giao.
- `GET /pickups/class-roster/:classroomId?pickupDate=` → `data:{classroom,pickupDate,summary:{totalStudents,presentCount,departedCount,waitingCount},roster:[{studentId,studentCode,fullName,attendanceStatus,isPresentToday,checkInTime,pickerOptions:[{key,pickerId,fullName,phone,relationship}],scheduledPickup,confirmedPickup,confirmedPickupId,departed,departedAt,departedPickerName,departedRelationship,departedConfirmedBy}]}`. Lớp không được giao → 403.
- `PATCH /pickups/:id/confirm` (teacher) `{confirmationNote?,photoCompared?,vehicleCompared?,forceAbsentHandover?}`.
- `POST /pickups/direct-handover` (teacher) `{studentId,pickupDate=today,pickerId|pickerKey|pickerFullName+pickerPhone+pickerRelationship,note?,forceAbsentHandover?}` → 201; 409 đã bàn giao / học sinh vắng (trừ khi `forceAbsentHandover:true`) / ngày khác hôm nay.
- `POST /pickups/:id/undo-handover` (teacher) `{reason}` → 200; chỉ trong ngày, chỉ khi `confirmed`.
- `POST /pickups/pickup-otp`, `POST /pickups/pickup-otp/:id/verify`, `GET /pickups/students-search` (teacher/guard/principal) — xác minh người đón hộ bằng OTP 6 số (`TeacherPickupOtpSheet` / `GuardOps`). `pickupQrPayload` của phụ huynh vẫn bị lọc/ẩn trên client.

## Nutrition — VERIFIED-LOCAL (đọc)

- `GET /nutrition/menus` (parent/teacher) → `{count,data:[{_id,className,weekNumber,startDate,endDate,status,dietaryType,days:[{dayOfWeek,date,breakfast,morningSnack,lunch:{mainDish,stirFryDish,soupDish,…},afternoonSnack…,totalCalories}]}]}` (mỗi bữa có `dishName`).
- `GET /nutrition/classrooms/:id/dietary-alerts` (teacher) → `{classroomName,count,blockedAllergens[],data[]}`.

## Finance (parent, chỉ đọc) — VERIFIED-LOCAL

- `GET /finance/tuition/student/:studentId` → `data:[{_id,period:'MM-YYYY',tuitionBase,mealFee,busFee,extraFee,additionalItems[],discount,totalAmount,paidAmount,status(paid|partial|unpaid|cancelled…),dueDate,note}]`.
- `GET /finance/payment/invoice/:invoiceId` → `data:[{_id,receiptNumber,amount,method,paidAt,txnRef,note}]`.
- `GET /finance/receipt/:paymentId` → `data:{receiptNumber,paidAt,amount,method,studentName,className,period,totalAmount,paidAmount,…}`.
- `GET /finance/tuition/:id/adjustments` → `data:[]`.
- `POST /finance/payment` bằng token parent → **403 (đã kiểm chứng)**. Mobile không có nút thanh toán.

## Chat — VERIFIED-LOCAL

- `GET /chat/contacts` → `{data:[{userId,fullName,studentId,studentName,className}],pagination}`.
- `GET /chat/unread` → `{data:[{conversationId,count,latestAt,senderName,studentName}],total}`.
- `GET /chat/conversations?page=&limit=&archived=` → `{data:[{_id,otherUser:{_id,username,profile:{fullName}},student:{_id,fullName,className},lastMessageText,lastMessageAt,unreadCount,archived}],pagination}`.
- `POST /chat/conversations` `{userId,studentId}` → mở/tạo hội thoại (403 nếu không liên quan học sinh).
- `GET /chat/conversations/:id/messages?limit=&before=<messageId>` → `{data:[{_id,senderId,body,createdAt,readAt,edited,deleted}],hasMore}` (cursor `before`).
- `POST /chat/conversations/:id/messages` `{body:1..2000}` → 201 `{data}`.
- `PATCH /chat/conversations/:id/read` `{upTo?}` → `{success,unreadCount}`.
- `PATCH /chat/conversations/:id/messages/:messageId`, `DELETE /chat/conversations/:id/messages/:messageId` (sửa/thu hồi tin nhắn của chính mình trong cửa sổ cho phép), `PATCH /chat/conversations/:id/archive` (`{archived: bool}`).
- Chưa có endpoint FCM/APNS push hay WebSocket trên backend (`HN-028`) ⇒ polling foreground thích ứng (`ChatThreadBloc` / `UnreadBadgesBloc`) kết hợp thông báo hệ điều hành cục bộ (`SystemNotificationService`) có che PII/OTP và cầu nối `PushTokenProvider` sẵn sàng cho FCM sau này.

## Notifications — VERIFIED-LOCAL

- `GET /notifications?page=&limit<=50&unread=true` → `{success,data:[{_id,title,message,type,link,isRead,createdAt,metadata}],unread,pagination}`.
- `PATCH /notifications/:id/read`, `PATCH /notifications/read-all` → `{success:true}`.

## Feedback & profile change (parent) — VERIFIED-LOCAL

- `POST /parent-feedback` `{studentId,category(general|service|…),subject,message}` → 201; `GET /parent-feedback` → `data:[{_id,subject,message,category,status(pending|responded|…),response,responderName,respondedAt,studentName,createdAt}]`.
- `POST /student-profile-change-requests` `{studentId,changes:{…}}` → 201; `GET` → `data:[{_id,studentName,changes,status(pending|approved|rejected|cancelled),reviewNote,createdAt}]`.

## Teacher work — VERIFIED-LOCAL (đọc)

- `GET /reports/dashboard` → `data:{summary:{totalStudents,totalClassrooms,attendedToday,attendanceRate},operationalAlerts[],attendanceSummary:{total,present,late,absent,absent_permission},recentAttendance[]}` (teacher bị giới hạn lớp được giao).
- `GET /timekeeping/me` → `data:{records[],corrections[]}`.
- `GET /hr/my-staffing` → `data:{date,classrooms[],shifts[],replacements[],duties[]}`.
- `GET /hr/my-payroll?month=&year=` → `data:{employee,payroll:{month,year,baseSalary,netSalary,actualWorkDays,standardWorkDays,allowances,deductions,status},month,year}`.
- `GET /hr/my-leave-requests` → `data:{employee,requests[]}`; `POST /hr/leave-requests` cần `employeeId,leaveType(annual|sick|maternity|personal|unpaid|compensatory),startDate,endDate,reason(5–500)` (thiếu `employeeId` → 400 đã kiểm chứng; lấy từ `my-leave-requests.data.employee._id`).
- `GET /hr/internal/my-announcements`, `GET /hr/internal/my-timesheets` → `{data,pagination}`.

## Kiểm thử phân quyền đã chạy (VERIFIED-LOCAL)

| Kịch bản | Kết quả |
|---|---|
| Parent GET /classrooms, /finance/invoices, /reports/dashboard | 403 |
| Parent POST /attendance/bulk, POST /finance/payment | 403 |
| Teacher PATCH leave review | 403 |
| Teacher2 roster lớp không được giao | 403 |
| Teacher/Parent tenant B đọc student/attendance/tuition tenant A | 404 |
| Care report của lớp: parent chỉ thấy note của con mình | Đúng |
| Token sau logout | 401 SESSION_REVOKED |

## Gap / vấn đề backend

1. **[ĐÃ SỬA trên `fix/class-care-report-upsert`]** `PUT /class-communication/care-reports` luôn 500 (`ConflictingUpdateOperators`: `tenantId` ở cả `$set` và `$setOnInsert`). Commit `c53182e`. Server LAN có thể còn lỗi này cho tới khi deploy bản sửa.
2. `/health` trả mode tĩnh `saas_phase1a`.
3. OpenAPI thiếu nhiều route (chat messages, care-reports, notifications read, pickups cancel/confirm/undo, finance receipt…).
4. Parent leave list lọc theo `requesterId` (không theo liên kết hiện tại) — phụ huynh bị gỡ liên kết vẫn thấy đơn cũ; dữ liệu seed có đơn của học sinh không liên kết. Mức thấp.
5. `saveClassCareReport.dateKey` dùng `toISOString().slice(0,10)` (UTC) — đúng khi client gửi `YYYY-MM-DD`; mobile luôn gửi dạng này.
6. Không có refresh token, push/device registration, realtime chat, upload ảnh sổ chăm sóc qua mobile.
