package controller;

import data.dao.Database;
import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.User;

/** Admin quan ly nguoi dung: khoa/mo tai khoan. */
@WebServlet(name = "AdminUserServlet", urlPatterns = {"/admin/users"})
public class AdminUserServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<User> lstUser = Database.getUserDao().findAll();
            request.setAttribute("lstUser", lstUser);
            request.setAttribute("title", "Quan ly nguoi dung");
            request.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User current = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int userId = Integer.parseInt(request.getParameter("userId"));
            String status = request.getParameter("status");
            if (userId == current.getId()) {
                request.getSession().setAttribute("flashError", "Khong the khoa tai khoan cua chinh minh.");
            } else if ("ACTIVE".equals(status) || "LOCKED".equals(status)) {
                Database.getUserDao().updateStatus(userId, status);
                request.getSession().setAttribute("flashMessage", "Da cap nhat trang thai tai khoan.");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("flashError", "Ma nguoi dung khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/admin/users");
    }
}
