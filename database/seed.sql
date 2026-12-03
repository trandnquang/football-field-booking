-- ============================================================
-- Du lieu mau (seed) - Football Field Booking
-- Tai khoan demo (mat khau da bam BCrypt):
--   Admin     : admin@sanbong.vn / Admin@123
--   Chu san   : owner@sanbong.vn / Owner@123
--   Nguoi choi: khach@sanbong.vn / Khach@123
-- ============================================================
USE football_booking;

INSERT INTO users(id, full_name, email, phone, password_hash, role, status) VALUES
(1, 'Quan Tri Vien', 'admin@sanbong.vn', '0900000001', '$2a$10$1vpzEryQXUwQBMUZvggOoemHSO4wS/wk9ARW9R3/kO/hSO1YClmwe', 'ADMIN', 'ACTIVE'),
(2, 'Nguyen Van Chu San', 'owner@sanbong.vn', '0900000002', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(3, 'Tran Van Khach', 'khach@sanbong.vn', '0900000003', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(4, 'Le Thi Doi Truong', 'doitruong@sanbong.vn', '0900000004', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE');

-- 6 san da duyet (moi loai 5/7/11 co 2 san) + 1 san cho duyet de demo Admin duyet
INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status) VALUES
(1, 2, 'San Bong Cau Giay 1', 5, 'Co nhan tao', 'So 1 Cau Giay', 'Cau Giay', 'Ha Noi', 'San 5 co nhan tao moi, den LED sang, co bai xe rong.', 'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=800&q=80', 300000, 500000, 'APPROVED', 'ACTIVE'),
(2, 2, 'San Bong My Dinh 5', 5, 'Co nhan tao', 'Duong Tan My', 'Nam Tu Liem', 'Ha Noi', 'San 5 gan san van dong My Dinh, gia tot gio thap diem.', 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=800&q=80', 250000, 450000, 'APPROVED', 'ACTIVE'),
(3, 2, 'San Bong Dinh Cong 7', 7, 'Co nhan tao', 'So 99 Dinh Cong', 'Hoang Mai', 'Ha Noi', 'San 7 rong, co phong thay do va nuoc uong.', 'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80', 500000, 800000, 'APPROVED', 'ACTIVE'),
(4, 2, 'San Bong Thao Dien 7', 7, 'Co nhan tao', 'Duong Quoc Huong', 'Thu Duc', 'Ho Chi Minh', 'San 7 khu Thao Dien, mat co dep, den chuan thi dau.', 'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80', 550000, 850000, 'APPROVED', 'ACTIVE'),
(5, 2, 'San Bong Phu Tho 11', 11, 'Co nhan tao', 'Duong Ly Thuong Kiet', 'Quan 11', 'Ho Chi Minh', 'San 11 tieu chuan, phu hop da giai phong trao.', 'https://images.unsplash.com/photo-1489944440615-453fc2b6a9a9?w=800&q=80', 1200000, 1800000, 'APPROVED', 'ACTIVE'),
(6, 2, 'San Bong Hoa Xuan 11', 11, 'Co nhan tao', 'Khu Hoa Xuan', 'Cam Le', 'Da Nang', 'San 11 moi xay, khong gian thoang, gia uu dai.', 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80', 1000000, 1500000, 'APPROVED', 'ACTIVE'),
(7, 2, 'San Bong Tam Trinh 5 (cho duyet)', 5, 'Co nhan tao', 'Duong Tam Trinh', 'Hoang Mai', 'Ha Noi', 'San moi dang, cho Admin duyet de demo luong duyet san.', '', 200000, 350000, 'PENDING', 'ACTIVE');

-- Lich dat mau: mot lich da xac nhan de trang chi tiet co du lieu
INSERT INTO bookings(id, booking_code, user_id, field_id, booking_date, start_time, end_time, total_price, status, note) VALUES
(1, 'SAN1001', 3, 1, CURDATE(), '18:00:00', '19:30:00', 750000, 'CONFIRMED', 'FC Anh Em, 10 nguoi');

INSERT INTO payments(booking_id, amount, method, status, transaction_id, paid_at) VALUES
(1, 750000, 'MOCK', 'PAID', 'MOCKSEED001', NOW());
