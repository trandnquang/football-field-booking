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

/** Danh sách thông báo trong web của người dùng. */
@WebServlet(name = "NotificationServlet", urlPatterns = {"/notifications"})
public class NotificationServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            request.setAttribute("lstNotification",
                    Database.getNotificationDao().findByUser(user.getId(), 50));
            // Xem xong thì đánh dấu đã đọc
            Database.getNotificationDao().markAllRead(user.getId());
            request.setAttribute("title", "Thông báo");
            request.getRequestDispatcher("/WEB-INF/views/notification/list.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
