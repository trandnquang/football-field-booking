package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.time.LocalDate;
import model.Booking;
import model.Field;
import model.User;
import service.BookingService;

/** Tao lich dat san: GET hien form chon ngay/gio, POST tao lich qua BookingService. */
@WebServlet(name = "BookingCreateServlet", urlPatterns = {"/booking/create"})
public class BookingCreateServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String fieldIdParam = request.getParameter("fieldId");
        if (fieldIdParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thieu ma san.");
            return;
        }
        try {
            Field field = Database.getFieldDao().findById(Integer.parseInt(fieldIdParam));
            if (field == null || !field.isBookable()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "San nay hien khong dat duoc.");
                return;
            }
            request.setAttribute("field", field);
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("title", "Dat san");
            request.getRequestDispatcher("/WEB-INF/views/booking/create.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Ma san khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String fieldIdParam = request.getParameter("fieldId");
        Date date = DateTimeUtil.parseDate(request.getParameter("bookingDate"));
        Time start = DateTimeUtil.parseTime(request.getParameter("startTime"));
        Time end = DateTimeUtil.parseTime(request.getParameter("endTime"));
        String note = request.getParameter("note");
        try {
            int fieldId = Integer.parseInt(fieldIdParam);
            Booking booking = bookingService.createBooking(user, fieldId, date, start, end, note);
            // Tao lich xong thi sang trang thanh toan gia lap
            response.sendRedirect(request.getContextPath() + "/payment?bookingId=" + booking.getId());
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            doGet(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
