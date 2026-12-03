-- ============================================================
-- Football Field Booking - Schema (MVP)
-- Chay tren MySQL 8 (XAMPP local / TiDB Cloud khi deploy)
-- ============================================================
CREATE DATABASE IF NOT EXISTS football_booking
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE football_booking;

-- Nguoi dung: CUSTOMER (nguoi choi), OWNER (chu san), ADMIN (quan tri nen tang)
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

-- San bong: moi san thuoc ve mot chu san (owner_id)
CREATE TABLE IF NOT EXISTS fields (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    owner_id        INT NOT NULL,
    name            VARCHAR(150) NOT NULL,
    size            INT NOT NULL,               -- 5, 7 hoac 11
    surface         VARCHAR(50) DEFAULT 'Co nhan tao',
    address         VARCHAR(255) DEFAULT '',
    district        VARCHAR(100) DEFAULT '',
    city            VARCHAR(100) DEFAULT '',
    description     TEXT,
    image_url       VARCHAR(500) DEFAULT '',
    price_normal    INT NOT NULL DEFAULT 0,     -- VND / gio
    price_peak      INT NOT NULL DEFAULT 0,     -- VND / gio (17:00-21:00)
    approval_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_fields_owner FOREIGN KEY (owner_id) REFERENCES users(id),
    CONSTRAINT chk_fields_size CHECK (size IN (5, 7, 11))
);

-- Lich dat san
CREATE TABLE IF NOT EXISTS bookings (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(20) NOT NULL UNIQUE,
    user_id      INT NOT NULL,
    field_id     INT NOT NULL,
    booking_date DATE NOT NULL,
    start_time   TIME NOT NULL,
    end_time     TIME NOT NULL,
    total_price  INT NOT NULL DEFAULT 0,        -- VND
    status       VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    note         VARCHAR(255) DEFAULT '',
    created_at   TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_bookings_user  FOREIGN KEY (user_id)  REFERENCES users(id),
    CONSTRAINT fk_bookings_field FOREIGN KEY (field_id) REFERENCES fields(id),
    INDEX idx_bookings_field_date (field_id, booking_date)
);

-- Thanh toan (MVP: gia lap MOCK)
CREATE TABLE IF NOT EXISTS payments (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    booking_id     INT NOT NULL,
    amount         INT NOT NULL DEFAULT 0,      -- VND
    method         VARCHAR(20) NOT NULL DEFAULT 'MOCK',
    status         VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    transaction_id VARCHAR(100) DEFAULT NULL UNIQUE,
    paid_at        TIMESTAMP NULL DEFAULT NULL,
    created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id)
);
