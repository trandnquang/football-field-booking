package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;

/**
 * Admin xem nhật ký chatbot và hộp thư gửi đi mô phỏng
 * (link đặt lại mật khẩu nằm trong email_outbox vì chưa có SMTP).
 */
@WebServlet(name = "AdminChatLogServlet", urlPatterns = {"/admin/chat-logs"})
public class AdminChatLogServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("lstChatLog", Database.getChatLogDao().findRecent(100));
            request.setAttribute("lstOutbox", Database.getEmailOutboxDao().findRecent(50));
            request.setAttribute("title", "Nhật ký chatbot");
            request.getRequestDispatcher("/WEB-INF/views/admin/chat-logs.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
