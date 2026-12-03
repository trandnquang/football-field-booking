# Giải thích code — Tài liệu bảo vệ trước thầy

Mục tiêu: thầy hỏi tới đâu, bạn chỉ được vào đúng file và nói được trong 1–2 câu.

---

## 1. Kiến trúc tổng thể (MVC Model 2)

```text
Trình duyệt -> Filter (Encoding, Logging, Auth, Owner, Admin)
            -> Servlet (controller) nhận request, gọi Service
            -> Service (nghiệp vụ: chống trùng, tính tiền, phân quyền)
            -> DAO interface -> Impl (JDBC PreparedStatement) -> MySQL
            -> Servlet forward sang JSP (chỉ hiển thị bằng JSTL/EL)
```

So với code mẫu shopping của thầy: giữ nguyên khung `controller / model / data.dao / data.impl / data.driver / data.utils`, thêm lớp `service` và `filter` để tách nghiệp vụ và phân quyền — đây là điểm nâng cấp chính.

## 2. Từng lớp làm gì

| Lớp | File tiêu biểu | Nói với thầy |
|---|---|---|
| Filter | `AuthFilter`, `AdminFilter`, `OwnerFilter` | Chạy trước Servlet. Chưa đăng nhập thì chặn về login; không phải Admin thì trả 403 ở `/admin/*`. |
| Controller | `HomeServlet`, `BookingCreateServlet` | Chỉ nhận tham số, gọi Service, setAttribute, forward JSP. Không chứa SQL, không tính tiền. |
| Service | `BookingService`, `FieldService`, `AuthService` | Giữ toàn bộ quy tắc nghiệp vụ: validate, chống trùng lịch, tính tiền, kiểm tra quyền sở hữu sân. |
| DAO | `FieldDao` + `FieldImpl` | Interface + cài đặt JDBC. Lấy qua `Database.getFieldDao()` giống mẫu `Database.getProductDao()`. |
| Model | `Field`, `Booking` | POJO field private + getter/setter. Tiền VND dùng `int`. |
| View | JSP trong `WEB-INF/views` | Chỉ JSTL/EL, không scriptlet. Để trong WEB-INF nên không vào thẳng bằng URL được. |

## 3. Ba đoạn code thầy hay hỏi nhất

### 3.1 Chống trùng lịch (`BookingService.createBooking`)

Lấy mọi lịch PENDING/CONFIRMED của sân trong ngày, kiểm tra chồng lấn bằng công thức: `giờ mới bắt đầu < giờ cũ kết thúc VÀ giờ cũ bắt đầu < giờ mới kết thúc` (`DateTimeUtil.overlaps`). Trùng thì ném lỗi tiếng Việt, không lưu.

### 3.2 Tính tiền hai mức giá (`PriceUtil.calculate`)

Chia khung đặt thành từng block 30 phút. Block bắt đầu trong 17:00–21:00 dùng giá cao điểm, còn lại dùng giá thường. Ví dụ 16:30–18:00, thường 300k/giờ, cao điểm 500k/giờ → 150k + 250k + 250k = 650k.

### 3.3 Đăng nhập và Session (`LoginServlet` + `AuthFilter`)

Đăng nhập đúng thì lưu object `User` vào Session với tên `currentUser`. Mọi trang cần đăng nhập đều qua `AuthFilter` kiểm tra Session này. Mật khẩu lưu dạng BCrypt (`PasswordUtil`), không lưu mật khẩu gốc.

### 3.4 Chống SQL Injection

Mọi câu SQL trong `data/impl` đều dùng `PreparedStatement` với dấu `?`, không nối chuỗi bằng dữ liệu người dùng nhập. Mỗi method DAO mở Connection riêng bằng try-with-resources nên không rò rỉ kết nối.

## 4. Phân quyền 4 vai trò

- **Guest:** xem sân, xem lịch trống.
- **CUSTOMER (người chơi):** đặt/hủy lịch của mình, thanh toán giả lập.
- **OWNER (chủ sân):** quản lý sân của mình (Service kiểm tra `field.ownerId == currentUser.id`), xem lịch thuộc sân mình. Tài khoản thường tạo sân đầu tiên sẽ được nâng lên OWNER.
- **ADMIN:** duyệt sân, khóa tài khoản, xem toàn hệ thống. Admin là bên trung gian vận hành nền tảng, không trực tiếp điều hành từng sân.

## 5. Thanh toán giả lập và hướng SePay

MVP dùng `PaymentServlet` + `MockConfirmServlet`: hiện QR mẫu, bấm "Giả lập đã thanh toán" thì gọi `BookingService.confirmMockPayment` — cùng hàm mà webhook thật sẽ gọi. Sau MVP, SePay Sandbox sẽ thay nút bấm bằng chuyển khoản thật vào tài khoản test + IPN Servlet nhận thông báo và gọi đúng hàm đó. Cột `transaction_id` UNIQUE đã sẵn để chống xử lý trùng IPN.

## 6. Kịch bản demo 5–7 phút

1. Guest lọc sân 5, mở chi tiết xem timeline trống. (30 giây)
2. Đăng nhập người chơi, đặt 18:00–19:30, chỉ vào tiền cao điểm tự tính. (1 phút)
3. Đặt trùng khung đó → bị từ chối. Chỉ vào code `BookingService`. (1 phút)
4. Thanh toán giả lập → lịch chuyển Đã xác nhận. (30 giây)
5. Đăng nhập chủ sân, đăng sân mới → Chờ duyệt. (1 phút)
6. Đăng nhập Admin, duyệt sân → sân hiện công khai. (1 phút)
7. Bật dark mode, mở link public trên điện thoại. (30 giây)
8. Mở code: Filter → Servlet → Service → DAO theo một luồng đặt sân. (1 phút)

## 7. Câu hỏi dự phòng

- **Vì sao không dùng Spring Boot?** Đề bài môn Java nâng cao yêu cầu Servlet/JSP/Filter thuần để hiểu cơ chế request/response, Session, Filter chain.
- **Vì sao có lớp Service mà mẫu của thầy không có?** Mẫu gọi thẳng DAO từ Servlet; thêm Service để nghiệp vụ chống trùng/tính tiền không bị lặp và dễ kiểm tra.
- **Sân 5/7/11 xử lý thế nào?** Cột `size` trong bảng `fields` với CHECK (5,7,11), lọc bằng tham số `size` ở `FieldListServlet`.
- **Deploy thế nào?** Dockerfile build WAR bằng Maven, chạy Tomcat 10.1 trên Render; DB TiDB Cloud qua biến môi trường, `AppConfig` đọc env thay cho hằng số local.
