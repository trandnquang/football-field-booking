-- ============================================================
-- Kèo Sân — Dữ liệu mẫu toàn quốc (34 tỉnh/thành Việt Nam)
-- Tương thích Schema v4 | Khớp dữ liệu vietnam_cities_wards.json
-- Tối ưu cho Render Free & TiDB Cloud Serverless Free
--
-- Tài khoản demo (mật khẩu BCrypt):
--   Admin     : admin@sanbong.vn     / Admin@123
--   Chủ sân 1 : owner@sanbong.vn     / Owner@123
--   Chủ sân 2 : chusan.mn@sanbong.vn / Owner@123
--   Chủ sân 3 : chusan.mt@sanbong.vn / Owner@123
--   Chủ sân 4 : chusan.mb@sanbong.vn / Owner@123
--   Người chơi: khach@sanbong.vn     / Khach@123
--   Đội trưởng: doitruong@sanbong.vn / Khach@123
-- ============================================================
SET NAMES utf8mb4;
USE football_booking;

-- 1. Người dùng (Admin, Chủ sân các miền, Người chơi & Đội trưởng)
INSERT INTO users(id, full_name, email, phone, password_hash, role, status) VALUES
(1, 'Quản Trị Viên', 'admin@sanbong.vn', '0900000001', '$2a$10$1vpzEryQXUwQBMUZvggOoemHSO4wS/wk9ARW9R3/kO/hSO1YClmwe', 'ADMIN', 'ACTIVE'),
(2, 'Nguyễn Văn Chủ Sân', 'owner@sanbong.vn', '0900000002', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(3, 'Trần Văn Khách', 'khach@sanbong.vn', '0900000003', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(4, 'Lê Thị Đội Trưởng', 'doitruong@sanbong.vn', '0900000004', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(5, 'Phạm Hoàng Nam (Chủ Sân Miền Nam)', 'chusan.mn@sanbong.vn', '0903112233', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(6, 'Trần Quốc Bảo (Chủ Sân Miền Trung)', 'chusan.mt@sanbong.vn', '0905445566', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(7, 'Đỗ Minh Tuấn (Chủ Sân Miền Bắc)', 'chusan.mb@sanbong.vn', '0912778899', '$2a$10$HNMGfL5USY8UvY9jjFBFMOtFs1vElwHjkRAizm1/C6nmhG2YKQ9dy', 'OWNER', 'ACTIVE'),
(8, 'Vũ Đức Thắng', 'thang.fc@sanbong.vn', '0987654321', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(9, 'Nguyễn Minh Khoa', 'khoa.united@sanbong.vn', '0976123456', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE'),
(10, 'Huỳnh Tấn Phát', 'phat.saigon@sanbong.vn', '0938998877', '$2a$10$G4ikAX5kH87VqNOZnoxYRezqCzMBlybhpSfwFKCmE2OnEEE.0M3Pu', 'CUSTOMER', 'ACTIVE');

-- 2. Danh sách 86 sân bóng thực tế phủ khắp 34 tỉnh/thành Việt Nam
INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status, avg_rating, review_count, latitude, longitude) VALUES
(1, 2, 'Sân Bóng Cầu Giấy 1', 5, 'Cỏ nhân tạo', 'Số 1 Cầu Giấy', 'Cầu Giấy', 'Hà Nội', 'Sân 5 cỏ nhân tạo mới, đèn LED sáng, có bãi xe rộng.', 'https://images.unsplash.com/photo-1459865264687-595d652de67e?w=800&q=80', 300000, 500000, 'APPROVED', 'ACTIVE', 4.5, 2, 21.0362, 105.7906),
(2, 2, 'Sân Bóng Mỹ Đình 5', 5, 'Cỏ nhân tạo', 'Đường Tân Mỹ', 'Từ Liêm', 'Hà Nội', 'Sân 5 gần sân vận động Mỹ Đình, giá tốt giờ thấp điểm.', 'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=800&q=80', 250000, 450000, 'APPROVED', 'ACTIVE', 4.0, 1, 21.0208, 105.7647),
(3, 2, 'Sân Bóng Định Công 7', 7, 'Cỏ nhân tạo', 'Số 99 Định Công', 'Hoàng Mai', 'Hà Nội', 'Sân 7 rộng, có phòng thay đồ và nước uống.', 'https://images.unsplash.com/photo-1522778119026-d647f0596c20?w=800&q=80', 500000, 800000, 'APPROVED', 'ACTIVE', 5.0, 1, 20.9806, 105.8378),
(4, 2, 'Sân Bóng Thảo Điền 7', 7, 'Cỏ nhân tạo', 'Đường Quốc Hương', 'Thủ Đức', 'Hồ Chí Minh', 'Sân 7 khu Thảo Điền, mặt cỏ đẹp, đèn chuẩn thi đấu.', 'https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80', 550000, 850000, 'APPROVED', 'ACTIVE', 5.0, 1, 10.8032, 106.7333),
(5, 2, 'Sân Bóng Phú Thọ 11', 11, 'Cỏ nhân tạo', 'Đường Lý Thường Kiệt', 'Phú Thọ', 'Hồ Chí Minh', 'Sân 11 tiêu chuẩn, phù hợp đá giải phong trào.', 'https://images.unsplash.com/photo-1489944440615-453fc2b6a9a9?w=800&q=80', 1200000, 1800000, 'APPROVED', 'ACTIVE', 5.0, 1, 10.7644, 106.6580),
(6, 2, 'Sân Bóng Hòa Xuân 11', 11, 'Cỏ nhân tạo', 'Khu Hòa Xuân', 'Cẩm Lệ', 'Đà Nẵng', 'Sân 11 mới xây, không gian thoáng, giá ưu đãi.', 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80', 1000000, 1500000, 'APPROVED', 'ACTIVE', 5.0, 1, 16.0135, 108.2255),
(7, 2, 'Sân Bóng Tam Trinh 5 (chờ duyệt)', 5, 'Cỏ nhân tạo', 'Đường Tam Trinh', 'Hoàng Mai', 'Hà Nội', 'Sân mới đăng, chờ Admin duyệt để demo luồng duyệt sân.', '', 200000, 350000, 'PENDING', 'ACTIVE', 0.0, 0, 20.9765, 105.8592),
(8, 7, 'Sân Bóng Thành Phát', 7, 'Cỏ nhân tạo', 'Số 2 Hoàng Minh Giám, Trung Hòa', 'Cầu Giấy', 'Hà Nội', 'Cụm sân 7 nổi tiếng giới phủi Hà Nội, cỏ FIFA Quality, dàn đèn chống chói.', '', 550000, 850000, 'APPROVED', 'ACTIVE', 5.0, 1, 21.0068, 105.8002),
(9, 7, 'Sân Bóng Đại Học Thủy Lợi', 11, 'Cỏ nhân tạo', '175 Tây Sơn, Trung Liệt', 'Đống Đa', 'Hà Nội', 'Sân 11 và sân 7 trung tâm quận Đống Đa, thuận tiện di chuyển, bãi gửi xe ô tô.', '', 1100000, 1650000, 'APPROVED', 'ACTIVE', 5.0, 1, 21.0074, 105.8248),
(10, 7, 'Sân Bóng VSA 1 Lê Trọng Tấn', 7, 'Cỏ nhân tạo', 'Số 5 Lê Trọng Tấn, Khương Mai', 'Thanh Xuân', 'Hà Nội', 'Mặt cỏ êm, thoát nước nhanh khi trời mưa, có căng tin phục vụ đồ ăn nhẹ.', '', 500000, 800000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.9985, 105.8294),
(11, 7, 'Sân Bóng Bộ Công An Nguyễn Xiển', 7, 'Cỏ nhân tạo', '300 Nguyễn Xiển, Tân Triều', 'Thanh Trì', 'Hà Nội', 'Tổ hợp nhiều sân 7 liền kề, thường xuyên tổ chức các giải đấu doanh nghiệp.', '', 480000, 780000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.9834, 105.8112),
(12, 5, 'Sân Bóng Chảo Lửa', 5, 'Cỏ nhân tạo', '30 Phan Thúc Duyện, Phường 4', 'Tân Bình', 'Hồ Chí Minh', 'Sân bóng phong trào lâu đời gần sân bay Tân Sơn Nhất, không khí sôi động.', '', 320000, 520000, 'APPROVED', 'ACTIVE', 5.0, 1, 10.8038, 106.6621),
(13, 5, 'Sân Bóng K34 Bạch Đằng', 7, 'Cỏ nhân tạo', 'A75/6B/52 Bạch Đằng, Phường 2', 'Tân Bình', 'Hồ Chí Minh', 'Sân 7 cỏ đẹp, lưới chắn cao, có khu vực ngồi nghỉ thoáng mát cho cổ động viên.', '', 550000, 850000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.8124, 106.6685),
(14, 5, 'Sân Bóng Tiểu Ngư', 5, 'Cỏ nhân tạo', '780/14E Bình Quới, Phường 27', 'Bình Thạnh', 'Hồ Chí Minh', 'Sân bóng ven sông bán đảo Thanh Đa thoáng mát, phù hợp đá giao lưu cuối tuần.', '', 280000, 460000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.8256, 106.7278),
(15, 5, 'Trung Tâm Sân Bóng Lam Sơn', 5, 'Cỏ nhân tạo', '320/1 Trần Bình Trọng, Phường 4', 'Chợ Quán', 'Hồ Chí Minh', 'Vị trí trung tâm Quận 5, dễ tìm, mặt cỏ bảo dưỡng định kỳ hàng tháng.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.7589, 106.6814),
(16, 5, 'Sân Bóng Gò Mây Arena', 7, 'Cỏ nhân tạo', '330/8/19A Quốc lộ 1A, Bình Hưng Hòa B', 'Bình Tân', 'Hồ Chí Minh', 'Cụm sân hiện đại khu Tây Sài Gòn, bãi xe rộng rãi, hệ thống chiếu sáng chuẩn.', '', 450000, 720000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.8169, 106.5974),
(17, 6, 'Sân Bóng Tuyên Sơn', 7, 'Cỏ nhân tạo', 'Đường 2 Tháng 9, Hòa Cường Nam', 'Hải Châu', 'Đà Nẵng', 'Khu liên hợp thể thao Tuyên Sơn, mặt cỏ chuẩn quốc tế, sức chứa khán giả lớn.', '', 450000, 700000, 'APPROVED', 'ACTIVE', 5.0, 1, 16.0345, 108.2238),
(18, 6, 'Sân Bóng Chuyên Việt', 5, 'Cỏ nhân tạo', '98 Tiểu La, Hòa Cường Bắc', 'Hải Châu', 'Đà Nẵng', 'Sân 5 trung tâm quận Hải Châu, có cho thuê giày, áo bib và căn tin đầy đủ.', '', 250000, 420000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.0432, 108.2185),
(19, 6, 'Sân Bóng Trưng Vương', 5, 'Cỏ nhân tạo', '403 Trưng Nữ Vương, Hòa Thuận Nam', 'Hải Châu', 'Đà Nẵng', 'Sân bóng uy tín tại Đà Nẵng, cỏ êm, thoát nước tốt, đặt sân nhanh chóng.', '', 250000, 400000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.0512, 108.2156),
(20, 6, 'Sân Bóng Khoa GDTC Đại Học Huế', 7, 'Cỏ nhân tạo', '52 Hồ Đắc Di, Phường An Cựu', 'Thuận Hoá', 'Huế', 'Cụm sân cỏ nhân tạo rộng đẹp khu vực An Cựu, được sinh viên và các đội phủi Huế yêu thích.', '', 350000, 550000, 'APPROVED', 'ACTIVE', 5.0, 1, 16.4498, 107.6034),
(21, 6, 'Sân Bóng Nhân Tạo Uyên Phương', 5, 'Cỏ nhân tạo', '150 Nguyễn Trãi, Phường Tây Lộc', 'Phú Xuân', 'Huế', 'Sân bóng khu vực Thành Nội Huế, mặt cỏ dày, đèn LED sáng rõ vào buổi tối.', '', 220000, 360000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.4754, 107.5762),
(22, 6, 'Sân Cỏ Nhân Tạo Lâm Hoằng', 5, 'Cỏ nhân tạo', '57 Lâm Hoằng, Phường Vỹ Dạ', 'Thuận Hoá', 'Huế', 'Không gian thoáng đãng bên bờ sông Hương, bãi đỗ xe rộng, chủ sân thân thiện.', '', 220000, 350000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.4689, 107.6115),
(23, 6, 'Sân Bóng An Cựu City', 7, 'Cỏ nhân tạo', 'Khu đô thị An Cựu City, Phường An Đông', 'Thuận Hoá', 'Huế', 'Sân 7 nằm trong khu đô thị hiện đại, hạ tầng sạch đẹp, có khu vực nghỉ ngơi.', '', 380000, 580000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.4461, 107.6128),
(24, 7, 'Sân Bóng Lạch Tray Mini', 7, 'Cỏ nhân tạo', '15 Lạch Tray, Phường Lạch Tray', 'Ngô Quyền', 'Hải Phòng', 'Sân cỏ nhân tạo cạnh SVĐ Lạch Tray, mặt cỏ chất lượng cao, giao thông thuận tiện.', '', 400000, 650000, 'APPROVED', 'ACTIVE', 5.0, 1, 20.8482, 106.6889),
(25, 7, 'Sân Bóng Đằng Lâm', 5, 'Cỏ nhân tạo', 'Đường Ngô Gia Tự, Phường Đằng Lâm', 'Hải An', 'Hải Phòng', 'Cụm 4 sân 5 liền kề tại quận Hải An, hệ thống thoát nước tốt, giá hợp lý.', '', 250000, 420000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.8351, 106.7124);

INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status, avg_rating, review_count, latitude, longitude) VALUES
(26, 5, 'Sân Bóng Đại Học Cần Thơ', 7, 'Cỏ nhân tạo', 'Khu II, Đường 3/2, Phường Xuân Khánh', 'Ninh Kiều', 'Cần Thơ', 'Sân bóng trung tâm quận Ninh Kiều, không gian rộng rãi, phục vụ sinh viên và phong trào.', '', 350000, 550000, 'APPROVED', 'ACTIVE', 5.0, 1, 10.0309, 105.7689),
(27, 5, 'Sân Bóng Cồn Khương', 5, 'Cỏ nhân tạo', 'Khu biệt thự Cồn Khương, Phường Cái Khế', 'Ninh Kiều', 'Cần Thơ', 'Sân cỏ nhân tạo mới nâng cấp, có mái che khu vực chờ và bãi giữ xe an toàn.', '', 220000, 380000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.0542, 105.7845),
(28, 7, 'Sân Bóng Cột 3 Hạ Long', 7, 'Cỏ nhân tạo', 'Đường Nguyễn Văn Cừ, Phường Hồng Hải', 'Hạ Long', 'Quảng Ninh', 'Sân 7 trung tâm TP. Hạ Long, view thoáng, mặt cỏ đạt chuẩn thi đấu phong trào.', '', 420000, 680000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.9518, 107.1124),
(29, 7, 'Sân Bóng Cẩm Phả Sport', 5, 'Cỏ nhân tạo', 'Đường Trần Phú, Phường Cẩm Trung', 'Cẩm Phả', 'Quảng Ninh', 'Sân bóng đá mini khu vực Cẩm Phả, đèn chiếu sáng ban đêm cực nét.', '', 240000, 400000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.0112, 107.2745),
(30, 7, 'Sân Bóng Từ Sơn Arena', 7, 'Cỏ nhân tạo', 'Đường Lý Thánh Tông, Phường Đồng Nguyên', 'Từ Sơn', 'Bắc Ninh', 'Sân 7 chất lượng cao tại Từ Sơn, thường xuyên diễn ra các giải phủi Bắc Ninh.', '', 400000, 620000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.1185, 105.9584),
(31, 7, 'Sân Bóng Suối Hoa', 5, 'Cỏ nhân tạo', 'Đường Lê Văn Thịnh, Phường Suối Hoa', 'Kinh Bắc', 'Bắc Ninh', 'Sân 5 trung tâm TP. Bắc Ninh, mặt cỏ êm, có dịch vụ nước uống và thuê áo tập.', '', 230000, 380000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.1834, 106.0692),
(32, 7, 'Sân Bóng Ngô Quyền Bắc Giang', 7, 'Cỏ nhân tạo', 'Đường Hùng Vương, Phường Ngô Quyền', 'Bắc Giang', 'Bắc Ninh', 'Sân cỏ nhân tạo lớn nhất khu vực trung tâm TP. Bắc Giang.', '', 360000, 560000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.2731, 106.1946),
(33, 7, 'Sân Bóng Đại Học Thái Nguyên', 7, 'Cỏ nhân tạo', 'Đường Z115, Phường Tân Thịnh', 'Quyết Thắng', 'Thái Nguyên', 'Cụm sân bóng khu vực đại học Thái Nguyên, giá ưu đãi cho học sinh sinh viên.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.5852, 105.8064),
(34, 7, 'Sân Bóng Sông Cầu Bắc Kạn', 5, 'Cỏ nhân tạo', 'Tổ 8, Phường Sông Cầu', 'Bắc Kạn', 'Thái Nguyên', 'Sân bóng mini cỏ nhân tạo trung tâm TP. Bắc Kạn, mặt sân bằng phẳng, sạch sẽ.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 22.1471, 105.8348),
(35, 7, 'Sân Bóng Việt Trì Arena', 7, 'Cỏ nhân tạo', 'Đường Hùng Vương, Phường Gia Cẩm', 'Việt Trì', 'Phú Thọ', 'Gần khu liên hợp thể thao Việt Trì, cỏ nhân tạo thế hệ mới, bãi xe rộng.', '', 350000, 550000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.3228, 105.4019),
(36, 7, 'Sân Bóng Vĩnh Yên Sport', 7, 'Cỏ nhân tạo', 'Đường Mê Linh, Phường Liên Bảo', 'Vĩnh Yên', 'Phú Thọ', 'Sân bóng đá phong trào uy tín tại Vĩnh Yên, đèn LED hiện đại.', '', 360000, 560000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.3089, 105.6048),
(37, 7, 'Sân Bóng Hòa Bình Center', 5, 'Cỏ nhân tạo', 'Đường Cù Chính Lan, Phường Phương Lâm', 'Hoà Bình', 'Phú Thọ', 'Sân 5 trung tâm TP. Hòa Bình, gần bờ sông Đà, không khí mát mẻ.', '', 210000, 340000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.8174, 105.3376),
(38, 7, 'Sân Bóng Phố Nối Hưng Yên', 7, 'Cỏ nhân tạo', 'Đường Nguyễn Văn Linh, Phường Bần Yên Nhân', 'Mỹ Hào', 'Hưng Yên', 'Phục vụ anh em công nhân viên khu công nghiệp Phố Nối và sinh viên SPKT Hưng Yên.', '', 360000, 560000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.9352, 106.0584),
(39, 7, 'Sân Bóng Mai Ngân Kinh Môn', 5, 'Cỏ nhân tạo', '22 Duy Tân, Phường An Lưu', 'Kinh Môn', 'Hải Phòng', 'Sân cỏ nhân tạo chất lượng cao tại Hải Dương, có căn tin và chỗ để xe miễn phí.', '', 220000, 360000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.9912, 106.5518),
(40, 7, 'Sân Bóng Kỳ Bá Thái Bình', 7, 'Cỏ nhân tạo', 'Đường Lý Bôn, Phường Kỳ Bá', 'Thái Bình', 'Hưng Yên', 'Sân 7 trung tâm TP. Thái Bình, cỏ dày êm chân, tổ chức giải phủi thường xuyên.', '', 340000, 520000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.4463, 106.3422),
(41, 7, 'Sân Bóng Vị Xuyên Nam Định', 7, 'Cỏ nhân tạo', 'Đường Vị Xuyên, Phường Vị Xuyên', 'Nam Định', 'Ninh Bình', 'Sân bóng đá phong trào gần SVĐ Thiên Trường, tinh thần bóng đá cuồng nhiệt.', '', 350000, 540000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.4342, 106.1785),
(42, 7, 'Sân Bóng Phủ Lý Hà Nam', 5, 'Cỏ nhân tạo', 'Đường Biên Hòa, Phường Minh Khai', 'Phủ Lý', 'Ninh Bình', 'Sân 5 trung tâm TP. Phủ Lý, mặt cỏ mới thay, đèn chiếu sáng tiêu chuẩn.', '', 210000, 350000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.5411, 105.9138),
(43, 7, 'Sân Bóng Tràng An Ninh Bình', 7, 'Cỏ nhân tạo', 'Đường Trần Hưng Đạo, Phường Đông Thành', 'Hoa Lư', 'Ninh Bình', 'Sân 7 đẹp tại trung tâm TP. Ninh Bình, thuận tiện giao lưu các đội bóng địa phương.', '', 340000, 520000, 'APPROVED', 'ACTIVE', 0.0, 0, 20.2541, 105.9752),
(44, 7, 'Sân Bóng Đông Kinh Lạng Sơn', 5, 'Cỏ nhân tạo', 'Đường Bà Triệu, Phường Đông Kinh', 'Đông Kinh', 'Lạng Sơn', 'Sân cỏ nhân tạo khu vực trung tâm TP. Lạng Sơn, mặt sân thoát nước nhanh.', '', 220000, 360000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.8478, 106.7582),
(45, 7, 'Sân Bóng Sông Hiến Cao Bằng', 5, 'Cỏ nhân tạo', 'Tổ 12, Phường Sông Hiến', 'Thục Phán', 'Cao Bằng', 'Sân bóng đá mini cỏ nhân tạo đẹp nhất TP. Cao Bằng, có bãi gửi xe rộng.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 22.6657, 106.2578),
(46, 7, 'Sân Bóng Minh Khai Hà Giang', 5, 'Cỏ nhân tạo', 'Đường Nguyễn Trãi, Phường Minh Khai', 'Hà Giang 2', 'Tuyên Quang', 'Sân bóng đá phong trào tại TP. Hà Giang, phục vụ giao lưu thể thao hàng ngày.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 22.8233, 104.9836),
(47, 7, 'Sân Bóng Tân Quang Tuyên Quang', 7, 'Cỏ nhân tạo', 'Đường Bình Thuận, Phường Tân Quang', 'Minh Xuân', 'Tuyên Quang', 'Sân 7 cỏ nhân tạo trung tâm TP. Tuyên Quang, mặt sân phẳng, đèn sáng.', '', 300000, 480000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.8236, 105.2142),
(48, 7, 'Sân Bóng Kim Tân Lào Cai', 7, 'Cỏ nhân tạo', 'Đường Hoàng Liên, Phường Kim Tân', 'Lào Cai', 'Lào Cai', 'Sân bóng đá cỏ nhân tạo trung tâm TP. Lào Cai, có khu vực nghỉ ngơi và giải khát.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 22.4856, 103.9707),
(49, 7, 'Sân Bóng Đồng Tâm Yên Bái', 5, 'Cỏ nhân tạo', 'Đường Điện Biên, Phường Đồng Tâm', 'Yên Bái', 'Lào Cai', 'Sân 5 cỏ nhân tạo khu vực trung tâm TP. Yên Bái, giá thuê hợp lý.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.7229, 104.9113),
(50, 7, 'Sân Bóng Chiềng Lề Sơn La', 5, 'Cỏ nhân tạo', 'Đường Tô Hiệu, Phường Chiềng Lề', 'Tô Hiệu', 'Sơn La', 'Sân bóng đá mini cỏ nhân tạo tại TP. Sơn La, mặt cỏ mềm, ít trơn trượt.', '', 200000, 330000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.3272, 103.9141);

INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status, avg_rating, review_count, latitude, longitude) VALUES
(51, 7, 'Sân Bóng Mường Thanh Điện Biên', 5, 'Cỏ nhân tạo', 'Đường Võ Nguyên Giáp, Phường Mường Thanh', 'Điện Biên Phủ', 'Điện Biên', 'Sân bóng mini trung tâm TP. Điện Biên Phủ, vị trí thuận lợi gần quảng trường.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 21.3860, 103.0230),
(52, 7, 'Sân Bóng Đoàn Kết Lai Châu', 5, 'Cỏ nhân tạo', 'Đường Trần Hưng Đạo, Phường Đoàn Kết', 'Đoàn Kết', 'Lai Châu', 'Sân cỏ nhân tạo tiêu chuẩn tại TP. Lai Châu, hệ thống đèn LED chiếu sáng tốt.', '', 190000, 300000, 'APPROVED', 'ACTIVE', 0.0, 0, 22.3964, 103.4582),
(53, 6, 'Sân Bóng Việt Hùng Đông Hương', 7, 'Cỏ nhân tạo', '26 Nguyễn Duy Hiệu, Phường Đông Hương', 'Hạc Thành', 'Thanh Hoá', 'Cụm sân bóng cỏ nhân tạo hiện đại bậc nhất TP. Thanh Hóa, bãi đậu xe ô tô rộng.', '', 360000, 560000, 'APPROVED', 'ACTIVE', 5.0, 1, 19.8075, 105.7924),
(54, 6, 'Sân Bóng Hưng Phúc TP Vinh', 7, 'Cỏ nhân tạo', 'Đường Nguyễn Văn Cừ, Phường Hưng Phúc', 'Trường Vinh', 'Nghệ An', 'Sân bóng phong trào nổi tiếng thành Vinh, mặt cỏ đẹp, cộng đồng đá phủi đông đảo.', '', 360000, 560000, 'APPROVED', 'ACTIVE', 5.0, 1, 18.6796, 105.6813),
(55, 6, 'Sân Bóng Thành Sen Hà Tĩnh', 5, 'Cỏ nhân tạo', 'Đường Phan Đình Phùng, Phường Nam Hà', 'Thành Sen', 'Hà Tĩnh', 'Sân bóng đá mini trung tâm TP. Hà Tĩnh, mặt cỏ êm, có dịch vụ nước giải khát.', '', 210000, 340000, 'APPROVED', 'ACTIVE', 0.0, 0, 18.3428, 105.9057),
(56, 6, 'Sân Bóng Đồng Hới Arena', 7, 'Cỏ nhân tạo', 'Đường Hữu Nghị, Phường Nam Lý', 'Đồng Hới', 'Quảng Trị', 'Sân 7 cỏ nhân tạo gần trung tâm TP. Đồng Hới, không gian thoáng đãng.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 17.4756, 106.6024),
(57, 6, 'Dan Sport Center Đông Hà', 7, 'Cỏ nhân tạo', '258 Hùng Vương, Phường Đông Lương', 'Đông Hà', 'Quảng Trị', 'Trung tâm thể thao bóng đá cỏ nhân tạo uy tín tại TP. Đông Hà, Quảng Trị.', '', 300000, 480000, 'APPROVED', 'ACTIVE', 0.0, 0, 16.8042, 107.1085),
(58, 6, 'Sân Bóng Tam Kỳ Sport', 7, 'Cỏ nhân tạo', 'Đường Hùng Vương, Phường An Mỹ', 'Tam Kỳ', 'Đà Nẵng', 'Sân 7 cỏ nhân tạo trung tâm TP. Tam Kỳ, mặt sân bằng phẳng, thoát nước tốt.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 15.5648, 108.4812),
(59, 6, 'Sân Bóng Sông Trà Quảng Ngãi', 5, 'Cỏ nhân tạo', 'Đường Trường Chinh, Phường Chánh Lộ', 'Cẩm Thành', 'Quảng Ngãi', 'Sân 5 cỏ nhân tạo trung tâm TP. Quảng Ngãi, giá thuê sinh viên, đèn sáng.', '', 210000, 340000, 'APPROVED', 'ACTIVE', 0.0, 0, 15.1205, 108.7923),
(60, 6, 'Sân Bóng Quy Nhơn Sea', 7, 'Cỏ nhân tạo', 'Đường Nguyễn Tất Thành, Phường Lý Thường Kiệt', 'Quy Nhơn', 'Gia Lai', 'Sân bóng gần biển Quy Nhơn lộng gió, mặt cỏ đẹp, thường xuyên tổ chức giải đấu.', '', 350000, 550000, 'APPROVED', 'ACTIVE', 0.0, 0, 13.7745, 109.2238),
(61, 6, 'Sân Bóng Tuy Hòa Central', 5, 'Cỏ nhân tạo', 'Đường Hùng Vương, Phường 7', 'Tuy Hoà', 'Đắk Lắk', 'Sân bóng đá mini cỏ nhân tạo tại TP. Tuy Hòa, sạch sẽ, phục vụ nhiệt tình.', '', 200000, 330000, 'APPROVED', 'ACTIVE', 0.0, 0, 13.0955, 109.3209),
(62, 6, 'Sân Bóng Cầu Dứa Nha Trang', 7, 'Cỏ nhân tạo', 'Đường 23 Tháng 10, Xã Vĩnh Hiệp', 'Nha Trang', 'Khánh Hoà', 'Cụm sân bóng nổi tiếng tại Nha Trang, mặt cỏ đạt chuẩn, bãi xe rộng rãi.', '', 380000, 600000, 'APPROVED', 'ACTIVE', 0.0, 0, 12.2485, 109.1642),
(63, 6, 'Sân Bóng Phan Rang Sport', 5, 'Cỏ nhân tạo', 'Đường 16 Tháng 4, Phường Mỹ Hải', 'Phan Rang', 'Khánh Hoà', 'Sân bóng đá cỏ nhân tạo trung tâm Phan Rang, mặt sân êm, đèn LED tiết kiệm điện.', '', 210000, 340000, 'APPROVED', 'ACTIVE', 0.0, 0, 11.5648, 109.0082),
(64, 6, 'Sân Bóng Phan Thiết Arena', 7, 'Cỏ nhân tạo', 'Đường Tôn Đức Thắng, Phường Phú Thủy', 'Phan Thiết', 'Lâm Đồng', 'Sân 7 trung tâm TP. Phan Thiết, không gian thoáng, có căng tin phục vụ.', '', 340000, 520000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.9332, 108.1145),
(65, 6, 'Sân Bóng Thắng Lợi Kon Tum', 5, 'Cỏ nhân tạo', 'Đường Phan Đình Phùng, Phường Thắng Lợi', 'Kon Tum', 'Quảng Ngãi', 'Sân 5 cỏ nhân tạo trung tâm TP. Kon Tum, mặt cỏ tốt, phù hợp giao lưu chiều tối.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 14.3497, 108.0005),
(66, 6, 'Sân Bóng Phố Núi Pleiku', 7, 'Cỏ nhân tạo', 'Đường Trường Chinh, Phường Trà Bá', 'Pleiku', 'Gia Lai', 'Sân bóng phong trào nổi bật tại Pleiku, mặt cỏ êm, thời tiết mát mẻ quanh năm.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 13.9718, 108.0145),
(67, 6, 'Sân Bóng Lập Nguyễn Buôn Ma Thuột', 7, 'Cỏ nhân tạo', '128/7 Giải Phóng, Phường Tân Lợi', 'Buôn Ma Thuột', 'Đắk Lắk', 'Cụm sân cỏ nhân tạo chất lượng cao tại Buôn Ma Thuột, hệ thống thoát nước tốt.', '', 340000, 520000, 'APPROVED', 'ACTIVE', 5.0, 1, 12.6912, 108.0564),
(68, 6, 'Sân Bóng Gia Nghĩa Sport', 5, 'Cỏ nhân tạo', 'Đường 23 Tháng 3, Phường Nghĩa Trung', 'Đông Gia Nghĩa', 'Lâm Đồng', 'Sân bóng mini cỏ nhân tạo trung tâm TP. Gia Nghĩa, sạch sẽ, giá bình dân.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 12.0034, 107.6875),
(69, 6, 'Sân Bóng Yersin Đà Lạt', 7, 'Cỏ nhân tạo', 'Đường Yersin, Phường 10', 'Xuân Hương - Đà Lạt', 'Lâm Đồng', 'Sân bóng giữa lòng thành phố sương mù Đà Lạt, cỏ dày, trải nghiệm thi đấu tuyệt vời.', '', 380000, 580000, 'APPROVED', 'ACTIVE', 0.0, 0, 11.9416, 108.4512),
(70, 5, 'Sân Bóng Mini Anh Tài', 5, 'Cỏ nhân tạo', '57/6 Tổ 22 Khu 2, Phường Phú Thọ', 'Thủ Dầu Một', 'Hồ Chí Minh', 'Cụm sân bóng đá mini nổi tiếng tại Thủ Dầu Một, Bình Dương, mặt cỏ êm.', '', 250000, 420000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.9745, 106.6682),
(71, 5, 'Sân Bóng Biên Hòa Arena', 7, 'Cỏ nhân tạo', 'Đường Đồng Khởi, Phường Tân Phong', 'Biên Hoà', 'Đồng Nai', 'Sân 7 hiện đại bậc nhất TP. Biên Hòa, đèn LED chuẩn, bãi giữ xe rộng rãi.', '', 420000, 650000, 'APPROVED', 'ACTIVE', 5.0, 1, 10.9642, 106.8456),
(72, 5, 'Sân Bóng Đồng Xoài Center', 5, 'Cỏ nhân tạo', 'Đường Phú Riềng Đỏ, Phường Tân Bình', 'Đồng Xoài', 'Đồng Nai', 'Sân bóng đá mini trung tâm TP. Đồng Xoài, phục vụ anh em đá phong trào hàng ngày.', '', 210000, 340000, 'APPROVED', 'ACTIVE', 0.0, 0, 11.5352, 106.8924),
(73, 5, 'Sân Bóng Tây Ninh Sport', 7, 'Cỏ nhân tạo', 'Đường Cách Mạng Tháng 8, Phường 3', 'Tân Ninh', 'Tây Ninh', 'Sân 7 cỏ nhân tạo trung tâm TP. Tây Ninh, mặt sân phẳng, lưới chắn an toàn.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 11.3145, 106.0982),
(74, 5, 'Sân Bóng Bãi Sau Vũng Tàu', 7, 'Cỏ nhân tạo', 'Đường Thùy Vân, Phường Thắng Tam', 'Vũng Tàu', 'Hồ Chí Minh', 'Sân bóng gần biển Vũng Tàu thoáng mát, mặt cỏ mới, rất đông đội đặt cuối tuần.', '', 400000, 620000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.3385, 107.0892),
(75, 5, 'Sân Bóng Việt Hóa Tân An', 5, 'Cỏ nhân tạo', '203/23D Quốc Lộ 62, Phường 6', 'Tân An', 'Tây Ninh', 'Sân bóng đá mini cỏ nhân tạo uy tín tại TP. Tân An, Long An, bãi xe rộng.', '', 220000, 360000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.5356, 106.4042);

INSERT INTO fields(id, owner_id, name, size, surface, address, district, city, description, image_url, price_normal, price_peak, approval_status, status, avg_rating, review_count, latitude, longitude) VALUES
(76, 5, 'Sân Bóng Cửu Long Mỹ Tho', 7, 'Cỏ nhân tạo', 'Đường Trần Thị Thơm, Xã Tân Mỹ Chánh', 'Mỹ Tho', 'Đồng Tháp', 'Sân 7 cỏ nhân tạo đẹp tại Mỹ Tho, Tiền Giang, có căng tin và cho thuê dụng cụ.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.3642, 106.3845),
(77, 5, 'Sân Bóng Đồng Khởi Bến Tre', 5, 'Cỏ nhân tạo', 'Đại lộ Đồng Khởi, Phường Phú Khương', 'Bến Tre', 'Vĩnh Long', 'Sân bóng đá mini trung tâm TP. Bến Tre, mặt cỏ mới, không gian xanh mát.', '', 200000, 330000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.2434, 106.3756),
(78, 5, 'Sân Bóng Trà Vinh Arena', 5, 'Cỏ nhân tạo', 'Đường Nguyễn Đáng, Phường 7', 'Trà Vinh', 'Vĩnh Long', 'Sân 5 cỏ nhân tạo chất lượng tại TP. Trà Vinh, đèn sáng, phục vụ nhiệt tình.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.9347, 106.3452),
(79, 5, 'Sân Bóng Vĩnh Long Center', 7, 'Cỏ nhân tạo', 'Đường Phạm Hùng, Phường 9', 'Long Châu', 'Vĩnh Long', 'Sân 7 trung tâm TP. Vĩnh Long, mặt sân êm ái, thường xuyên có kèo giao hữu.', '', 310000, 480000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.2537, 105.9722),
(80, 5, 'Sân Bóng Cao Lãnh Sport', 7, 'Cỏ nhân tạo', 'Đường Phạm Hữu Lầu, Phường 4', 'Cao Lãnh', 'Đồng Tháp', 'Sân cỏ nhân tạo gần SVĐ Cao Lãnh, mặt cỏ dày, giá thuê hợp lý.', '', 300000, 480000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.4592, 105.6324),
(81, 5, 'Sân Bóng Long Xuyên Arena', 7, 'Cỏ nhân tạo', 'Đường Hà Hoàng Hổ, Phường Mỹ Xuyên', 'Long Xuyên', 'An Giang', 'Cụm sân bóng đá phong trào lớn nhất TP. Long Xuyên, An Giang.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 10.3756, 105.4324),
(82, 5, 'Sân Bóng Phú Gia Rạch Giá', 7, 'Cỏ nhân tạo', 'Khu đô thị Phú Cường, Phường An Hòa', 'Rạch Giá', 'An Giang', 'Sân bóng đá cỏ nhân tạo hiện đại bậc nhất Rạch Giá, Kiên Giang, mặt cỏ chuẩn.', '', 340000, 540000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.9854, 105.0962),
(83, 5, 'Sân Bóng Vị Thanh Hậu Giang', 5, 'Cỏ nhân tạo', 'Đường Trần Hưng Đạo, Phường 5', 'Vị Thanh', 'Cần Thơ', 'Sân 5 cỏ nhân tạo trung tâm TP. Vị Thanh, sạch sẽ, thoát nước tốt.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.7845, 105.4702),
(84, 5, 'Sân Bóng Sóc Trăng Sport', 5, 'Cỏ nhân tạo', 'Đường Lê Duẩn, Phường 3', 'Sóc Trăng', 'Cần Thơ', 'Sân bóng mini cỏ nhân tạo tại TP. Sóc Trăng, có bãi đỗ xe và nước uống.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.6025, 105.9739),
(85, 5, 'Sân Bóng Bạc Liêu Center', 5, 'Cỏ nhân tạo', 'Đường Trần Phú, Phường 7', 'Bạc Liêu', 'Cà Mau', 'Sân 5 cỏ nhân tạo trung tâm TP. Bạc Liêu, đèn LED sáng đều các góc sân.', '', 200000, 320000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.2940, 105.7216),
(86, 5, 'Sân Bóng Đất Mũi Cà Mau', 7, 'Cỏ nhân tạo', 'Đường Ngô Quyền, Phường 9', 'An Xuyên', 'Cà Mau', 'Sân 7 cỏ nhân tạo chất lượng cao tại TP. Cà Mau, điểm hẹn anh em đam mê bóng đá.', '', 320000, 500000, 'APPROVED', 'ACTIVE', 0.0, 0, 9.1769, 105.1524);

-- 3. Lịch đặt sân mẫu (đã hoàn thành để gắn đánh giá + sắp đá để demo)
INSERT INTO bookings(id, booking_code, user_id, field_id, booking_date, start_time, end_time, total_price, status, note) VALUES
(1,  'SAN1001', 3,  1,  CURDATE(), '18:00:00', '19:30:00', 750000,  'CONFIRMED', 'FC Anh Em, 10 người'),
(2,  'SAN1002', 3,  1,  DATE_SUB(CURDATE(), INTERVAL 7 DAY),  '19:00:00', '20:30:00', 750000,  'COMPLETED', 'Đá giao hữu tuần trước'),
(3,  'SAN1003', 4,  1,  DATE_SUB(CURDATE(), INTERVAL 5 DAY),  '17:30:00', '19:00:00', 650000,  'COMPLETED', 'Đội nữ đá tập'),
(4,  'SAN1004', 3,  2,  DATE_SUB(CURDATE(), INTERVAL 3 DAY),  '18:00:00', '19:00:00', 450000,  'COMPLETED', 'Đá thử sân mới'),
(5,  'SAN1005', 4,  3,  DATE_SUB(CURDATE(), INTERVAL 2 DAY),  '19:00:00', '20:30:00', 1200000, 'COMPLETED', 'Đá giải công ty'),
(6,  'SAN1006', 10, 4,  DATE_SUB(CURDATE(), INTERVAL 6 DAY),  '18:30:00', '20:00:00', 1275000, 'COMPLETED', 'FC Thảo Điền giao lưu'),
(7,  'SAN1007', 10, 5,  DATE_SUB(CURDATE(), INTERVAL 10 DAY), '19:00:00', '20:30:00', 2700000, 'COMPLETED', 'Giải phong trào Quận 11'),
(8,  'SAN1008', 9,  6,  DATE_SUB(CURDATE(), INTERVAL 4 DAY),  '17:30:00', '19:00:00', 2250000, 'COMPLETED', 'Giao hữu Đà Nẵng FC'),
(9,  'SAN1009', 8,  8,  DATE_SUB(CURDATE(), INTERVAL 8 DAY),  '19:00:00', '20:30:00', 1275000, 'COMPLETED', 'Kèo phủi tối thứ 4'),
(10, 'SAN1010', 8,  9,  DATE_SUB(CURDATE(), INTERVAL 9 DAY),  '18:00:00', '19:30:00', 2475000, 'COMPLETED', 'Cúp sinh viên Thủy Lợi'),
(11, 'SAN1011', 10, 12, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  '20:00:00', '21:00:00', 520000,  'COMPLETED', 'Đá tối muộn Chảo Lửa'),
(12, 'SAN1012', 9,  17, DATE_SUB(CURDATE(), INTERVAL 3 DAY),  '18:00:00', '19:30:00', 1050000, 'COMPLETED', 'Giao hữu Tuyên Sơn'),
(13, 'SAN1013', 9,  20, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  '17:30:00', '19:00:00', 825000,  'COMPLETED', 'Đội CNTT ĐHKH Huế giao lưu'),
(14, 'SAN1014', 8,  24, DATE_SUB(CURDATE(), INTERVAL 6 DAY),  '18:30:00', '20:00:00', 975000,  'COMPLETED', 'FC Đất Cảng đá tập'),
(15, 'SAN1015', 10, 26, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  '17:30:00', '19:00:00', 825000,  'COMPLETED', 'Giao hữu Tây Đô'),
(16, 'SAN1016', 8,  53, DATE_SUB(CURDATE(), INTERVAL 7 DAY),  '18:00:00', '19:30:00', 840000,  'COMPLETED', 'FC Xứ Thanh giao hữu'),
(17, 'SAN1017', 8,  54, DATE_SUB(CURDATE(), INTERVAL 6 DAY),  '18:30:00', '20:00:00', 840000,  'COMPLETED', 'FC Thành Vinh cuối tuần'),
(18, 'SAN1018', 9,  67, DATE_SUB(CURDATE(), INTERVAL 5 DAY),  '17:30:00', '19:00:00', 780000,  'COMPLETED', 'FC Ban Mê giao lưu'),
(19, 'SAN1019', 10, 71, DATE_SUB(CURDATE(), INTERVAL 4 DAY),  '19:00:00', '20:30:00', 975000,  'COMPLETED', 'FC Biên Hòa đá giải'),
(20, 'SAN1020', 3,  20, DATE_ADD(CURDATE(), INTERVAL 1 DAY),  '18:00:00', '19:30:00', 825000,  'PENDING',   'Đặt trước kèo ngày mai tại Huế');

-- 4. Thanh toán mẫu
INSERT INTO payments(booking_id, amount, method, status, transaction_id, paid_at) VALUES
(1,  750000,  'MOCK',  'PAID',   'MOCKSEED001', NOW()),
(2,  750000,  'MOCK',  'PAID',   'MOCKSEED002', NOW()),
(3,  650000,  'MOCK',  'PAID',   'MOCKSEED003', NOW()),
(4,  450000,  'MOCK',  'PAID',   'MOCKSEED004', NOW()),
(5,  1200000, 'MOCK',  'PAID',   'MOCKSEED005', NOW()),
(6,  1275000, 'SEPAY', 'PAID',   'SEPAYSEED006', NOW()),
(7,  2700000, 'SEPAY', 'PAID',   'SEPAYSEED007', NOW()),
(8,  2250000, 'MOCK',  'PAID',   'MOCKSEED008', NOW()),
(9,  1275000, 'MOCK',  'PAID',   'MOCKSEED009', NOW()),
(10, 2475000, 'SEPAY', 'PAID',   'SEPAYSEED010', NOW()),
(11, 520000,  'MOCK',  'PAID',   'MOCKSEED011', NOW()),
(12, 1050000, 'MOCK',  'PAID',   'MOCKSEED012', NOW()),
(13, 825000,  'SEPAY', 'PAID',   'SEPAYSEED013', NOW()),
(14, 975000,  'MOCK',  'PAID',   'MOCKSEED014', NOW()),
(15, 825000,  'MOCK',  'PAID',   'MOCKSEED015', NOW()),
(16, 840000,  'MOCK',  'PAID',   'MOCKSEED016', NOW()),
(17, 840000,  'MOCK',  'PAID',   'MOCKSEED017', NOW()),
(18, 780000,  'MOCK',  'PAID',   'MOCKSEED018', NOW()),
(19, 975000,  'SEPAY', 'PAID',   'SEPAYSEED019', NOW()),
(20, 825000,  'SEPAY', 'UNPAID', NULL,          NULL);

-- 5. Dịch vụ đi kèm tại các sân tiêu biểu
INSERT INTO services(id, field_id, name, price, status) VALUES
(1,  1,  'Thùng nước 24 chai', 100000, 'ACTIVE'),
(2,  1,  'Bộ bib tập 10 áo', 50000, 'ACTIVE'),
(3,  1,  'Trọng tài', 200000, 'ACTIVE'),
(4,  3,  'Thùng nước 24 chai', 100000, 'ACTIVE'),
(5,  3,  'Bóng thi đấu', 80000, 'ACTIVE'),
(6,  3,  'Quay video trận đấu', 300000, 'ACTIVE'),
(7,  4,  'Thùng nước khoáng 24 chai', 110000, 'ACTIVE'),
(8,  4,  'Thuê trọng tài bán chuyên', 250000, 'ACTIVE'),
(9,  5,  'Tổ trọng tài 3 người sân 11', 600000, 'ACTIVE'),
(10, 6,  'Nước đá + bình trà đá miễn phí bổ sung', 50000, 'ACTIVE'),
(11, 8,  'Bóng động lực chuẩn FIFA', 80000, 'ACTIVE'),
(12, 12, 'Thùng nước suối + khăn lạnh', 120000, 'ACTIVE'),
(13, 17, 'Thuê áo bib + bóng thi đấu', 90000, 'ACTIVE'),
(14, 20, 'Thùng nước 24 chai', 90000, 'ACTIVE'),
(15, 20, 'Bộ áo bib 14 cái', 50000, 'ACTIVE'),
(16, 24, 'Trọng tài bắt chính', 200000, 'ACTIVE'),
(17, 26, 'Thùng nước 24 chai', 90000, 'ACTIVE'),
(18, 71, 'Thuê bóng + áo tập', 80000, 'ACTIVE');

-- 6. Dịch vụ đã đặt kèm trong lịch
INSERT INTO booking_services(booking_id, service_id, quantity, price_snapshot) VALUES
(1, 1, 1, 100000),
(1, 2, 1, 50000),
(5, 4, 1, 100000),
(5, 6, 1, 300000),
(13, 14, 1, 90000),
(13, 15, 1, 50000);

-- 7. Đánh giá mẫu (khớp chính xác với avg_rating và review_count của bảng fields)
INSERT INTO reviews(booking_id, user_id, field_id, rating, comment, owner_reply, status) VALUES
(2, 3, 1, 5, 'Sân đẹp, cỏ mới, đèn sáng đều. Bãi xe rộng, chủ sân nhiệt tình. Sẽ quay lại!', 'Cảm ơn đội bạn nhiều, hẹn gặp lại cuối tuần này nhé!', 'VISIBLE'),
(3, 4, 1, 4, 'Sân tốt, giá giờ vàng hơi cao nhưng xứng đáng. Phòng thay đồ sạch.', NULL, 'VISIBLE'),
(4, 3, 2, 4, 'Giá mềm, sân ổn. Giờ cao điểm hơi đông người xem.', NULL, 'VISIBLE'),
(5, 4, 3, 5, 'Sân 7 rộng nhất khu vực, mặt cỏ êm. Đá giải công ty rất hợp.', 'Cảm ơn bạn đã tin tưởng sân Định Công!', 'VISIBLE'),
(6, 10, 4, 5, 'Mặt cỏ Thảo Điền cực êm, đèn sáng không bị chói mắt.', 'Cảm ơn FC Thảo Điền, chúc đội đá giải thắng lợi!', 'VISIBLE'),
(7, 10, 5, 5, 'Sân 11 Phú Thọ quá chuẩn để tổ chức giải công ty quy mô lớn.', NULL, 'VISIBLE'),
(8, 9, 6, 5, 'Không gian khu Hòa Xuân thoáng mát, sân 11 cỏ mới đá rất sướng.', NULL, 'VISIBLE'),
(9, 8, 8, 5, 'Sân Thành Phát đúng chất phủi Hà Nội, cỏ đẹp và dịch vụ nhanh gọn.', 'Hẹn gặp lại anh em tuần sau nhé!', 'VISIBLE'),
(10, 8, 9, 5, 'Sân Thủy Lợi vị trí trung tâm, dễ tập hợp anh em từ nhiều quận.', NULL, 'VISIBLE'),
(11, 10, 12, 5, 'Chảo Lửa lúc nào cũng rực lửa, đặt sân trên app rất tiện.', NULL, 'VISIBLE'),
(12, 9, 17, 5, 'Sân Tuyên Sơn rộng, đẹp, bãi giữ xe thoải mái cho cả ô tô.', NULL, 'VISIBLE'),
(13, 9, 20, 5, 'Sân Khoa GDTC ĐH Huế mặt cỏ đẹp, giá sinh viên cực kỳ hợp lý.', 'Cảm ơn các bạn sinh viên ĐH Huế đã ủng hộ sân!', 'VISIBLE'),
(14, 8, 24, 5, 'Sân cạnh Lạch Tray đá rất đã chân, đèn sáng rõ.', NULL, 'VISIBLE'),
(15, 10, 26, 5, 'Sân ĐH Cần Thơ thoáng, rộng, anh em miền Tây đá rất nhiệt.', NULL, 'VISIBLE'),
(16, 8, 53, 5, 'Sân Việt Hùng đẹp nhất khu Đông Hương, dịch vụ chu đáo.', NULL, 'VISIBLE'),
(17, 8, 54, 5, 'Sân Hưng Phúc cỏ êm, anh em thành Vinh đặt kèo rất đông.', NULL, 'VISIBLE'),
(18, 9, 67, 5, 'Sân Lập Nguyễn Buôn Ma Thuột thoát nước cực nhanh dù trời vừa mưa.', NULL, 'VISIBLE'),
(19, 10, 71, 5, 'Sân Biên Hòa Arena rộng đẹp, đèn LED chuẩn thi đấu buổi tối.', NULL, 'VISIBLE');

-- 8. Thông báo mẫu trong web
INSERT INTO notifications(user_id, title, content, is_read) VALUES
(3, 'Đặt sân thành công #SAN1001', 'Lịch đặt Sân Bóng Cầu Giấy 1 khung giờ 18:00 - 19:30 hôm nay đã được xác nhận.', 0),
(2, 'Có sân mới chờ phê duyệt', 'Sân Bóng Tam Trinh 5 (chờ duyệt) đang chờ quản trị viên xét duyệt hiển thị.', 0),
(1, 'Hệ thống Kèo Sân đã sẵn sàng', 'Dữ liệu 86 sân bóng trên toàn bộ 34 tỉnh/thành đã được nạp thành công.', 1);