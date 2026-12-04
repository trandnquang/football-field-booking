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
import java.util.ArrayList;
import java.util.List;
import model.User;

/** Admin quản lý tài khoản: tìm kiếm, lọc theo vai trò, khóa/mở khóa qua POST. */
@WebServlet(name = "AdminUserServlet", urlPatterns = {"/admin/users"})
public class AdminUserServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String role = request.getParameter("role");
        String kw = (keyword != null) ? keyword.trim().toLowerCase() : "";
        try {
            List<User> all = Database.getUserDao().findAll();
            List<User> filtered = new ArrayList<>();
            for (User u : all) {
                if (role != null && !role.isBlank() && !role.equals(u.getRole())) {
                    continue;
                }
                if (!kw.isEmpty()) {
                    boolean match = (u.getFullName() != null && u.getFullName().toLowerCase().contains(kw))
                            || (u.getEmail() != null && u.getEmail().toLowerCase().contains(kw))
                            || (u.getPhone() != null && u.getPhone().toLowerCase().contains(kw));
                    if (!match) {
                        continue;
                    }
                }
                filtered.add(u);
            }
            request.setAttribute("lstUser", filtered);
            request.setAttribute("keyword", keyword);
            request.setAttribute("role", role);
            request.setAttribute("title", "Quản lý người dùng");
            request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int userId = Integer.parseInt(request.getParameter("userId"));
            String action = request.getParameter("action");
            if (userId == currentUser.getId()) {
                FlashUtil.setError(request, "Không thể tự khóa tài khoản của mình.");
            } else if ("lock".equals(action)) {
                Database.getUserDao().updateStatus(userId, "LOCKED");
                FlashUtil.setSuccess(request, "Đã khóa tài khoản.");
            } else if ("unlock".equals(action)) {
                Database.getUserDao().updateStatus(userId, "ACTIVE");
                FlashUtil.setSuccess(request, "Đã mở khóa tài khoản.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/users");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã người dùng không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
