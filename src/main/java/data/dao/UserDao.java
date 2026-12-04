package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.User;

/** Interface truy cập bảng users. Cài đặt ở data.impl.UserImpl. */
public interface UserDao {

    User findByEmail(String email) throws SQLException;

    User findById(int id) throws SQLException;

    List<User> findAll() throws SQLException;

    /** Thêm người dùng mới, trả về id vừa tạo. */
    int insert(User user) throws SQLException;

    void updateProfile(User user) throws SQLException;

    /** Đổi mật khẩu (lưu hash BCrypt mới). */
    void updatePassword(int id, String passwordHash) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    void updateRole(int id, String role) throws SQLException;
}
