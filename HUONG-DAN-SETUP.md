# Hướng dẫn setup đầy đủ — Kèo Sân v4

Có 2 tình huống: **(A) nâng cấp bản MVP đang chạy trên Render + TiDB** (khuyến nghị, giữ nguyên dữ liệu) và **(B) cài mới từ đầu ở máy local**.

---

## A. Nâng cấp bản đang chạy (Render + TiDB)

### Bước 1 — Chạy migration trên TiDB

1. Vào TiDB Cloud → cluster → **SQL Editor**, chọn database `football_booking`.
2. Mở file `database/migration-v4.sql`, copy toàn bộ, dán vào và **Run**.
   File này chỉ THÊM cột/bảng mới (reviews, services, chat_logs...), không xóa dữ liệu cũ.
3. (Tùy chọn) Muốn có dữ liệu mẫu v4 (dịch vụ, đánh giá): mở `database/seed-v4.sql`,
   chỉ chạy phần từ dòng `-- Dịch vụ mẫu cho sân 1 và sân 3` trở xuống
   (phần trên sẽ trùng khóa chính vì users/fields đã có).

### Bước 2 — Đẩy code v4 lên GitHub

```bash
cd football-booking-v4
git init
git add .
git commit -m "Keo San v4: giao dien DaisyUI, review, chatbot Gemini, SePay"
git branch -M main
git remote add origin https://github.com/trandnquang/<repo-cua-ban>.git
git push -u origin main
```

> Nếu dùng lại repo cũ của MVP: copy toàn bộ file v4 đè lên thư mục repo cũ rồi commit/push như bình thường.

### Bước 3 — Thêm biến môi trường trên Render

Vào Render → Web Service → **Environment**, giữ nguyên 3 biến cũ và thêm:

| Biến | Giá trị | Bắt buộc? |
|---|---|---|
| `DB_URL` | (đã có) `jdbc:mysql://<DB_HOST>:4000/football_booking?sslMode=REQUIRED&serverTimezone=Asia/Ho_Chi_Minh` | Có |
| `DB_USER` | (đã có) DB_USERNAME của TiDB, dạng `xxxx.root` | Có |
| `DB_PASS` | (đã có) mật khẩu TiDB | Có |
| `GEMINI_API_KEY` | Key Gemini bạn tự tạo (xem Bước 4) | Không — thiếu thì chatbot chạy FAQ |
| `GEMINI_MODEL` | `gemini-2.0-flash` | Không |
| `SEPAY_MERCHANT_ID` | Mã merchant SePay Sandbox | Không — thiếu thì thanh toán giả lập |
| `SEPAY_API_KEY` | API key xác thực webhook SePay | Không |
| `APP_BASE_URL` | `https://<ten-service>.onrender.com` | Nên có (link đặt lại mật khẩu) |

### Bước 4 — Tạo Gemini API key (miễn phí, không cần thẻ)

1. Vào Google AI Studio → **Get API key** → tạo key mới.
2. Copy key và dán thẳng vào Render Environment ở Bước 3.
3. **Tuyệt đối không dán key vào chat, không commit vào GitHub.**

### Bước 5 — Deploy và kiểm tra

Render tự deploy khi có commit mới. Sau khi deploy xong, kiểm tra nhanh:

- [ ] Trang chủ hiện thương hiệu **Kèo Sân**, đổi được sáng/tối
- [ ] Đăng nhập 3 tài khoản demo vẫn được
- [ ] Trang Tìm sân lọc được, thẻ sân hiện điểm sao
- [ ] Đặt sân bằng lưới ô giờ, thanh toán giả lập thành công
- [ ] Bong bóng chat góc phải trả lời được câu "Sân 5 giá bao nhiêu?"
- [ ] Chủ sân trả lời được bình luận ở Kênh chủ sân → Đánh giá

---

## B. Cài mới ở máy local (NetBeans + XAMPP)

### 1. Cài phần mềm

- **JDK 17** (Temurin/Adoptium)
- **Apache Tomcat 10.1** (XAMPP không có Tomcat, phải cài riêng)
- **XAMPP** (chỉ dùng MySQL)
- **NetBeans IDE** (bản có hỗ trợ Maven)

### 2. Tạo database

1. Mở XAMPP → Start **MySQL**.
2. Vào `http://localhost/phpmyadmin` → tab **Import** → chọn `database/schema-v4.sql` → Go.
3. Import tiếp `database/seed-v4.sql`.

### 3. Chạy project

1. Mở NetBeans → Open Project → chọn thư mục `football-booking-v4`.
2. Chuột phải project → Properties → Run → chọn Server là **Tomcat 10.1**.
3. Bấm **Run**. NetBeans tự tải thư viện bằng Maven và mở trình duyệt.

> Chạy local không cần biến môi trường: code tự dùng MySQL local
> (`root`, không mật khẩu) trong `Constants.java`. Muốn test chatbot Gemini ở local,
> đặt biến môi trường `GEMINI_API_KEY` cho tiến trình Tomcat/NetBeans.

### 4. Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | admin@sanbong.vn | Admin@123 |
| Chủ sân | owner@sanbong.vn | Owner@123 |
| Người chơi | khach@sanbong.vn | Khach@123 |

---

## C. Lưu ý quan trọng

- **Quên mật khẩu khi chưa có SMTP:** link đặt lại mật khẩu được ghi vào bảng
  `email_outbox` và in ra log. Admin xem link ở trang **Quản trị → Nhật ký chatbot**
  (mục Hộp thư gửi đi). Khi nào cấu hình SMTP thật thì thay phần ghi outbox bằng gửi mail.
- **SePay Sandbox:** tạo tài khoản SePay test, lấy mã merchant + API key,
  đặt webhook URL là `https://<ten-service>.onrender.com/payment/sepay-ipn`.
  Nội dung chuyển khoản phải chứa mã lịch (ví dụ `SAN1024`) để hệ thống tự xác nhận.
- **Render free ngủ sau 15 phút:** lần mở đầu tiên chờ khoảng 1 phút là bình thường.
- **Không commit `.env` thật** lên GitHub (đã có trong `.gitignore`).
