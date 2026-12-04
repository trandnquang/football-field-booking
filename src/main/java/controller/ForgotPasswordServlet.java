package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import service.AuthService;

/**
 * Quên mật khẩu: nhập email -> hệ thống tạo token và "gửi email"
 * (ghi vào bảng email_outbox vì chưa cấu hình SMTP, xem HUONG-DAN-SETUP.md).
 * Luôn báo cùng một thông báo để không lộ email nào đã đăng ký.
 */
@WebServlet(name = "ForgotPasswordServlet", urlPatterns = {"/forgot-password"})
public class ForgotPasswordServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("title", "Quên mật khẩu");
        request.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            authService.requestPasswordReset(request.getParameter("email"));
            request.setAttribute("success",
                    "Nếu email tồn tại, link đặt lại mật khẩu đã được gửi. "
                    + "Link có hiệu lực trong 30 phút. (Bản demo: Admin xem link trong mục Hộp thư gửi đi.)");
            doGet(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
