package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import service.AuthService;

/** Đặt lại mật khẩu bằng token trong link email. */
@WebServlet(name = "ResetPasswordServlet", urlPatterns = {"/reset-password"})
public class ResetPasswordServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("token", request.getParameter("token"));
        request.setAttribute("title", "Đặt lại mật khẩu");
        request.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String error = authService.resetPassword(
                    request.getParameter("token"),
                    request.getParameter("newPassword"));
            if (error != null) {
                request.setAttribute("error", error);
                doGet(request, response);
                return;
            }
            response.sendRedirect(request.getContextPath() + "/login?reset=1");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
