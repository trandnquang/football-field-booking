package service;

import config.AppConfig;
import data.dao.Database;
import data.dao.EmailOutboxDao;
import data.dao.PasswordResetDao;
import data.dao.UserDao;
import data.utils.Constants;
import data.utils.PasswordUtil;
import data.utils.TokenUtil;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import model.User;

/**
 * Nghiệp vụ tài khoản: đăng ký, đăng nhập, đổi mật khẩu, quên mật khẩu.
 * Servlet chỉ gọi Service, không gọi thẳng DAO.
 */
public class AuthService {

    private final UserDao userDao = Database.getUserDao();
    private final PasswordResetDao resetDao = Database.getPasswordResetDao();
    private final EmailOutboxDao outboxDao = Database.getEmailOutboxDao();

    /** Đăng ký tài khoản người chơi. Trả về lỗi tiếng Việt, hoặc null nếu thành công. */
    public String register(String fullName, String email, String phone, String password) throws SQLException {
        if (fullName == null || fullName.isBlank()) {
            return "Vui lòng nhập họ tên.";
        }
        if (email == null || !email.contains("@")) {
            return "Email không hợp lệ.";
        }
        if (password == null || password.length() < 6) {
            return "Mật khẩu phải có ít nhất 6 ký tự.";
        }
        if (userDao.findByEmail(email.trim().toLowerCase()) != null) {
            return "Email này đã được đăng ký.";
        }
        User user = new User(0, fullName.trim(), email.trim().toLowerCase(),
                phone == null ? "" : phone.trim(),
                PasswordUtil.hash(password), "CUSTOMER", "ACTIVE");
        userDao.insert(user);
        return null;
    }

    /** Đăng nhập. Trả về User nếu đúng, null nếu sai email/mật khẩu hoặc bị khóa. */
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

    /** Đổi mật khẩu trong trang hồ sơ: phải nhập đúng mật khẩu hiện tại. */
    public String changePassword(User user, String currentPassword, String newPassword) throws SQLException {
        User fresh = userDao.findById(user.getId());
        if (fresh == null || !PasswordUtil.check(currentPassword, fresh.getPasswordHash())) {
            return "Mật khẩu hiện tại không đúng.";
        }
        if (newPassword == null || newPassword.length() < 6) {
            return "Mật khẩu mới phải có ít nhất 6 ký tự.";
        }
        userDao.updatePassword(user.getId(), PasswordUtil.hash(newPassword));
        return null;
    }

    /**
     * Quên mật khẩu: tạo token (chỉ lưu bản băm), "gửi email" bằng cách ghi vào
     * bảng email_outbox vì project chưa cấu hình SMTP.
     * Luôn trả về cùng một thông báo dù email có tồn tại hay không,
     * để không lộ thông tin tài khoản nào đã đăng ký.
     */
    public void requestPasswordReset(String email) throws SQLException {
        if (email == null || email.isBlank()) {
            return;
        }
        User user = userDao.findByEmail(email.trim().toLowerCase());
        if (user == null) {
            return;
        }
        String token = TokenUtil.generate();
        Timestamp expires = Timestamp.valueOf(
                LocalDateTime.now().plusMinutes(Constants.RESET_TOKEN_MINUTES));
        resetDao.insert(user.getId(), TokenUtil.hash(token), expires);
        String link = AppConfig.getAppBaseUrl() + "/reset-password?token=" + token;
        String body = "Xin chào " + user.getFullName() + ",\n\n"
                + "Bạn vừa yêu cầu đặt lại mật khẩu Kèo Sân. Bấm vào link sau trong vòng "
                + Constants.RESET_TOKEN_MINUTES + " phút:\n" + link
                + "\n\nNếu bạn không yêu cầu, hãy bỏ qua email này.";
        outboxDao.insert(user.getEmail(), "Đặt lại mật khẩu Kèo Sân", body);
        // Ghi log để demo local dễ lấy link khi chưa có SMTP thật
        System.out.println("[Kèo Sân] Link đặt lại mật khẩu cho " + user.getEmail() + ": " + link);
    }

    /** Đặt lại mật khẩu bằng token. Trả về lỗi tiếng Việt, hoặc null nếu thành công. */
    public String resetPassword(String token, String newPassword) throws SQLException {
        if (token == null || token.isBlank()) {
            return "Link đặt lại mật khẩu không hợp lệ.";
        }
        if (newPassword == null || newPassword.length() < 6) {
            return "Mật khẩu mới phải có ít nhất 6 ký tự.";
        }
        String tokenHash = TokenUtil.hash(token.trim());
        int userId = resetDao.findUserIdByTokenHash(tokenHash);
        if (userId < 0) {
            return "Link đã hết hạn hoặc đã được dùng. Vui lòng yêu cầu link mới.";
        }
        userDao.updatePassword(userId, PasswordUtil.hash(newPassword));
        resetDao.markUsed(tokenHash);
        return null;
    }
}
