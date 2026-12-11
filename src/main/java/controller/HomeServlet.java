package controller;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import data.dao.Database;
import data.utils.LocationUtil;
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
            List<Field> lstApproved = Database.getFieldDao().findApproved(null, null, null);
            List<Field> lstNewest = lstApproved.size() > 6 ? lstApproved.subList(0, 6) : lstApproved;

            JsonArray suggestions = new JsonArray();
            for (Field f : lstApproved) {
                JsonObject item = new JsonObject();
                item.addProperty("id", f.getId());
                item.addProperty("name", f.getName());
                item.addProperty("district", f.getDistrict() == null ? "" : f.getDistrict());
                item.addProperty("city", f.getCity() == null ? "" : f.getCity());
                item.addProperty("size", f.getSize());
                suggestions.add(item);
            }

            request.setAttribute("lstTopRated", lstTopRated);
            request.setAttribute("lstField", lstNewest);
            request.setAttribute("lstCity", LocationUtil.getCities());
            request.setAttribute("searchSuggestionsJson", new Gson().toJson(suggestions));
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("title", "Trang chủ");
            request.getRequestDispatcher("/WEB-INF/views/home.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
