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

/** Danh sach san cong khai, co tim kiem va loc theo loai san 5/7/11, thanh pho. */
@WebServlet(name = "FieldListServlet", urlPatterns = {"/fields"})
public class FieldListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String city = request.getParameter("city");
        Integer size = null;
        String sizeParam = request.getParameter("size");
        if (sizeParam != null && !sizeParam.isBlank()) {
            try {
                size = Integer.parseInt(sizeParam);
            } catch (NumberFormatException ignored) {
                size = null;
            }
        }
        try {
            List<Field> lstField = Database.getFieldDao().findApproved(keyword, size, city);
            request.setAttribute("lstField", lstField);
            request.setAttribute("keyword", keyword);
            request.setAttribute("size", sizeParam);
            request.setAttribute("city", city);
            request.setAttribute("title", "Danh sach san");
            request.getRequestDispatcher("/WEB-INF/views/field/list.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
