package controller;

import com.google.gson.Gson;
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
import java.util.Map;
import model.Field;

/**
 * Danh sách sân công khai: tìm kiếm + lọc (loại sân, quận, thành phố,
 * giá tối đa, điểm sao tối thiểu) + sắp xếp + phân trang.
 */
@WebServlet(name = "FieldListServlet", urlPatterns = {"/fields"})
public class FieldListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        String district = request.getParameter("district");
        String city = request.getParameter("city");
        String sort = request.getParameter("sort");
        Integer size = parseIntOrNull(request.getParameter("size"));
        Integer maxPrice = parseIntOrNull(request.getParameter("maxPrice"));
        Double minRating = parseDoubleOrNull(request.getParameter("minRating"));
        int page = 1;
        Integer pageParam = parseIntOrNull(request.getParameter("page"));
        if (pageParam != null && pageParam > 0) {
            page = pageParam;
        }
        try {
            int total = Database.getFieldDao().countApproved(keyword, size, district, city,
                    maxPrice, minRating);
            int totalPages = Math.max(1, (int) Math.ceil(total / (double) Constants.PAGE_SIZE));
            if (page > totalPages) {
                page = totalPages;
            }
            int offset = (page - 1) * Constants.PAGE_SIZE;
            List<Field> lstField = Database.getFieldDao().searchApproved(keyword, size, district,
                    city, maxPrice, minRating, sort, offset, Constants.PAGE_SIZE);
            Map<String, List<String>> cityDistrictMap = Database.getFieldDao().findCityDistrictMap();
            request.setAttribute("lstField", lstField);
            request.setAttribute("cityDistrictMap", cityDistrictMap);
            request.setAttribute("cityDistrictJson", new Gson().toJson(cityDistrictMap));
            request.setAttribute("keyword", keyword);
            request.setAttribute("size", request.getParameter("size"));
            request.setAttribute("district", district);
            request.setAttribute("city", city);
            request.setAttribute("maxPrice", request.getParameter("maxPrice"));
            request.setAttribute("minRating", request.getParameter("minRating"));
            request.setAttribute("sort", sort);
            request.setAttribute("page", page);
            request.setAttribute("totalPages", totalPages);
            request.setAttribute("total", total);
            request.setAttribute("title", "Tìm sân");
            request.getRequestDispatcher("/WEB-INF/views/field/list.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    private Integer parseIntOrNull(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    private Double parseDoubleOrNull(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            return Double.parseDouble(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
