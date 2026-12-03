package controller;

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
import java.time.LocalDate;
import java.util.List;
import model.Booking;
import model.Field;

/** Chi tiet san + lich trong theo ngay (timeline). */
@WebServlet(name = "FieldDetailServlet", urlPatterns = {"/fields/detail"})
public class FieldDetailServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thieu ma san.");
            return;
        }
        try {
            int fieldId = Integer.parseInt(idParam);
            Field field = Database.getFieldDao().findById(fieldId);
            if (field == null || !"APPROVED".equals(field.getApprovalStatus())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Khong tim thay san.");
                return;
            }
            Date date = DateTimeUtil.parseDate(request.getParameter("date"));
            if (date == null) {
                date = Date.valueOf(LocalDate.now());
            }
            List<Booking> lstBooked = Database.getBookingDao().findActiveByFieldAndDate(fieldId, date);
            request.setAttribute("field", field);
            request.setAttribute("date", date.toString());
            request.setAttribute("lstBooked", lstBooked);
            request.setAttribute("title", field.getName());
            request.getRequestDispatcher("/WEB-INF/views/field/detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Ma san khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
