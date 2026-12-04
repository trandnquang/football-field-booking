package controller;

import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import service.AuthService;

/** Đăng nhập. Sau khi đăng nhập quay lại trang trước đó (returnUrl) nếu có. */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("title", "Đăng nhập");
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        try {
            User user = authService.login(email, password);
            if (user == null) {
                request.setAttribute("error", "Email hoặc mật khẩu không đúng, hoặc tài khoản đã bị khóa.");
                doGet(request, response);
                return;
            }
            HttpSession session = request.getSession();
            session.setAttribute(Constants.SESSION_USER, user);
            // Quay lại trang người dùng đang xem dở (ví dụ trang đặt sân)
            Object returnUrl = session.getAttribute("returnUrl");
            session.removeAttribute("returnUrl");
            if (returnUrl != null) {
                response.sendRedirect(request.getContextPath() + returnUrl);
            } else if (user.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            } else if (user.isOwner()) {
                response.sendRedirect(request.getContextPath() + "/owner/dashboard");
            } else {
                response.sendRedirect(request.getContextPath() + "/home");
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
