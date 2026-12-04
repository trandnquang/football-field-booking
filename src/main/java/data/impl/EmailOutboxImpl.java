package data.impl;

import data.dao.EmailOutboxDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** Cài đặt EmailOutboxDao bằng JDBC thuần. */
public class EmailOutboxImpl implements EmailOutboxDao {

    @Override
    public void insert(String toEmail, String subject, String body) throws SQLException {
        String sql = "INSERT INTO email_outbox(to_email, subject, body) VALUES(?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, toEmail);
            st.setString(2, subject);
            st.setString(3, body);
            st.executeUpdate();
        }
    }

    @Override
    public List<String[]> findRecent(int limit) throws SQLException {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT to_email, subject, body, created_at FROM email_outbox "
                + "ORDER BY created_at DESC LIMIT ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, limit);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(new String[]{
                        rs.getString("to_email"),
                        rs.getString("subject"),
                        rs.getString("body"),
                        String.valueOf(rs.getTimestamp("created_at"))
                    });
                }
            }
        }
        return list;
    }
}
