# GIẢI THÍCH TOÀN BỘ LUỒNG HOẠT ĐỘNG SERVLET & FILTER — DỰ ÁN KÈO SÂN

> Tài liệu học tập môn **Java nâng cao** — tổng hợp từ toàn bộ codebase thực tế của dự án **Kèo Sân** (`Java 17`, `Jakarta Servlet 6.0`, `Jakarta JSP 3.1`, `JSTL 3.0`, `JDBC thuần`, chạy trên `Tomcat 10.1`, không dùng Spring Boot).

---

## 1. Tổng quan kiến trúc & Cấu hình Web (`web.xml`)

Dự án áp dụng mô hình **MVC 3 lớp + Filter Chain** thuần Jakarta EE:

```text
Client (Trình duyệt / Webhook)
   │
   ▼
[1] Filter Chain (src/main/java/filter/*)
   │  Tiền xử lý: UTF-8, Flash Message, Logging, Kiểm tra đăng nhập & Phân quyền
   ▼
[2] Servlet Controller (src/main/java/controller/* — 33 Servlets)
   │  Nhận HTTP Request (doGet / doPost), đọc tham số/JSON, gọi Service, điều hướng
   ▼
[3] Service Layer (src/main/java/service/*)
   │  Nghiệp vụ: kiểm tra quyền sở hữu (anti-IDOR), tính tiền, gọi DAO
   ▼
[4] JDBC DAO Layer (src/main/java/data/dao/* → data/impl/*)
   │  Truy vấn MySQL/TiDB bằng PreparedStatement + Transaction (commit/rollback)
   ▼
[5] View Layer (WEB-INF/views/*.jsp & WEB-INF/tags/*.tag) hoặc JSON Response
   │  Render HTML qua JSTL/EL (c:out) hoặc trả JSON (Gson) về Client
```

### Cấu hình cốt lõi trong `src/main/webapp/WEB-INF/web.xml`
- **`<welcome-file-list>`**: Trỏ về `index.jsp`, file này chỉ làm 1 việc là `response.sendRedirect(request.getContextPath() + "/home")` để chuyển thẳng vào `HomeServlet`.
- **`<error-page>`**: Ánh xạ mã lỗi HTTP `404` → `/WEB-INF/views/error/404.jsp` và `500` → `/WEB-INF/views/error/500.jsp`.
- **`<session-config>`**: `<session-timeout>30</session-timeout>` (session hết hạn sau 30 phút không hoạt động).
- **`<jsp-config>`**: Ép `page-encoding` là `UTF-8` cho toàn bộ `*.jsp` để không lỗi font tiếng Việt.
- **Bảo mật View**: Toàn bộ file JSP giao diện đều đặt trong `/WEB-INF/views/`, trình duyệt **không thể** gọi trực tiếp URL tới `.jsp` mà bắt buộc phải đi qua Servlet `forward(...)`.

---

## 2. Cơ chế hoạt động của Filter Chain (`src/main/java/filter/*`)

### Khái niệm Java nâng cao về Filter
- Một `Filter` triển khai `jakarta.servlet.Filter` và ghi đè `doFilter(ServletRequest, ServletResponse, FilterChain)`.
- Khi gọi `chain.doFilter(request, response)`, request được đi tiếp tới Filter kế tiếp hoặc tới Servlet đích.
- Nếu Filter **không** gọi `chain.doFilter(...)` mà tự `sendRedirect(...)`, `sendError(...)` hoặc ghi JSON rồi `return`, luồng xử lý **dừng ngay tại Filter đó** (Servlet đích không bao giờ được chạy).
- **Lưu ý về `@WebFilter`**: Dự án khai báo cả 5 Filter bằng annotation `@WebFilter` (không khai báo `<filter-mapping>` trong `web.xml`). Theo chuẩn Jakarta Servlet, khi dùng `@WebFilter`, thứ tự chạy giữa các Filter trùng pattern (như `EncodingFilter` và `LoggingFilter` đều khớp `/*`) do Servlet Container quyết định; các Filter phân quyền dùng URL pattern cụ thể (`/owner/*`, `/admin/*`) sẽ chỉ kích hoạt cho đúng nhóm URL đó.

### Chi tiết 5 Filter trong dự án

| Filter | URL Pattern (`@WebFilter`) | Nhiệm vụ chính | Hành động khi không đạt điều kiện |
| :--- | :--- | :--- | :--- |
| **`EncodingFilter`** | `/*` | 1. Đặt `UTF-8` cho `request` & `response`.<br>2. Với `GET` (trừ `/assets/` và `/api/`): gọi `FlashUtil.consume(httpRequest)` để chuyển thông báo flash từ session sang request.<br>3. Nếu đã đăng nhập: đếm `unreadNotificationCount` gắn vào `request` cho thanh điều hướng. | Luôn cho đi tiếp (`chain.doFilter`). |
| **`LoggingFilter`** | `/*` | Ghi log ra console theo format `[Kèo Sân] <METHOD> <URI>`. | Luôn cho đi tiếp (`chain.doFilter`). |
| **`AuthFilter`** | `/booking/*`, `/payment`, `/payment/mock-confirm`, `/my-bookings`, `/profile`, `/owner/*`, `/admin/*`, `/review/*`, `/notifications`, `/api/chat/confirm-booking` | Kiểm tra `session.getAttribute(Constants.SESSION_USER)`. | - Nếu là `/api/chat/confirm-booking`: trả JSON `{"success":false,"error":"..."}` và `return`.<br>- Các URL khác: lưu `returnUrl` (URI + query string) vào session rồi `sendRedirect("/login")`. |
| **`OwnerFilter`** | `/owner/*` | Kiểm tra user có `isOwner()` hoặc `isAdmin()`. **Ngoại lệ**: cho phép `CUSTOMER` vào `/owner/fields/form` để đăng sân lần đầu (sẽ được nâng role lên `OWNER` khi tạo sân). | - Chưa đăng nhập → `sendRedirect("/login")`.<br>- Không đủ quyền → `sendError(403)`. |
| **`AdminFilter`** | `/admin/*` | Kiểm tra `user.isAdmin()`. | - Chưa đăng nhập → `sendRedirect("/login")`.<br>- Không phải Admin → `sendError(403)`. |

---

## 3. Vòng đời & Danh sách 33 Servlet (`src/main/java/controller/*`)

### Vòng đời Servlet trong Tomcat
1. **Khởi tạo (`init`)**: Tomcat tạo **1 instance duy nhất (Singleton)** cho mỗi Servlet khi có request đầu tiên (hoặc lúc khởi động).
2. **Xử lý (`service` → `doGet` / `doPost`)**: Mỗi HTTP request chạy trên **1 thread riêng** gọi vào cùng instance đó. Vì vậy các Servlet trong dự án chỉ giữ field stateless (như `private final BookingService bookingService = new BookingService();`, `Gson`), **tuyệt đối không** lưu dữ liệu của từng user vào biến instance của Servlet.
3. **Hủy (`destroy`)**: Gọi khi server tắt hoặc redeploy ứng dụng.

### Phân loại toàn bộ 33 Servlet theo nhóm chức năng

#### A. Nhóm Công khai & Tìm sân (3 Servlets — không qua `AuthFilter`)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `HomeServlet` | `/home` | `GET` | Lấy top sân đánh giá cao, sân mới nhất, danh sách tỉnh/thành, JSON gợi ý tìm kiếm → `forward` `home.jsp`. |
| `FieldListServlet` | `/fields` | `GET` | Lọc/tìm kiếm/phân trang sân đã duyệt → `forward` `field/list.jsp`. |
| `FieldDetailServlet` | `/fields/detail` | `GET` | Xem chi tiết sân, dịch vụ đi kèm, đánh giá (lọc sao), kiểm tra user có đơn `COMPLETED` để cho phép đánh giá → `forward` `field/detail.jsp`. |

#### B. Nhóm Xác thực & Hồ sơ (6 Servlets)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `LoginServlet` | `/login` | `GET`, `POST` | `GET`: `forward` `auth/login.jsp`.<br>`POST`: kiểm tra qua `AuthService`; sai → đặt `error` + `doGet`; đúng → lưu `Constants.SESSION_USER` vào `HttpSession`, ưu tiên `sendRedirect` về `returnUrl` (nếu có), hoặc dashboard theo role. |
| `RegisterServlet` | `/register` | `GET`, `POST` | `GET`: `forward` `auth/register.jsp`.<br>`POST`: tạo tài khoản `CUSTOMER` → `FlashUtil.setSuccess` → `sendRedirect("/login")`. |
| `LogoutServlet` | `/logout` | `GET` | Gọi `session.invalidate()` (nếu có session) → `sendRedirect("/home")`. |
| `ForgotPasswordServlet` | `/forgot-password` | `GET`, `POST` | Tạo token đặt lại mật khẩu, ghi `email_outbox` → `forward` hoặc `redirect` kèm link reset. |
| `ResetPasswordServlet` | `/reset-password` | `GET`, `POST` | Xác thực token, cập nhật mật khẩu mới (băm BCrypt) → `sendRedirect("/login")`. |
| `ProfileServlet` | `/profile` | `GET`, `POST` | *(Qua `AuthFilter`)* Cập nhật thông tin cá nhân / đổi mật khẩu → PRG `sendRedirect("/profile")`. |

#### C. Nhóm Đặt sân, Đánh giá & Thông báo của Người chơi (6 Servlets — đều qua `AuthFilter`)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `BookingCreateServlet` | `/booking/create` | `GET`, `POST` | `GET`: nạp sân + dịch vụ + ngày/giờ gợi ý → `forward` `booking/create.jsp`.<br>`POST`: hỗ trợ đặt 1 buổi (redirect `/payment?bookingId=...`) hoặc đặt cố định nhiều tuần (`FlashUtil.setSuccess` → redirect `/my-bookings`). |
| `MyBookingsServlet` | `/my-bookings` | `GET` | Hiển thị danh sách lịch đặt của user đang đăng nhập → `forward` `booking/my-bookings.jsp`. |
| `BookingRescheduleServlet` | `/booking/reschedule` | `GET`, `POST` | Đổi ngày/giờ đặt (chỉ khi còn > 6 tiếng trước giờ đá) → `FlashUtil` + `sendRedirect("/my-bookings")`. |
| `BookingCancelServlet` | `/booking/cancel` | `POST` | Hủy lịch (hoàn cọc theo mốc 12h/6h), dùng tham số `back` an toàn (chống Open Redirect) → `sendRedirect`. |
| `ReviewServlet` | `/review/create` | `POST` | Tạo đánh giá cho đơn `COMPLETED` hoặc bấm "Hữu ích" → `FlashUtil` + `sendRedirect` về trang chi tiết sân. |
| `NotificationServlet` | `/notifications` | `GET` | Xem thông báo và đánh dấu đã đọc → `forward` `notification/list.jsp`. |

#### D. Nhóm Thanh toán & Webhook (3 Servlets)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `PaymentServlet` | `/payment` | `GET` | *(Qua `AuthFilter`)* Hiển thị mã QR thanh toán (SePay hoặc giả lập) cho đơn `PENDING` của user → `forward` `payment/pay.jsp`. |
| `MockConfirmServlet` | `/payment/mock-confirm` | `POST` | *(Qua `AuthFilter`)* Xác nhận thanh toán giả lập khi chưa cấu hình SePay → `FlashUtil.setSuccess` → `sendRedirect("/my-bookings")`. |
| `SePayIpnServlet` | `/payment/sepay-ipn` | `POST` | *(Công khai — không qua `AuthFilter` để server SePay gọi được)* Xác thực header `Authorization: Apikey <key>`, đọc JSON body, kiểm tra idempotent theo `transaction_id`, xác nhận đơn trong transaction và trả JSON. |

#### E. Nhóm API JSON cho Frontend (3 Servlets)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `AvailabilityServlet` | `/api/availability` | `GET` | Trả JSON mảng các khung giờ đã đặt `[{"start":"18:00","end":"19:30"}, ...]` cho `slot-picker.js`. |
| `ChatServlet` | `/api/chat` | `POST` | Giới hạn 20 tin/giờ/session, gọi `ChatService` (Gemini + Function Calling hoặc FAQ fallback). Nếu AI đề xuất đặt sân (`proposal`), lưu `proposal` kèm `token` vào `HttpSession`, trả JSON về widget chat. |
| `ChatConfirmServlet` | `/api/chat/confirm-booking` | `POST` | *(Qua `AuthFilter`)* Đọc `token` từ JSON body, đối chiếu với `proposal` trong `HttpSession`, gọi `BookingService.createBooking(...)` và trả JSON kết quả. |

#### F. Nhóm Chủ sân — `/owner/*` (6 Servlets — qua `AuthFilter` + `OwnerFilter`)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `OwnerDashboardServlet` | `/owner/dashboard` | `GET` | Thống kê doanh thu, lượt đặt của chủ sân → `forward` `owner/dashboard.jsp`. |
| `OwnerFieldServlet` | `/owner/fields` | `GET`, `POST` | Danh sách sân của chủ sân; `POST` đổi trạng thái sân (`ACTIVE`/`MAINTENANCE`/`INACTIVE`). |
| `OwnerFieldFormServlet` | `/owner/fields/form` | `GET`, `POST` | Tạo/sửa sân (sân mới ở trạng thái chờ Admin duyệt; `CUSTOMER` tạo sân xong được nâng lên `OWNER`). |
| `OwnerBookingServlet` | `/owner/bookings` | `GET`, `POST` | Xem lịch đặt theo sân; `POST` xác nhận tiền mặt, hoàn thành đơn, khóa lịch thủ công (block slot), hủy đơn. |
| `OwnerServiceServlet` | `/owner/services` | `GET`, `POST` | Quản lý dịch vụ đi kèm của sân (nước uống, thuê bóng, áo bib...). |
| `OwnerReviewServlet` | `/owner/reviews` | `GET`, `POST` | Xem và gửi phản hồi (`owner_reply`) cho đánh giá tại sân mình. |

#### G. Nhóm Quản trị — `/admin/*` (6 Servlets — qua `AuthFilter` + `AdminFilter`)
| Servlet | URL Pattern | Method | Cơ chế xử lý & Điều hướng |
| :--- | :--- | :--- | :--- |
| `AdminDashboardServlet` | `/admin/dashboard` | `GET` | Tổng quan số liệu toàn hệ thống → `forward` `admin/dashboard.jsp`. |
| `AdminFieldServlet` | `/admin/fields` | `GET`, `POST` | Duyệt (`APPROVED`) / từ chối (`REJECTED` kèm lý do + gửi `Notification` cho chủ sân). |
| `AdminUserServlet` | `/admin/users` | `GET`, `POST` | Quản lý tài khoản, khóa/mở khóa hoặc đổi role. |
| `AdminBookingServlet` | `/admin/bookings` | `GET` | Theo dõi toàn bộ đơn đặt sân trên hệ thống. |
| `AdminReviewServlet` | `/admin/reviews` | `GET`, `POST` | Kiểm duyệt (ẩn/hiện) đánh giá và cập nhật lại điểm trung bình sân. |
| `AdminChatLogServlet` | `/admin/chat-logs` | `GET` | Xem lịch sử hội thoại chatbot để theo dõi chất lượng trả lời. |

---

## 4. Các kỹ thuật Servlet cốt lõi được áp dụng trong dự án

### 1. Phân biệt `forward()` và `sendRedirect()` & Mô hình PRG (Post-Redirect-Get)
- **`RequestDispatcher.forward(request, response)`**:
  - Xảy ra **bên trong server**, URL trên trình duyệt không đổi, `request` attribute được giữ nguyên sang JSP.
  - Dùng trong `doGet()` để đẩy dữ liệu ra JSP, hoặc trong `doPost()` khi dữ liệu form bị lỗi cần giữ lại các field đã nhập để người dùng sửa (ví dụ: `LoginServlet`, `BookingCreateServlet`, `OwnerFieldFormServlet`).
- **`response.sendRedirect(url)`**:
  - Trả HTTP `302` về trình duyệt để trình duyệt tự gửi một request `GET` mới.
  - Dùng sau khi `doPost()` thay đổi dữ liệu thành công (mô hình **PRG**) để khi người dùng bấm **F5 (Refresh)** không bị gửi lại form POST gây trùng đơn/trừ tiền 2 lần.

### 2. Cơ chế `FlashUtil` kết hợp `EncodingFilter`
Vì `sendRedirect()` tạo ra một `HttpServletRequest` hoàn toàn mới nên `request.setAttribute(...)` sẽ bị mất. Dự án giải quyết bằng `FlashUtil`:
1. Trong `doPost()` (trước khi `sendRedirect`): gọi `FlashUtil.setSuccess(request, "...")` hoặc `FlashUtil.setError(request, "...")` để lưu tạm thông báo vào `HttpSession`.
2. Khi trình duyệt theo `302` gửi request `GET` tới trang đích: `EncodingFilter` chặn trước và gọi `FlashUtil.consume(httpRequest)`.
3. `FlashUtil.consume` đọc thông báo từ `HttpSession`, chép sang `request.setAttribute("success" / "error", ...)` và **xóa ngay khỏi session** → thông báo hiển thị đúng 1 lần qua `toast.tag`, bấm F5 sẽ không hiện lại.

### 3. Quản lý `HttpSession` an toàn
- `Constants.SESSION_USER`: Lưu đối tượng `User` đã đăng nhập.
- `returnUrl`: `AuthFilter` lưu đường dẫn người dùng đang định truy cập; `LoginServlet` đọc lại và xóa ngay sau khi đăng nhập thành công.
- `Constants.SESSION_CHAT_PROPOSAL`: `ChatServlet` lưu đề xuất đặt sân kèm `token` ngẫu nhiên; `ChatConfirmServlet` đối chiếu `token` trước khi tạo đơn thật để AI không bao giờ tự ý ghi DB.
- `LogoutServlet` gọi `session.invalidate()` để hủy toàn bộ phiên làm việc.

### 4. Xử lý lỗi chuẩn Servlet
- **Lỗi dữ liệu đầu vào / nghiệp vụ ở `doPost`**: Bắt `IllegalArgumentException` từ Service → gắn `error` rồi `doGet(request, response)` (nếu giữ form) hoặc `FlashUtil.setError` + `sendRedirect`.
- **Lỗi thiếu tham số / không tồn tại / sai quyền**: Gọi `response.sendError(400 / 404 / 403, message)`.
- **Lỗi CSDL (`SQLException`)**: Bọc thành `throw new ServletException(e)` để Tomcat bắt và hiển thị trang `500.jsp` cấu hình trong `web.xml` (không lộ stack trace ra giao diện người dùng).

---

## 5. Minh họa 2 luồng Request → Response thực tế (End-to-End)

### Luồng 1: Người dùng chưa đăng nhập bấm đặt sân (`/booking/create?fieldId=1`)
1. Trình duyệt gửi `GET /booking/create?fieldId=1`.
2. `EncodingFilter` đặt UTF-8, kiểm tra flash (không có).
3. `LoggingFilter` in `[Kèo Sân] GET .../booking/create`.
4. `AuthFilter` kiểm tra `session` thấy chưa có `currentUser` → lưu `returnUrl = "/booking/create?fieldId=1"` vào session → `sendRedirect("/login")` (dừng chain).
5. Trình duyệt gửi `GET /login` → qua Filter → `LoginServlet.doGet()` → `forward` `auth/login.jsp`.
6. Người dùng nhập form gửi `POST /login` → `LoginServlet.doPost()` xác thực đúng → lưu `User` vào `session`, lấy `returnUrl` và `sendRedirect("/booking/create?fieldId=1")`.
7. Trình duyệt gửi `GET /booking/create?fieldId=1` → lần này `AuthFilter` thấy đã có `User` → cho qua (`chain.doFilter`) → `BookingCreateServlet.doGet()` nạp thông tin sân + dịch vụ → `forward` `booking/create.jsp`.
8. Người dùng chọn giờ và bấm Đặt sân (`POST /booking/create`) → `BookingCreateServlet.doPost()` gọi `BookingService.createBooking(...)` (chạy JDBC Transaction khóa hàng sân `FOR UPDATE`) → `sendRedirect("/payment?bookingId=...")`.

### Luồng 2: Chủ sân hủy đơn theo chuẩn PRG (`POST /booking/cancel`)
1. Chủ sân bấm nút Hủy trên `/owner/bookings` → gửi `POST /booking/cancel` kèm `bookingId` và `back=/owner/bookings`.
2. Đi qua `EncodingFilter` (bỏ qua `FlashUtil.consume` vì là `POST`) → `LoggingFilter` → `AuthFilter` (đã đăng nhập → cho qua).
3. `BookingCancelServlet.doPost()` gọi `bookingService.cancelBooking(user, bookingId)`.
4. Thành công → gọi `FlashUtil.setSuccess(request, "...")` (lưu vào session) → `sendRedirect("/owner/bookings")`.
5. Trình duyệt gửi `GET /owner/bookings` → `EncodingFilter` gọi `FlashUtil.consume` (chuyển thông báo sang `request` và xóa khỏi `session`) → `AuthFilter` → `OwnerFilter` (kiểm tra `isOwner()`) → `OwnerBookingServlet.doGet()` → `forward` `owner/bookings.jsp` hiển thị toast thành công.
