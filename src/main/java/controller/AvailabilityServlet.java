package controller;

import com.google.gson.Gson;
import data.dao.Database;
import data.utils.DateTimeUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Booking;

/**
 * API trả lịch đã đặt dạng JSON cho lưới ô giờ (slot picker) ở trang đặt sân.
 * Ví dụ: /api/availability?fieldId=1&date=2026-12-10
 * -> [{"start":"18:00","end":"19:30"}, ...]
 */
@WebServlet(name = "AvailabilityServlet", urlPatterns = {"/api/availability"})
public class AvailabilityServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        String fieldIdParam = request.getParameter("fieldId");
        Date date = DateTimeUtil.parseDate(request.getParameter("date"));
        if (fieldIdParam == null || date == null) {
            response.getWriter().print("[]");
            return;
        }
        try {
            int fieldId = Integer.parseInt(fieldIdParam);
            List<Booking> lstBooked = Database.getBookingDao().findActiveByFieldAndDate(fieldId, date);
            List<Map<String, String>> result = new ArrayList<>();
            for (Booking b : lstBooked) {
                Map<String, String> slot = new HashMap<>();
                slot.put("start", b.getStartTime().toString().substring(0, 5));
                slot.put("end", b.getEndTime().toString().substring(0, 5));
                result.add(slot);
            }
            response.getWriter().print(new Gson().toJson(result));
        } catch (NumberFormatException e) {
            response.getWriter().print("[]");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
