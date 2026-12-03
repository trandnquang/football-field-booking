package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import model.Field;

/**
 * Trang chu: hien san noi bat (san da duyet moi nhat).
 * Giong HomeServlet trong code mau cua thay, nhung khong con code template PrintWriter.
 */
@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Field> lstField = Database.getFieldDao().findApproved(null, null, null);
            // Trang chu chi lay toi da 6 san noi bat
            if (lstField.size() > 6) {
                lstField = lstField.subList(0, 6);
            }
            request.setAttribute("lstField", lstField);
            request.setAttribute("title", "Trang chu");
            request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
