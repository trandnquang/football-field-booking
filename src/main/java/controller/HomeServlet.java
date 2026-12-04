package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import model.Field;

/**
 * Trang chủ Kèo Sân: thanh tìm kiếm, sân được đánh giá cao,
 * sân mới nhất. Giống HomeServlet trong code mẫu của thầy,
 * nhưng không còn code template PrintWriter.
 */
@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Field> lstTopRated = Database.getFieldDao().findTopRated(6);
            List<Field> lstNewest = Database.getFieldDao().findApproved(null, null, null);
            if (lstNewest.size() > 6) {
                lstNewest = lstNewest.subList(0, 6);
            }
            request.setAttribute("lstTopRated", lstTopRated);
            request.setAttribute("lstField", lstNewest);
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("title", "Trang chủ");
            request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
