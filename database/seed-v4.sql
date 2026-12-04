-- ============================================================
-- Kèo Sân — Dữ liệu mẫu v4
-- Tài khoản demo (mật khẩu đã băm BCrypt, giữ nguyên như MVP):
--   Admin     : admin@sanbong.vn / Admin@123
--   Chủ sân   : owner@sanbong.vn / Owner@123
--   Người chơi: khach@sanbong.vn / Khach@123
-- Nếu chạy trên DB MVP đã có sẵn users/fields/bookings,
-- chỉ chạy phần từ "-- Dịch vụ mẫu" trở xuống (bỏ qua phần trên).
-- ============================================================
USE football_booking;

INSERT INTO users(id, full_name, email, phone, password_hash, role, status) VALUES
(1, 'Quản Trị Viên', 'admin@sanbong.vn', '0900000001', '$2a$10$1vpzEryQXUwQBMUZvggOoemHSO4wS/wk9ARW9R3/kO/hSO1YClmwe', 'ADMIN', 'ACTIVE'),
(2, 'Nguyễn Văn Chủ Sân', 'owner@sanbong.vn', '0900000002', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(3, 'Trần Văn Khách', 'khach@sanbong.vn', '0900000003', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(4, 'Lê Thị Đội Trưởng', 'doitruong@sanbong.vn', '0900000004', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE');

-- 6 sân đã duyệt (mỗi loại 5/7/11 có 2 sân) + 1 sân chờ duyệt để demo Admin duyệt
INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status, avg_rating, review_count, latitude, longitude) VALUES
(1, 2, 'Sân Bóng Cầu Giấy 1', 5, 'Cỏ nhân tạo', 'Số 1 Cầu Giấy', 'Cầu Giấy', 'Hà Nội', 'Sân 5 cỏ nhân tạo mới, đèn LED sáng, có bãi xe rộng.', 'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=800&q=80', 300000, 500000, 'APPROVED', 'ACTIVE', 4.5, 2, 21.0362, 105.7906),
(2, 2, 'Sân Bóng Mỹ Đình 5', 5, 'Cỏ nhân tạo', 'Đường Tân Mỹ', 'Nam Từ Liêm', 'Hà Nội', 'Sân 5 gần sân vận động Mỹ Đình, giá tốt giờ thấp điểm.', 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=800&q=80', 250000, 450000, 'APPROVED', 'ACTIVE', 4.0, 1, 21.0208, 105.7647),
(3, 2, 'Sân Bóng Định Công 7', 7, 'Cỏ nhân tạo', 'Số 99 Định Công', 'Hoàng Mai', 'Hà Nội', 'Sân 7 rộng, có phòng thay đồ và nước uống.', 'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80', 500000, 800000, 'APPROVED', 'ACTIVE', 5.0, 1, 20.9806, 105.8378),
(4, 2, 'Sân Bóng Thảo Điền 7', 7, 'Cỏ nhân tạo', 'Đường Quốc Hương', 'Thủ Đức', 'Hồ Chí Minh', 'Sân 7 khu Thảo Điền, mặt cỏ đẹp, đèn chuẩn thi đấu.', 'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80', 550000, 850000, 'APPROVED', 'ACTIVE', 0, 0, 10.8032, 106.7333),
(5, 2, 'Sân Bóng Phú Thọ 11', 11, 'Cỏ nhân tạo', 'Đường Lý Thường Kiệt', 'Quận 11', 'Hồ Chí Minh', 'Sân 11 tiêu chuẩn, phù hợp đá giải phong trào.', 'https://images.unsplash.com/photo-1489944440615-453fc2b6a9a9?w=800&q=80', 1200000, 1800000, 'APPROVED', 'ACTIVE', 0, 0, 10.7644, 106.6580),
(6, 2, 'Sân Bóng Hòa Xuân 11', 11, 'Cỏ nhân tạo', 'Khu Hòa Xuân', 'Cẩm Lệ', 'Đà Nẵng', 'Sân 11 mới xây, không gian thoáng, giá ưu đãi.', 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80', 1000000, 1500000, 'APPROVED', 'ACTIVE', 0, 0, 16.0135, 108.2255),
(7, 2, 'Sân Bóng Tam Trinh 5 (chờ duyệt)', 5, 'Cỏ nhân tạo', 'Đường Tam Trinh', 'Hoàng Mai', 'Hà Nội', 'Sân mới đăng, chờ Admin duyệt để demo luồng duyệt sân.', '', 200000, 350000, 'PENDING', 'ACTIVE', 0, 0, NULL, NULL);

-- Lịch mẫu: 1 lịch đã đá xong (để demo đánh giá) + 1 lịch hôm nay đã xác nhận
INSERT INTO bookings(id, booking_code, user_id, field_id, booking_date, start_time, end_time, total_price, status, note) VALUES
(1, 'SAN1001', 3, 1, CURDATE(), '18:00:00', '19:30:00', 750000, 'CONFIRMED', 'FC Anh Em, 10 người'),
(2, 'SAN1002', 3, 1, DATE_SUB(CURDATE(), INTERVAL 7 DAY), '19:00:00', '20:30:00', 750000, 'COMPLETED', 'Đá giao hữu tuần trước'),
(3, 'SAN1003', 4, 1, DATE_SUB(CURDATE(), INTERVAL 5 DAY), '17:30:00', '19:00:00', 650000, 'COMPLETED', 'Đội nữ đá tập'),
(4, 'SAN1004', 3, 2, DATE_SUB(CURDATE(), INTERVAL 3 DAY), '18:00:00', '19:00:00', 450000, 'COMPLETED', 'Đá thử sân mới'),
(5, 'SAN1005', 4, 3, DATE_SUB(CURDATE(), INTERVAL 2 DAY), '19:00:00', '20:30:00', 1200000, 'COMPLETED', 'Đá giải công ty');

INSERT INTO payments(booking_id, amount, method, status, transaction_id, paid_at) VALUES
(1, 750000, 'MOCK', 'PAID', 'MOCKSEED001', NOW()),
(2, 750000, 'MOCK', 'PAID', 'MOCKSEED002', NOW()),
(3, 650000, 'MOCK', 'PAID', 'MOCKSEED003', NOW()),
(4, 450000, 'MOCK', 'PAID', 'MOCKSEED004', NOW()),
(5, 1200000, 'MOCK', 'PAID', 'MOCKSEED005', NOW());

-- Dịch vụ mẫu cho sân 1 và sân 3
INSERT INTO services(field_id, name, price, status) VALUES
(1, 'Thùng nước 24 chai', 100000, 'ACTIVE'),
(1, 'Bộ bib tập 10 áo', 50000, 'ACTIVE'),
(1, 'Trọng tài', 200000, 'ACTIVE'),
(3, 'Thùng nước 24 chai', 100000, 'ACTIVE'),
(3, 'Bóng thi đấu', 80000, 'ACTIVE'),
(3, 'Quay video trận đấu', 300000, 'ACTIVE');

-- Đánh giá mẫu (khớp với avg_rating/review_count ở trên)
INSERT INTO reviews(booking_id, user_id, field_id, rating, comment, owner_reply, status) VALUES
(2, 3, 1, 5, 'Sân đẹp, cỏ mới, đèn sáng đều. Bãi xe rộng, chủ sân nhiệt tình. Sẽ quay lại!', 'Cảm ơn đội bạn nhiều, hẹn gặp lại cuối tuần này nhé!', 'VISIBLE'),
(3, 4, 1, 4, 'Sân tốt, giá giờ vàng hơi cao nhưng xứng đáng. Phòng thay đồ sạch.', NULL, 'VISIBLE'),
(4, 3, 2, 4, 'Giá mềm, sân ổn. Giờ cao điểm hơi đông người xem.', NULL, 'VISIBLE'),
(5, 4, 3, 5, 'Sân 7 rộng nhất khu vực, mặt cỏ êm. Đá giải công ty rất hợp.', 'Cảm ơn bạn đã tin tưởng sân Định Công!', 'VISIBLE');
