# Football Field Booking — Website quản lý đặt sân bóng đá 5/7/11

Bài tập môn Java nâng cao: **Java + JSP + Servlet + Filter** (không dùng Spring Boot), Maven, MySQL.
Mô hình marketplace: **chủ sân tự đăng sân cho thuê, người chơi tự đặt sân, Admin vận hành nền tảng.**

## Tính năng MVP

- Guest: xem sân, lọc theo loại sân 5/7/11, khu vực, xem lịch trống theo ngày.
- Người chơi: đăng ký/đăng nhập, đặt sân theo bước 30 phút (chống trùng, tính tiền thường/cao điểm), thanh toán giả lập, hủy lịch trước 2 tiếng.
- Chủ sân: đăng sân chờ duyệt, sửa giá, khóa bảo trì, xem lịch đặt và doanh thu của sân mình.
- Admin: duyệt/từ chối sân, khóa tài khoản, xem toàn bộ lịch đặt.
- Giao diện Minimalist + dark mode, responsive điện thoại.

## Công nghệ

JDK 17 · Tomcat 10.1 · Jakarta Servlet 6.0 · JSP 3.1 · JSTL 3.0.1 · MySQL 8 · JDBC PreparedStatement · BCrypt · Gson · Tailwind CSS (CDN)

## Chạy nhanh ở máy cá nhân

1. Cài JDK 17, NetBeans, Tomcat 10.1, XAMPP (bật MySQL). Xem chi tiết trong `HUONG-DAN-SETUP.md`.
2. Tạo database bằng `database/schema.sql`, nạp dữ liệu mẫu bằng `database/seed.sql`.
3. Mở project trong NetBeans (Maven project), chạy (Run) → mở `http://localhost:8080/`.

## Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | admin@sanbong.vn | Admin@123 |
| Chủ sân | owner@sanbong.vn | Owner@123 |
| Người chơi | khach@sanbong.vn | Khach@123 |

## Cấu trúc thư mục

```text
src/main/java/
  controller/   Servlet (HomeServlet, FieldListServlet, BookingCreateServlet, ...)
  service/      Nghiệp vụ (AuthService, FieldService, BookingService)
  model/        POJO (User, Field, Booking, Payment)
  data/dao/     Interface DAO + Database factory
  data/impl/    Cài đặt DAO bằng JDBC
  data/driver/  MySQLDriver
  data/utils/   Constants, PasswordUtil, PriceUtil, DateTimeUtil
  filter/       EncodingFilter, AuthFilter, OwnerFilter, AdminFilter, LoggingFilter
  config/       AppConfig (đọc biến môi trường khi deploy)
src/main/webapp/
  WEB-INF/views/  JSP theo khu vực (home, field, auth, booking, payment, owner, admin)
  assets/         CSS + JS (dark mode, tính tiền, gọi API lịch trống)
database/         schema.sql + seed.sql
Dockerfile        Deploy Render
```

## Deploy

GitHub → TiDB Cloud (MySQL) → Render Docker. Biến môi trường: `DB_URL`, `DB_USER`, `DB_PASS`. Chi tiết trong `HUONG-DAN-SETUP.md`.

## Tài liệu kèm theo

- `HUONG-DAN-SETUP.md` — cài đặt từng bước NetBeans/XAMPP/Tomcat + deploy + xử lý lỗi thường gặp.
- `GIAI-THICH-CODE.md` — giải thích từng lớp code và kịch bản demo/bảo vệ trước thầy.
