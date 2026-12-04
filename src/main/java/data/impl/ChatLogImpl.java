package data.impl;

import data.dao.ChatLogDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.ChatLog;

/** Cài đặt ChatLogDao bằng JDBC thuần. */
public class ChatLogImpl implements ChatLogDao {

    @Override
    public int insert(ChatLog log) throws SQLException {
        String sql = "INSERT INTO chat_logs(user_id, question, answer, mode) VALUES(?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            if (log.getUserId() != null) {
                st.setInt(1, log.getUserId());
            } else {
                st.setNull(1, java.sql.Types.INTEGER);
            }
            st.setString(2, log.getQuestion());
            st.setString(3, log.getAnswer());
            st.setString(4, log.getMode());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public List<ChatLog> findRecent(int limit) throws SQLException {
        List<ChatLog> list = new ArrayList<>();
        String sql = "SELECT id, user_id, question, answer, mode, created_at FROM chat_logs "
                + "ORDER BY created_at DESC LIMIT ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, limit);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    ChatLog log = new ChatLog();
                    log.setId(rs.getInt("id"));
                    int uid = rs.getInt("user_id");
                    log.setUserId(rs.wasNull() ? null : uid);
                    log.setQuestion(rs.getString("question"));
                    log.setAnswer(rs.getString("answer"));
                    log.setMode(rs.getString("mode"));
                    log.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(log);
                }
            }
        }
        return list;
    }
}
