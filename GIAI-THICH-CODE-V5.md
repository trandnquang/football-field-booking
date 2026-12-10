# TÀI LIỆU ÔN TẬP BẢO VỆ ĐỒ ÁN — KÈO SÂN (v5)

> Công nghệ lõi: **Java 17**, **Jakarta Servlet 6.0**, **JSP / JSTL / Custom Tags**, **Filter**, **JDBC thuần** (`PreparedStatement` + `try-with-resources`), **MySQL/TiDB** (11 bảng), **DaisyUI 4 + Tailwind + Alpine.js + Lucide**, **Gemini REST API (`gemini-3.6-flash`)**.

---

## 1. Sơ đồ luồng xử lý Request → Response

```
Client (Browser)
   │
   ▼
[1] Filter Chain (thứ tự kiểm soát)
   ├── EncodingFilter (/*) : Đặt UTF-8, tiêu thụ FlashUtil (session → request),
   │                         nạp số thông báo chưa đọc (unreadNotificationCount)
   ├── LoggingFilter  (/*) : Ghi log method + URI
   ├── AuthFilter          : Bảo vệ /booking/*, /payment, /my-bookings, /profile,
   │                         /owner/*, /admin/*, /review/*, /notifications, /api/chat/confirm-booking
   ├── OwnerFilter (/owner/*) : Chỉ cho OWNER hoặc ADMIN (riêng /owner/fields/form mở cho CUSTOMER đăng sân lần đầu)
   └── AdminFilter (/admin/*) : Chỉ cho ADMIN
   │
   ▼
[2] Servlet (controller.*)
   │  Nhận tham số HTTP, parse kiểu dữ liệu, kiểm tra đầu vào cơ bản
   ▼
[3] Service (service.*)
   │  Chứa toàn bộ nghiệp vụ: phân quyền sở hữu, tính tiền, kiểm tra hợp lệ, gọi DAO
   ▼
[4] JDBC DAO (data.dao.* → data.impl.*)
   │  Truy vấn MySQL/TiDB bằng PreparedStatement + try-with-resources,
   │  quản lý Transaction (setAutoCommit(false) / commit / rollback)
   ▼
[5] JSP & Custom Tags (WEB-INF/views/* & WEB-INF/tags/*)
   │  Hiển thị dữ liệu qua JSTL/EL (c:out chống XSS), layout thống nhất
   │  (navbar.tag, toast.tag, field-card.tag, pagination.tag, dashboard-layout.tag)
   ▼
Client nhận HTML (hoặc JSON đối với /api/availability, /api/chat)
```

---

## 2. Thuật toán chống trùng lịch bằng JDBC Transaction

**Vấn đề khi nhiều người đặt cùng lúc (Race Condition):**
Nếu kiểm tra lịch trống ở kết nối 1, rồi mới `INSERT` ở kết nối 2 (`autoCommit = true`), hai request đến cùng thời điểm có thể cùng vượt qua bước kiểm tra và ghi đè lịch của nhau.

**Giải pháp tại `BookingImpl` và `BookingService`:**
1. Mở một `Connection` duy nhất và tắt auto-commit: `con.setAutoCommit(false)`.
2. **Khóa hàng sân (`lockFieldRow`)**:
   ```sql
   SELECT id FROM fields WHERE id = ? FOR UPDATE
   ```
   Lệnh `FOR UPDATE` khóa dòng của sân đang đặt trong MySQL/TiDB, buộc các giao dịch đặt cùng sân phải xếp hàng tuần tự (không khóa toàn bộ bảng).
3. **Kiểm tra trùng khung giờ trong cùng Transaction (`findOverlapRange`)**:
   ```sql
   SELECT start_time, end_time FROM bookings
   WHERE field_id = ? AND booking_date = ?
     AND status IN ('PENDING', 'CONFIRMED') AND id <> ?
     AND start_time < ? AND end_time > ?
   LIMIT 1 FOR UPDATE
   ```
   Điều kiện `start_time < endNew AND end_time > startNew` phát hiện mọi trường hợp giao nhau của 2 khoảng thời gian $[s_1, e_1)$ và $[s_2, e_2)$.
4. Nếu có trùng → ném `IllegalArgumentException` → khối `catch` gọi `con.rollback()` và trả thông báo lỗi tiếng Việt.
5. Nếu không trùng → thực hiện chuỗi ghi nguyên tử trong cùng transaction:
   - `INSERT INTO bookings` lấy `id` tự tăng.
   - Sinh mã `SAN` + `(1000 + id)` và `UPDATE bookings SET booking_code = ?`.
   - `INSERT INTO booking_services` (lưu `price_snapshot` tại thời điểm đặt).
   - `INSERT INTO payments` (`UNPAID`).
6. Cuối cùng gọi `con.commit()`. Nếu bất kỳ bước nào lỗi → `con.rollback()`, bảo toàn toàn vẹn dữ liệu 100% (áp dụng tương tự cho `insertRecurringTransactional` đặt cố định nhiều tuần và `updateScheduleTransactional` khi đổi lịch).

---

## 3. Cách tính tiền giờ thường / giờ cao điểm & Chính sách hoàn cọc

### Tính tiền sân theo từng block 30 phút (`PriceUtil.calculate`)
- Giờ mở cửa: **05:00 – 23:00**, bước chọn tối thiểu **30 phút**, thời lượng **60 – 240 phút**.
- Khung giờ vàng (cao điểm): **17:00 – 21:00**.
- Thuật toán duyệt từng đoạn 30 phút từ `startTime` đến `endTime`:
  - Nếu giờ của block nằm trong `[17, 21)` → cộng `pricePeak / 2`.
  - Ngược lại → cộng `priceNormal / 2`.
  - Nhờ chia theo block 30 phút, một trận vắt ngang 16:30–18:00 tự động tính đúng 30 phút giá thường + 60 phút giờ vàng.
- Tổng tiền đơn đặt = `Tiền sân + Tổng (price_snapshot × quantity)` của các dịch vụ đi kèm (`ACTIVE` và thuộc đúng `field_id`).

### Chính sách đổi lịch & hoàn cọc (`BookingService.calculateRefund`)
- **Đổi lịch (`rescheduleBooking`)**: chỉ cho phép với đơn `PENDING` / `CONFIRMED` khi còn **trên 6 tiếng** trước giờ đá (`Constants.RESCHEDULE_BEFORE_HOURS = 6`), kiểm tra trùng lịch bằng transaction và tính lại tổng tiền.
- **Hủy lịch (`cancelBooking`)**:
  - Trước giờ đá **$\ge$ 12 tiếng**: hoàn **100%** số tiền đã thanh toán (`PAID`).
  - Trước giờ đá **6 – 12 tiếng**: hoàn **50%**.
  - Dưới **6 tiếng**: hoàn **0%**.
  - Ghi nhận `refund_amount` và trạng thái `REFUNDED` vào bảng `payments`.

---

## 4. Cơ chế phân quyền 3 Role (`CUSTOMER`, `OWNER`, `ADMIN`)

Phân quyền được kiểm soát ở **3 lớp độc lập**:
1. **Lớp Filter (chặn sớm theo URL):**
   - `AuthFilter`: yêu cầu đăng nhập cho mọi thao tác đặt sân, thanh toán, hồ sơ, đánh giá, `/owner/*`, `/admin/*`.
   - `OwnerFilter`: chỉ cho `OWNER` hoặc `ADMIN` truy cập `/owner/*` (trừ `/owner/fields/form` để `CUSTOMER` đăng sân lần đầu và được nâng lên `OWNER` sau khi tạo sân thành công).
   - `AdminFilter`: chỉ cho `ADMIN` truy cập `/admin/*`.
2. **Lớp Service (chống IDOR / truy cập chéo dữ liệu):**
   - `FieldService.isOwnerOrAdmin(currentUser, field)`: mọi thao tác sửa sân, đổi trạng thái sân (`ACTIVE`/`MAINTENANCE`/`INACTIVE`), thêm/bật/tắt dịch vụ đều kiểm tra `field.getOwnerId() == currentUser.getId() || currentUser.isAdmin()`.
   - `BookingService`: `confirmMockPayment()` kiểm tra `booking.getUserId() == currentUser.getId()` và trạng thái `PENDING`; `completeBooking()`, `confirmCashPayment()`, `blockSlotByOwner()` kiểm tra `field.getOwnerId() == owner.getId()`; `cancelBooking()` chỉ cho chủ đơn, chủ sân tương ứng hoặc Admin.
   - Mọi endpoint thay đổi dữ liệu (hủy đơn, duyệt sân, khóa tài khoản, xác nhận thanh toán, đánh giá) chỉ chấp nhận phương thức **POST** và sử dụng `FlashUtil` theo chuẩn **PRG (Post-Redirect-Get)**.
3. **Lớp Giao diện (JSP Custom Tags):**
   - `navbar.tag` và `dashboard-layout.tag` tự động hiển thị menu, sidebar theo `sessionScope.currentUser.role`.

---

## 5. Hệ thống Đánh giá & Chatbot AI Gemini

### Đánh giá công khai (`ReviewService`, `ReviewImpl`, `FieldDetailServlet`)
- Chỉ người chơi có đơn `COMPLETED` tại sân mới được viết đánh giá (ràng buộc `booking_id UNIQUE` — tối đa 1 đánh giá/đơn).
- Khi chèn đánh giá mới (`insertAndRefreshRatingTransactional`) hoặc Admin ẩn/hiện (`updateStatusAndRefreshRatingTransactional`), hệ thống khóa dòng sân (`FOR UPDATE`), tính lại `avg_rating` và `review_count` vào bảng `fields` trong **cùng 1 JDBC Transaction**.
- Trang chi tiết sân hiển thị huy hiệu **"Đã đặt sân thực tế"**, bộ lọc 1–5 sao, nút **"Hữu ích"**, và cho phép Chủ sân phản hồi (`owner_reply`) trực tiếp.

### Chatbot AI Gemini (`ChatService`, `ChatServlet`)
- Gọi Gemini REST API (`gemini-3.6-flash` đọc từ biến môi trường `GEMINI_API_KEY`) bằng `java.net.http.HttpClient` + `Gson`.
- **Siết chặt phạm vi & chống bịa số liệu**: System Instruction quy định chỉ trả lời về Kèo Sân; mọi số liệu thật phải gọi qua Function Calling (`searchFields`, `getAvailability`, `getReviewsSummary`, `getPolicy`, `getFieldDetail`, `getMyBookings`). Nếu ngoài phạm vi → từ chối bằng câu cố định `ChatService.REFUSAL`.
- **An toàn khi đặt sân qua chat**: `proposeBooking` chỉ tạo đề xuất lưu trong `HttpSession` kèm `token`; người dùng phải bấm nút xác nhận (`ChatConfirmServlet`) thì `BookingService` mới chạy transaction tạo lịch thật.
- **Cơ chế Fallback**: nếu thiếu `GEMINI_API_KEY`, hết quota hoặc lỗi mạng/HTTP, `ChatService` tự động chuyển sang `faqAnswer()` truy vấn DB/FAQ nội bộ để không bao giờ gây lỗi 500.
