package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import data.utils.FlashUtil;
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

/** Đổi lịch đặt sang ngày/giờ khác (còn trên 2 tiếng trước giờ đá cũ). */
@WebServlet(name = "BookingRescheduleServlet", urlPatterns = {"/booking/reschedule"})
public class BookingRescheduleServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            Booking booking = Database.getBookingDao().findById(bookingId);
            if (booking == null || (booking.getUserId() != user.getId() && !user.isAdmin())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy lịch đặt.");
                return;
            }
            Field field = Database.getFieldDao().findById(booking.getFieldId());
            request.setAttribute("booking", booking);
            request.setAttribute("field", field);
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("title", "Đổi lịch");
            request.getRequestDispatcher("/WEB-INF/views/booking/reschedule.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã lịch không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        Date newDate = DateTimeUtil.parseDate(request.getParameter("bookingDate"));
        Time newStart = DateTimeUtil.parseTime(request.getParameter("startTime"));
        Time newEnd = DateTimeUtil.parseTime(request.getParameter("endTime"));
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String error = bookingService.rescheduleBooking(user, bookingId, newDate, newStart, newEnd);
            if (error != null) {
                request.setAttribute("error", error);
                doGet(request, response);
                return;
            }
            FlashUtil.setSuccess(request, "Đã đổi lịch thành công.");
            response.sendRedirect(request.getContextPath() + "/my-bookings");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã lịch không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
