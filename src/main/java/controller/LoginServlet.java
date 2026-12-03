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

/** Dang nhap: GET hien form, POST kiem tra va luu User vao Session. */
@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    private final AuthService authService = new AuthService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("returnUrl", request.getParameter("returnUrl"));
        request.setAttribute("title", "Dang nhap");
        request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String returnUrl = request.getParameter("returnUrl");
        try {
            User user = authService.login(email, password);
            if (user == null) {
                request.setAttribute("error", "Email hoac mat khau khong dung, hoac tai khoan da bi khoa.");
                request.setAttribute("returnUrl", returnUrl);
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
                return;
            }
            HttpSession session = request.getSession();
            session.setAttribute(Constants.SESSION_USER, user);
            // Chi quay lai duong dan noi bo, tranh open redirect
            if (returnUrl != null && returnUrl.startsWith(request.getContextPath() + "/")) {
                response.sendRedirect(returnUrl);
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
