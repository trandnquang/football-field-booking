package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.Notification;

/** Interface truy cập bảng notifications. Cài đặt ở data.impl.NotificationImpl. */
public interface NotificationDao {

    int insert(Notification notification) throws SQLException;

    /** Thông báo gần nhất của một người dùng. */
    List<Notification> findByUser(int userId, int limit) throws SQLException;

    int countUnread(int userId) throws SQLException;

    void markAllRead(int userId) throws SQLException;
}
