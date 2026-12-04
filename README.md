# Kèo Sân — Website đặt sân bóng đá 5/7/11

Bài tập môn Java nâng cao: **Java + JSP + Servlet + Filter** (không dùng Spring Boot), Maven, MySQL.
Giao diện: **DaisyUI + Tailwind + Alpine.js + Lucide icons** (CDN, không cần Node).

## Kèo Sân là gì?

Nền tảng đặt sân bóng đá kiểu marketplace: chủ sân tự đăng sân cho thuê, người chơi tự tìm sân trống và đặt lịch, Admin vận hành nền tảng ở giữa (duyệt sân, kiểm duyệt, xử lý vi phạm).

## Chức năng chính (v4)

**Người chơi**
- Tìm sân theo từ khóa/quận/thành phố/loại sân 5-7-11/giá/điểm sao, sắp xếp và phân trang
- Xem lịch trống theo ngày, đặt sân bằng lưới ô giờ 30 phút (chống trùng lịch), giá thường/giờ vàng rõ ràng
- Tick dịch vụ đi kèm (nước, bib, trọng tài...), đặt cố định theo tuần tối đa 8 buổi
- Thanh toán SePay Sandbox (VietQR + IPN tự xác nhận) hoặc giả lập khi chưa cấu hình
- Hủy lịch theo chính sách hoàn cọc 12h/6h, đổi lịch khi còn trên 2 tiếng
- Đánh giá sân 1–5 sao sau khi đá xong, đọc đánh giá công khai của người khác
- Chatbot AI Gemini: hỏi sân/giá/lịch trống bằng tiếng Việt, đặt sân qua chat có bước xác nhận
- Quên mật khẩu qua link token, thông báo trong web

**Chủ sân**
- Đăng sân chờ Admin duyệt, sửa thông tin/giá/ảnh, bật bảo trì
- Quản lý dịch vụ đi kèm, xem lịch đặt, xác nhận đã đá xong
- Trả lời bình luận đánh giá trên sân của mình

**Admin**
- Duyệt/từ chối sân, khóa/mở tài khoản, xem toàn bộ lịch đặt
- Kiểm duyệt đánh giá, xem nhật ký chatbot và hộp thư gửi đi mô phỏng

## Chạy nhanh

1. Cài JDK 17, Tomcat 10.1, XAMPP (MySQL) — xem `HUONG-DAN-SETUP.md`.
2. Import `database/schema-v4.sql` rồi `database/seed-v4.sql`.
3. Mở project bằng NetBeans (Maven) và Run, hoặc deploy Render + TiDB theo hướng dẫn.

Tài khoản demo: `admin@sanbong.vn/Admin@123`, `owner@sanbong.vn/Owner@123`, `khach@sanbong.vn/Khach@123`.

## Cấu trúc code

```text
src/main/java/
  controller/   Servlet nhận request, gọi Service, forward JSP
  service/      Nghiệp vụ: BookingService, AuthService, ReviewService, ChatService...
  data/dao/     Interface DAO + factory Database.getXxxDao()
  data/impl/    Cài đặt DAO bằng JDBC PreparedStatement
  data/driver/  MySQLDriver tạo Connection
  data/utils/   Constants, PriceUtil, DateTimeUtil, PasswordUtil, TokenUtil
  model/        POJO: User, Field, Booking, Payment, Review...
  filter/       Encoding, Logging, Auth, Owner, Admin
  config/       AppConfig đọc biến môi trường
src/main/webapp/
  WEB-INF/views/  JSP (layout/header, footer, chat-widget + từng trang)
  assets/         CSS/JS/ảnh dự phòng
database/         schema-v4.sql, seed-v4.sql, migration-v4.sql
```

Tài liệu kèm theo: `HUONG-DAN-SETUP.md` (cài đặt + deploy), `GIAI-THICH-CODE.md` (giải thích code để bảo vệ trước thầy).
