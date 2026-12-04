-- ============================================================
-- Kèo Sân — Migration v4 cho database MVP đang chạy trên TiDB
-- Chạy file này trong TiDB SQL Editor (chọn database football_booking).
-- Chỉ THÊM cột/bảng mới, không xóa dữ liệu cũ.
-- Sau khi chạy xong, chạy tiếp seed-v4.sql (phần reviews/services mẫu)
-- hoặc bỏ qua seed nếu muốn giữ dữ liệu thật.
-- ============================================================
USE football_booking;

-- 1. Thêm cột cho bảng fields
ALTER TABLE fields ADD COLUMN avg_rating DECIMAL(3,1) NOT NULL DEFAULT 0;
ALTER TABLE fields ADD COLUMN review_count INT NOT NULL DEFAULT 0;
ALTER TABLE fields ADD COLUMN latitude DOUBLE DEFAULT NULL;
ALTER TABLE fields ADD COLUMN longitude DOUBLE DEFAULT NULL;

-- 2. Thêm cột hoàn cọc cho bảng payments
ALTER TABLE payments ADD COLUMN refund_amount INT NOT NULL DEFAULT 0;

-- 3. Bảng đánh giá sân
CREATE TABLE IF NOT EXISTS reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    booking_id  INT NOT NULL UNIQUE,
    user_id     INT NOT NULL,
    field_id    INT NOT NULL,
    rating      INT NOT NULL,
    comment     TEXT,
    owner_reply TEXT,
    status      VARCHAR(20) NOT NULL DEFAULT 'VISIBLE',
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_reviews_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
    CONSTRAINT fk_reviews_user    FOREIGN KEY (user_id)    REFERENCES users(id),
    CONSTRAINT fk_reviews_field   FOREIGN KEY (field_id)   REFERENCES fields(id),
    CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5),
    INDEX idx_reviews_field (field_id, status)
);

-- 4. Bảng dịch vụ đi kèm
CREATE TABLE IF NOT EXISTS services (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    field_id INT NOT NULL,
    name     VARCHAR(100) NOT NULL,
    price    INT NOT NULL DEFAULT 0,
    status   VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_services_field FOREIGN KEY (field_id) REFERENCES fields(id)
);

CREATE TABLE IF NOT EXISTS booking_services (
    booking_id     INT NOT NULL,
    service_id     INT NOT NULL,
    quantity       INT NOT NULL DEFAULT 1,
    price_snapshot INT NOT NULL DEFAULT 0,
    PRIMARY KEY (booking_id, service_id),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
    CONSTRAINT fk_bs_service FOREIGN KEY (service_id) REFERENCES services(id)
);

-- 5. Token đặt lại mật khẩu
CREATE TABLE IF NOT EXISTS password_resets (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    used       TINYINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_resets_user FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 6. Hộp thư gửi đi mô phỏng
CREATE TABLE IF NOT EXISTS email_outbox (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    to_email   VARCHAR(150) NOT NULL,
    subject    VARCHAR(255) NOT NULL,
    body       TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. Nhật ký chatbot
CREATE TABLE IF NOT EXISTS chat_logs (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT DEFAULT NULL,
    question   TEXT,
    answer     TEXT,
    mode       VARCHAR(20) DEFAULT 'FAQ',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 8. Thông báo trong web
CREATE TABLE IF NOT EXISTS notifications (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    title      VARCHAR(255) NOT NULL,
    content    TEXT,
    is_read    TINYINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_notifications_user (user_id, is_read)
);
