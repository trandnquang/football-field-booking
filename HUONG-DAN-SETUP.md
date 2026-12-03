# Hướng dẫn setup đầy đủ — Football Field Booking

Làm theo đúng thứ tự. Tổng thời gian lần đầu: khoảng 45–60 phút (chủ yếu chờ tải phần mềm).

---

## Phần 1. Cài phần mềm (Windows)

### 1.1 JDK 17

1. Tải **Eclipse Temurin JDK 17** (bản .msi) tại adoptium.net, cài mặc định.
2. Mở Command Prompt, gõ `java -version` → thấy `17.x` là đúng.

### 1.2 XAMPP (chỉ dùng MySQL)

1. Tải XAMPP tại apachefriends.org, cài mặc định.
2. Mở XAMPP Control Panel → bấm **Start** ở dòng **MySQL**. Apache không cần bật.
3. Lưu ý: **XAMPP không có Tomcat.** Tomcat cài riêng ở bước 1.3.

### 1.3 Tomcat 10.1 (bắt buộc đúng bản 10.1)

1. Tải **Apache Tomcat 10.1** (bản zip) tại tomcat.apache.org, giải nén vào `C:\tomcat10`.
2. Không dùng Tomcat 9 (dùng `javax.servlet`, project dùng `jakarta.servlet` → sẽ lỗi).

### 1.4 NetBeans

1. Tải NetBeans 21+ tại netbeans.apache.org, cài mặc định.
2. Mở NetBeans → menu **Tools → Servers → Add Server → Apache Tomcat or TomEE** → chọn thư mục `C:\tomcat10` → đặt username/password tùy ý (ví dụ `tomcat` / `tomcat`) → Finish.

---

## Phần 2. Tạo database

1. Mở trình duyệt vào `http://localhost/phpmyadmin` (cần bật Apache trong XAMPP chỉ để mở phpMyAdmin, hoặc dùng MySQL Workbench).
2. Tab **Import** → chọn file `database/schema.sql` trong project → Go.
3. Import tiếp `database/seed.sql` → Go.
4. Kiểm tra: database `football_booking` có 4 bảng `users`, `fields`, `bookings`, `payments`; bảng `users` có 4 dòng, `fields` có 7 dòng.

Cách khác bằng dòng lệnh: mở thư mục `C:\xampp\mysql\bin`, chạy:
`mysql -u root < "duong-dan\database\schema.sql"` rồi tương tự với `seed.sql`.

---

## Phần 3. Mở và chạy project trong NetBeans

1. Giải nén project, mở NetBeans → **File → Open Project** → chọn thư mục `football-field-booking` (có file `pom.xml`) → Open.
2. Chờ NetBeans tải thư viện Maven (lần đầu 2–5 phút, cần mạng).
3. Chuột phải project → **Properties → Run** → chọn Server là Tomcat 10.1 vừa thêm → OK.
4. Bấm nút **Run** (tam giác xanh). NetBeans build file WAR và deploy lên Tomcat.
5. Trình duyệt mở `http://localhost:8080/` → thấy trang chủ SanBong.vn là thành công.

### Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | admin@sanbong.vn | Admin@123 |
| Chủ sân | owner@sanbong.vn | Owner@123 |
| Người chơi | khach@sanbong.vn | Khach@123 |

### Kịch bản test nhanh 5 phút

1. Trang chủ → lọc sân 5 → mở chi tiết → xem lịch trống.
2. Đăng nhập `khach@sanbong.vn` → đặt sân 18:00–19:30 → thanh toán giả lập → vào "Lịch của tôi".
3. Đặt trùng đúng khung đó lần nữa → hệ thống từ chối.
4. Đăng nhập `owner@sanbong.vn` → đăng sân mới → thấy "Chờ duyệt".
5. Đăng nhập `admin@sanbong.vn` → duyệt sân → sân hiện ở trang chủ.

---

## Phần 4. Deploy lên mạng (Render + TiDB, miễn phí, không cần Visa)

### 4.1 Đưa code lên GitHub

1. Tạo repo mới tên `football-field-booking` tại github.com/trandnquang (chọn Public).
2. Trong thư mục project, chạy:
   `git init` → `git add .` → `git commit -m "MVP dat san bong da"` → `git remote add origin https://github.com/trandnquang/football-field-booking.git` → `git push -u origin main`

### 4.2 Tạo database cloud TiDB

1. Đăng ký tại tidbcloud.com bằng GitHub (không cần thẻ).
2. Tạo **Starter** cluster miễn phí, chọn region gần Việt Nam (Singapore).
3. Vào **Connect** → lấy Host, Port (4000), User, Password.
4. Mở **SQL Editor** trong TiDB Cloud → dán nội dung `schema.sql` chạy → dán tiếp `seed.sql` chạy.
5. Ghép JDBC URL dạng: `jdbc:mysql://<host>:4000/football_booking?useSSL=true&serverTimezone=Asia/Ho_Chi_Minh`

### 4.3 Deploy Render

1. Đăng ký tại render.com bằng GitHub (không cần thẻ).
2. **New → Web Service** → chọn repo `football-field-booking` → Runtime: **Docker** → Instance Type: **Free**.
3. Mục **Environment Variables** thêm 3 biến: `DB_URL` (URL TiDB ở trên), `DB_USER`, `DB_PASS`.
4. Bấm **Create Web Service**, chờ 3–7 phút. Render cho link dạng `https://football-field-booking.onrender.com`.
5. Mở link kiểm tra đăng nhập được. **Trước giờ demo mở link trước 5 phút** vì bản free ngủ sau 15 phút không dùng, lần mở đầu chờ khoảng 1 phút.

---

## Phần 5. Lỗi thường gặp và cách sửa

| Lỗi | Nguyên nhân | Cách sửa |
|---|---|---|
| `ClassNotFoundException: com.mysql.cj.jdbc.Driver` | Chưa tải xong thư viện Maven | Chuột phải project → Clean and Build, chờ tải xong |
| `Communications link failure` / không kết nối DB | MySQL chưa bật hoặc sai mật khẩu | Bật MySQL trong XAMPP; kiểm tra `Constants.java` (root / mật khẩu trống) |
| `404` khi mở trang chủ | Tomcat chưa chạy hoặc sai context | Kiểm tra NetBeans đã Run thành công; thử `http://localhost:8080/home` |
| Lỗi `javax.servlet` / `jakarta` | Dùng Tomcat 9 | Đổi sang Tomcat 10.1 |
| Tiếng Việt bị lỗi font | File chưa lưu UTF-8 | Project đã đặt UTF-8 sẵn; khi sửa file giữ nguyên encoding |
| Render mở chậm lần đầu | Bản free ngủ | Mở link trước demo 5 phút, chuẩn bị video backup |
| Đăng nhập demo không được | Chưa import seed.sql | Import lại `seed.sql` |

---

## Phần 6. Checklist trước khi nộp

- [ ] Chạy được ở máy bằng NetBeans + Tomcat 10.1 + XAMPP
- [ ] Đã import schema + seed, đăng nhập được 3 tài khoản demo
- [ ] Link public mở được trên điện thoại
- [ ] Đã quay video backup 5 phút
- [ ] Đọc `GIAI-THICH-CODE.md` và tự giải thích được Filter, Session, chống trùng lịch
