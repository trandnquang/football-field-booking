package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import service.AuthService;

/** Hồ sơ cá nhân: sửa họ tên/SĐT và đổi mật khẩu. */
@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("title", "Hồ sơ cá nhân");
        request.getRequestDispatcher("/WEB-INF/views/auth/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String action = request.getParameter("action");
        try {
            if ("changePassword".equals(action)) {
                String error = authService.changePassword(user,
                        request.getParameter("currentPassword"),
                        request.getParameter("newPassword"));
                if (error != null) {
                    FlashUtil.setError(request, error);
                } else {
                    FlashUtil.setSuccess(request, "Đã đổi mật khẩu thành công.");
                }
            } else {
                String fullName = request.getParameter("fullName");
                String phone = request.getParameter("phone");
                if (fullName == null || fullName.isBlank()) {
                    FlashUtil.setError(request, "Vui lòng nhập họ tên.");
                } else {
                    user.setFullName(fullName.trim());
                    user.setPhone(phone == null ? "" : phone.trim());
                    Database.getUserDao().updateProfile(user);
                    FlashUtil.setSuccess(request, "Đã cập nhật hồ sơ.");
                }
            }
            response.sendRedirect(request.getContextPath() + "/profile");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
