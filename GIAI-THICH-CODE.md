# Giải thích code — Tài liệu bảo vệ trước thầy (Kèo Sân v4)

Mục tiêu: thầy hỏi tới đâu, bạn chỉ được vào đúng file và nói được trong 1–2 câu.
Kiến trúc giữ nguyên khung mẫu của thầy: **Servlet → Service → DAO (interface + Impl) → JDBC**, JSP ở `WEB-INF/views`, Filter chặn quyền. Không dùng Spring.

---

## 1. Luồng một request chạy thế nào?

Ví dụ đặt sân: trình duyệt gửi POST `/booking/create` → `EncodingFilter` đặt UTF-8 → `AuthFilter` kiểm tra đăng nhập → `BookingCreateServlet` đọc tham số → gọi `BookingService.createBooking()` → Service kiểm tra hợp lệ + chống trùng + tính tiền → `BookingDao.insert()` (cài đặt ở `BookingImpl` bằng PreparedStatement) → Servlet redirect sang `/payment`.

## 2. Chống trùng lịch ở đâu?

`BookingService.validateSlot()`: lấy các lịch PENDING/CONFIRMED cùng sân cùng ngày bằng `BookingDao.findActiveByFieldAndDate()`, rồi kiểm tra chồng lấn bằng `DateTimeUtil.overlaps(start, end, s2, e2)` với công thức `a < d && c < b`. Hai lịch sát nhau (19:30 kết thúc, 19:30 bắt đầu) không bị coi là trùng.

## 3. Tính tiền thế nào?

`PriceUtil.calculate()` chia khung giờ thành block 30 phút; block nào bắt đầu trong 17:00–21:00 dùng giá giờ vàng, còn lại dùng giá thường. Ví dụ 16:30–18:00 với giá 300k/500k = 150k + 250k + 250k = 650k. Tiền dùng `int` VNĐ để tránh sai số thập phân. Dịch vụ đi kèm cộng thêm từ bảng `services`, giá được "đóng băng" vào `booking_services.price_snapshot`.

## 4. Chính sách hủy/hoàn cọc 12h/6h

`BookingService.calculateRefund(amount, hoursBeforeKickoff)`: còn ≥12h hoàn 100%, 6–12h hoàn 50%, dưới 6h hoàn 0%. Khi hủy, số tiền hoàn ghi vào `payments.refund_amount`, trạng thái thanh toán chuyển `REFUNDED`. Đổi lịch (`rescheduleBooking`) yêu cầu còn trên 2 tiếng và kiểm tra trùng lại từ đầu (bỏ qua chính lịch đang đổi nhờ tham số `excludeBookingId`).

## 5. Đặt cố định theo tuần

`BookingService.createRecurringBooking()`: kiểm tra **toàn bộ** các buổi trước; nếu có buổi trùng thì báo lỗi liệt kê ngày trùng và không tạo buổi nào (all-or-nothing). Tối đa 8 tuần (`Constants.MAX_REPEAT_WEEKS`).

## 6. Đánh giá sân (review)

Chỉ lịch `COMPLETED` mới đánh giá được, mỗi lịch 1 review (cột `booking_id` UNIQUE). `ReviewService.createReview()` kiểm tra quyền sở hữu lịch + trạng thái, sau đó `refreshFieldRating()` tính lại `fields.avg_rating`/`review_count` từ các review đang `VISIBLE`. Chủ sân trả lời qua `OwnerReviewServlet`; Admin ẩn review vi phạm qua `AdminReviewServlet` (điểm trung bình tự tính lại). Người chưa đăng nhập vẫn **đọc** được review ở trang chi tiết sân.

## 7. Thanh toán SePay + IPN

Trang `/payment`: nếu có `SEPAY_MERCHANT_ID` thì hiện QR VietQR với nội dung chuyển khoản là mã lịch (ví dụ `SAN1024`); chưa có thì hiện nút giả lập. Khi tiền vào, SePay gọi POST `/payment/sepay-ipn` (`SePayIpnServlet`): kiểm tra header `Authorization: Apikey ...` nếu đã cấu hình `SEPAY_API_KEY`, chống trùng bằng `transaction_id` UNIQUE (IPN gửi lại vẫn chỉ ghi 1 lần), kiểm tra đủ số tiền, rồi `markPaid()` + chuyển lịch sang `CONFIRMED`.

## 8. Chatbot AI Gemini — phần thầy hay hỏi nhất

Luồng: widget chat (Alpine.js ở `layout/chat-widget.jsp`) → POST `/api/chat` (`ChatServlet`: giới hạn 20 tin/giờ/session) → `ChatService.chat()`:

- **Có `GEMINI_API_KEY`:** gọi REST `generativelanguage.googleapis.com/v1beta/models/{model}:generateContent` bằng `java.net.http.HttpClient` + Gson. System instruction khóa phạm vi: chỉ trả lời về sân/giá/lịch/chính sách của Kèo Sân, ngoài phạm vi từ chối bằng câu cố định.
- **Function calling:** model được khai báo 7 hàm (`searchFields`, `getAvailability`, `getFieldDetail`, `getReviews`, `getMyBookings`, `getPolicy`, `proposeBooking`). Khi model yêu cầu gọi hàm, **server** thực thi bằng DAO thật rồi gửi JSON ngược lại — model không tự bịa giá/lịch trống, không truy cập DB trực tiếp.
- **Đặt sân qua chat an toàn:** `proposeBooking` chỉ tạo *đề xuất* (đã kiểm tra trùng + tính tiền ở server) lưu trong session kèm token. Người dùng bấm nút "Xác nhận đặt" → `ChatConfirmServlet` đối chiếu token rồi mới gọi `BookingService.createBooking()`. Model không bao giờ tự ghi DB.
- **Không có key / Gemini lỗi:** `faqAnswer()` trả lời bằng luật từ khóa (bỏ dấu tiếng Việt để so khớp) + tra cứu DB thật, nên demo lớp học không gãy.
- Mọi lượt chat ghi vào `chat_logs` để Admin kiểm tra.

## 9. Quên mật khẩu

`AuthService.requestPasswordReset()`: tạo token ngẫu nhiên (`TokenUtil`, SecureRandom), DB chỉ lưu bản băm SHA-256 + hạn 30 phút. Vì chưa có SMTP, "email" ghi vào bảng `email_outbox` (Admin xem link ở trang Nhật ký chatbot). `resetPassword()` đối chiếu bản băm, còn hạn và chưa dùng mới cho đổi, dùng xong đánh dấu `used=1`.

## 10. Giao diện DaisyUI + lưới ô giờ

- DaisyUI 5 + Tailwind qua CDN, hai theme tùy biến `keosan`/`keosan-dark` khai báo ngay trong `layout/header.jsp`. Form dùng class `input/select/checkbox` của DaisyUI — đây là cách sửa dứt điểm lỗi checkbox vỡ của bản MVP (trước đây CSS đặt `input{width:100%}` cho mọi input).
- Lưới ô giờ ở `assets/js/slot-picker.js`: vẽ ô 30 phút từ 05:00–23:00, gọi `/api/availability` để tô ô đã đặt, ô giờ vàng viền cam, bấm 2 lần để chọn khoảng. Server vẫn kiểm tra lại toàn bộ khi submit (không tin dữ liệu từ trình duyệt).
- Ảnh sân lỗi link tự thay bằng `assets/img/field-placeholder.svg` qua `onerror="imgFallback(this)"`.

## 11. Bảo mật đã làm

- Mật khẩu băm BCrypt (`PasswordUtil`), không lưu mật khẩu gốc.
- Mọi SQL dùng PreparedStatement với dấu `?` (chống SQL Injection).
- Phân quyền bằng Filter: `AuthFilter` (đăng nhập), `OwnerFilter` (/owner/*), `AdminFilter` (/admin/*). Service kiểm tra quyền sở hữu trước khi sửa/hủy (không chỉ dựa vào giao diện ẩn nút).
- API key (Gemini/SePay) chỉ đọc từ biến môi trường qua `AppConfig`, không hard-code, không commit.
- Chatbot: giới hạn tần suất, cắt độ dài tin nhắn, hàm tra cứu chỉ SELECT.

## 12. Câu hỏi thầy có thể hỏi thêm

- *"Sao không dùng Spring?"* → Đề bài yêu cầu Servlet/JSP/Filter thuần; kiến trúc phân lớp vẫn rõ ràng và dễ mở rộng.
- *"Hai người đặt cùng lúc một khung giờ thì sao?"* → Kiểm tra trùng chạy ở Service trước khi insert; ở quy mô đồ án chấp nhận được, muốn chặt hơn có thể thêm transaction/khóa dòng.
- *"Chatbot có bịa giá không?"* → Không: giá chỉ lấy từ hàm `searchFields/getFieldDetail` do server chạy; system instruction cấm bịa và giới hạn đặt ở code.
- *"Mất mạng Gemini thì sao?"* → Tự rơi về FAQ dự phòng, web vẫn chạy.
