package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.ChatLog;

/** Interface truy cập bảng chat_logs. Cài đặt ở data.impl.ChatLogImpl. */
public interface ChatLogDao {

    int insert(ChatLog log) throws SQLException;

    /** Các lượt chat gần nhất (trang Admin xem nhật ký chatbot). */
    List<ChatLog> findRecent(int limit) throws SQLException;
}
