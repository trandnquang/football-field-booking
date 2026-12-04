package data.impl;

import data.dao.PasswordResetDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;

/** Cài đặt PasswordResetDao bằng JDBC thuần. */
public class PasswordResetImpl implements PasswordResetDao {

    @Override
    public void insert(int userId, String tokenHash, Timestamp expiresAt) throws SQLException {
        String sql = "INSERT INTO password_resets(user_id, token_hash, expires_at) VALUES(?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, userId);
            st.setString(2, tokenHash);
            st.setTimestamp(3, expiresAt);
            st.executeUpdate();
        }
    }

    @Override
    public int findUserIdByTokenHash(String tokenHash) throws SQLException {
        String sql = "SELECT user_id FROM password_resets "
                + "WHERE token_hash = ? AND used = 0 AND expires_at > NOW()";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, tokenHash);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getInt(1) : -1;
            }
        }
    }

    @Override
    public void markUsed(String tokenHash) throws SQLException {
        String sql = "UPDATE password_resets SET used = 1 WHERE token_hash = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, tokenHash);
            st.executeUpdate();
        }
    }
}
