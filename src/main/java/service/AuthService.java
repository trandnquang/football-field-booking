package service;

import data.dao.Database;
import data.dao.UserDao;
import data.utils.PasswordUtil;
import java.sql.SQLException;
import model.User;

/**
 * Nghiep vu tai khoan: dang ky, dang nhap.
 * Servlet chi goi Service, khong goi thang DAO.
 */
public class AuthService {

    private final UserDao userDao = Database.getUserDao();

    /** Dang ky tai khoan nguoi choi. Tra ve loi tieng Viet, hoac null neu thanh cong. */
    public String register(String fullName, String email, String phone, String password) throws SQLException {
        if (fullName == null || fullName.isBlank()) {
            return "Vui long nhap ho ten.";
        }
        if (email == null || !email.contains("@")) {
            return "Email khong hop le.";
        }
        if (password == null || password.length() < 6) {
            return "Mat khau phai co it nhat 6 ky tu.";
        }
        if (userDao.findByEmail(email.trim().toLowerCase()) != null) {
            return "Email nay da duoc dang ky.";
        }
        User user = new User(0, fullName.trim(), email.trim().toLowerCase(),
                phone == null ? "" : phone.trim(),
                PasswordUtil.hash(password), "CUSTOMER", "ACTIVE");
        userDao.insert(user);
        return null;
    }

    /** Dang nhap. Tra ve User neu dung, null neu sai email/mat khau hoac bi khoa. */
    public User login(String email, String password) throws SQLException {
        if (email == null || password == null) {
            return null;
        }
        User user = userDao.findByEmail(email.trim().toLowerCase());
        if (user == null || "LOCKED".equals(user.getStatus())) {
            return null;
        }
        return PasswordUtil.check(password, user.getPasswordHash()) ? user : null;
    }
}
