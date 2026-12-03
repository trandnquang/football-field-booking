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
import model.User;

/** Xem va sua ho so ca nhan (ho ten, so dien thoai). */
@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setAttribute("title", "Ho so cua toi");
        request.getRequestDispatcher("/WEB-INF/views/auth/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String fullName = request.getParameter("fullName");
        String phone = request.getParameter("phone");
        if (fullName == null || fullName.isBlank()) {
            request.setAttribute("error", "Vui long nhap ho ten.");
            request.getRequestDispatcher("/WEB-INF/views/auth/profile.jsp").forward(request, response);
            return;
        }
        try {
            user.setFullName(fullName.trim());
            user.setPhone(phone == null ? "" : phone.trim());
            Database.getUserDao().updateProfile(user);
            request.setAttribute("message", "Da cap nhat ho so.");
            request.getRequestDispatcher("/WEB-INF/views/auth/profile.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
