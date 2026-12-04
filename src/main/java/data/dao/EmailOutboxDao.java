package data.dao;

import java.sql.SQLException;
import java.util.List;

/**
 * Hộp thư gửi đi mô phỏng (bảng email_outbox).
 * Project chưa cấu hình SMTP nên "email" được ghi vào bảng này
 * thay vì gửi thật; Admin xem được trong trang quản trị để demo.
 * Cài đặt ở data.impl.EmailOutboxImpl.
 */
public interface EmailOutboxDao {

    void insert(String toEmail, String subject, String body) throws SQLException;

    /** Danh sách email gần nhất dạng "email | tiêu đề | thời gian" cho trang Admin. */
    List<String[]> findRecent(int limit) throws SQLException;
}
