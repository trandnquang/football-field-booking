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
import java.util.ArrayList;
import java.util.List;
import model.Booking;
import model.Field;
import model.User;
import service.BookingService;

/**
 * Tạo lịch đặt sân: GET hiện form lưới ô giờ + dịch vụ đi kèm,
 * POST tạo lịch qua BookingService (hỗ trợ đặt cố định theo tuần).
 */
@WebServlet(name = "BookingCreateServlet", urlPatterns = {"/booking/create"})
public class BookingCreateServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String fieldIdParam = request.getParameter("fieldId");
        if (fieldIdParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã sân.");
            return;
        }
        try {
            Field field = Database.getFieldDao().findById(Integer.parseInt(fieldIdParam));
            if (field == null || !field.isBookable()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Sân này hiện không đặt được.");
                return;
            }
            request.setAttribute("field", field);
            request.setAttribute("lstService", Database.getServiceDao().findActiveByField(field.getId()));
            request.setAttribute("today", LocalDate.now().toString());
            // Giá trị chọn sẵn khi đến từ trang chi tiết / chatbot
            request.setAttribute("selDate", request.getParameter("date"));
            request.setAttribute("selStart", request.getParameter("startTime"));
            request.setAttribute("selEnd", request.getParameter("endTime"));
            request.setAttribute("title", "Đặt sân");
            request.getRequestDispatcher("/WEB-INF/views/booking/create.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sân không hợp lệ.");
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
        List<Integer> serviceIds = new ArrayList<>();
        String[] serviceParams = request.getParameterValues("serviceId");
        if (serviceParams != null) {
            for (String s : serviceParams) {
                try {
                    serviceIds.add(Integer.parseInt(s));
                } catch (NumberFormatException ignored) {
                    // bỏ qua giá trị không hợp lệ
                }
            }
        }
        int repeatWeeks = 1;
        String repeatParam = request.getParameter("repeatWeeks");
        if (repeatParam != null && !repeatParam.isBlank()) {
            try {
                repeatWeeks = Integer.parseInt(repeatParam);
            } catch (NumberFormatException ignored) {
                repeatWeeks = 1;
            }
        }
        try {
            int fieldId = Integer.parseInt(fieldIdParam);
            if (repeatWeeks > 1) {
                List<Booking> created = bookingService.createRecurringBooking(
                        user, fieldId, date, start, end, note, serviceIds, repeatWeeks);
                // Đặt cố định xong -> về danh sách lịch để thanh toán từng buổi
                FlashUtil.setSuccess(request,
                        "Đã tạo " + created.size() + " buổi đặt cố định. "
                        + "Vào từng lịch để thanh toán nhé.");
                response.sendRedirect(request.getContextPath() + "/my-bookings");
            } else {
                Booking booking = bookingService.createBooking(
                        user, fieldId, date, start, end, note, serviceIds);
                response.sendRedirect(request.getContextPath() + "/payment?bookingId=" + booking.getId());
            }
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
            doGet(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
