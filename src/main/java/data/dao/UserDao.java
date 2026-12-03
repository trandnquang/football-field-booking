package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.User;

/** Interface truy cap bang users. Cai dat o data.impl.UserImpl. */
public interface UserDao {

    User findByEmail(String email) throws SQLException;

    User findById(int id) throws SQLException;

    List<User> findAll() throws SQLException;

    /** Them nguoi dung moi, tra ve id vua tao. */
    int insert(User user) throws SQLException;

    void updateProfile(User user) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    void updateRole(int id, String role) throws SQLException;
}
