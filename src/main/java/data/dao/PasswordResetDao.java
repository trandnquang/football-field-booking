package data.dao;

import java.sql.SQLException;
import java.sql.Timestamp;

/**
 * Interface truy cập bảng password_resets.
 * Token chỉ lưu dạng hash SHA-256, không lưu token gốc.
 * Cài đặt ở data.impl.PasswordResetImpl.
 */
public interface PasswordResetDao {

    void insert(int userId, String tokenHash, Timestamp expiresAt) throws SQLException;

    /** Trả về userId nếu token còn hạn và chưa dùng, ngược lại trả -1. */
    int findUserIdByTokenHash(String tokenHash) throws SQLException;

    void markUsed(String tokenHash) throws SQLException;
}
