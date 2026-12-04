-- ============================================================
-- Kèo Sân — Schema v4 (bản đầy đủ cho cài đặt mới)
-- Chạy trên MySQL 8 (XAMPP local / TiDB Cloud khi deploy)
-- Nếu đã có DB của MVP đang chạy, dùng migration-v4.sql thay vì file này.
-- ============================================================
CREATE DATABASE IF NOT EXISTS football_booking
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE football_booking;

-- Người dùng: CUSTOMER (người chơi), OWNER (chủ sân), ADMIN (quản trị nền tảng)
CREATE TABLE IF NOT EXISTS users (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    phone         VARCHAR(20)  DEFAULT '',
    password_hash VARCHAR(100) NOT NULL,
    role          VARCHAR(20)  NOT NULL DEFAULT 'CUSTOMER',
    status        VARCHAR(20)  NOT NULL DEFAULT 'ACTIVE',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Sân bóng: mỗi sân thuộc về một chủ sân (owner_id)
CREATE TABLE IF NOT EXISTS fields (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    owner_id        INT NOT NULL,
    name            VARCHAR(150) NOT NULL,
    size            INT NOT NULL,               -- 5, 7 hoặc 11
    surface         VARCHAR(50) DEFAULT 'Cỏ nhân tạo',
    address         VARCHAR(255) DEFAULT '',
    district        VARCHAR(100) DEFAULT '',
    city            VARCHAR(100) DEFAULT '',
    description     TEXT,
    image_url       VARCHAR(500) DEFAULT '',
    price_normal    INT NOT NULL DEFAULT 0,     -- VNĐ / giờ
    price_peak      INT NOT NULL DEFAULT 0,     -- VNĐ / giờ (17:00-21:00)
    approval_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    avg_rating      DECIMAL(3,1) NOT NULL DEFAULT 0,
    review_count    INT NOT NULL DEFAULT 0,
    latitude        DOUBLE DEFAULT NULL,
    longitude       DOUBLE DEFAULT NULL,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fields_owner FOREIGN KEY (owner_id) REFERENCES users(id),
    CONSTRAINT chk_fields_size CHECK (size IN (5, 7, 11))
);

-- Lịch đặt sân
CREATE TABLE IF NOT EXISTS bookings (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(20) NOT NULL UNIQUE,
    user_id      INT NOT NULL,
    field_id     INT NOT NULL,
    booking_date DATE NOT NULL,
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    total_price  INT NOT NULL DEFAULT 0,        -- VNĐ
    status       VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    note         VARCHAR(255) DEFAULT '',
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user  FOREIGN KEY (user_id)  REFERENCES users(id),
    CONSTRAINT fk_bookings_field FOREIGN KEY (field_id) REFERENCES fields(id),
    INDEX idx_bookings_field_date (field_id, booking_date)
);

-- Thanh toán: MOCK (giả lập) hoặc SEPAY (SePay Sandbox)
CREATE TABLE IF NOT EXISTS payments (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    booking_id     INT NOT NULL,
    amount         INT NOT NULL DEFAULT 0,      -- VNĐ
    method         VARCHAR(20) NOT NULL DEFAULT 'MOCK',
    status         VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    transaction_id VARCHAR(100) DEFAULT NULL UNIQUE,
    refund_amount  INT NOT NULL DEFAULT 0,      -- tiền hoàn theo chính sách 12h/6h
    paid_at        TIMESTAMP NULL DEFAULT NULL,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id)
);

-- Đánh giá sân: mỗi lịch COMPLETED tối đa 1 review (booking_id UNIQUE)
CREATE TABLE IF NOT EXISTS reviews (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    booking_id  INT NOT NULL UNIQUE,
    user_id     INT NOT NULL,
    field_id    INT NOT NULL,
    rating      INT NOT NULL,                   -- 1..5 sao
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

-- Dịch vụ đi kèm do chủ sân khai cho từng sân
CREATE TABLE IF NOT EXISTS services (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    field_id INT NOT NULL,
    name     VARCHAR(100) NOT NULL,
    price    INT NOT NULL DEFAULT 0,
    status   VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT fk_services_field FOREIGN KEY (field_id) REFERENCES fields(id)
);

-- Dịch vụ đã chọn trong một lịch đặt (lưu giá tại thời điểm đặt)
CREATE TABLE IF NOT EXISTS booking_services (
    booking_id     INT NOT NULL,
    service_id     INT NOT NULL,
    quantity       INT NOT NULL DEFAULT 1,
    price_snapshot INT NOT NULL DEFAULT 0,
    PRIMARY KEY (booking_id, service_id),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
    CONSTRAINT fk_bs_service FOREIGN KEY (service_id) REFERENCES services(id)
);

-- Token đặt lại mật khẩu (chỉ lưu bản băm SHA-256)
CREATE TABLE IF NOT EXISTS password_resets (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT NOT NULL,
    token_hash VARCHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    used       TINYINT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_resets_user FOREIGN KEY (user_id) REFERENCES users(id)
);

-- Hộp thư gửi đi mô phỏng (chưa cấu hình SMTP nên ghi vào đây)
CREATE TABLE IF NOT EXISTS email_outbox (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    to_email   VARCHAR(150) NOT NULL,
    subject    VARCHAR(255) NOT NULL,
    body       TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Nhật ký chatbot
CREATE TABLE IF NOT EXISTS chat_logs (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    user_id    INT DEFAULT NULL,
    question   TEXT,
    answer     TEXT,
    mode       VARCHAR(20) DEFAULT 'FAQ',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Thông báo trong web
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
