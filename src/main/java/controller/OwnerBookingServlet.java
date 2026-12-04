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
import model.User;
import service.BookingService;

/**
 * Lịch đặt thuộc các sân của chủ sân:
 * lọc theo sân/ngày/trạng thái, xác nhận thu tiền mặt, hoàn thành, hủy kèm lý do,
 * và khóa nhanh khung giờ bảo trì / khách đặt trực tiếp.
 */
@WebServlet(name = "OwnerBookingServlet", urlPatterns = {"/owner/bookings"})
public class OwnerBookingServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String fieldIdParam = request.getParameter("fieldId");
        String dateParam = request.getParameter("date");
        String statusParam = request.getParameter("status");
        try {
            Integer filterFieldId = (fieldIdParam != null && !fieldIdParam.isBlank())
                    ? Integer.parseInt(fieldIdParam) : null;
            Date filterDate = DateTimeUtil.parseDate(dateParam);

            List<Booking> all = Database.getBookingDao().findByOwner(user.getId());
            List<Booking> filtered = new ArrayList<>();
            for (Booking b : all) {
                if (filterFieldId != null && b.getFieldId() != filterFieldId) {
                    continue;
                }
                if (filterDate != null && !filterDate.equals(b.getBookingDate())) {
                    continue;
                }
                if (statusParam != null && !statusParam.isBlank() && !statusParam.equals(b.getStatus())) {
                    continue;
                }
                filtered.add(b);
            }
            request.setAttribute("lstBooking", filtered);
            request.setAttribute("lstField", Database.getFieldDao().findByOwner(user.getId()));
            request.setAttribute("filterFieldId", fieldIdParam);
            request.setAttribute("filterDate", dateParam);
            request.setAttribute("filterStatus", statusParam);
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("title", "Lịch đặt tại sân của tôi");
            request.getRequestDispatcher("/WEB-INF/views/owner/bookings.jsp").forward(request, response);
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
        String action = request.getParameter("action");
        try {
            String error;
            if ("block".equals(action)) {
                int fieldId = Integer.parseInt(request.getParameter("fieldId"));
                Date date = DateTimeUtil.parseDate(request.getParameter("bookingDate"));
                Time start = DateTimeUtil.parseTime(request.getParameter("startTime"));
                Time end = DateTimeUtil.parseTime(request.getParameter("endTime"));
                String reason = request.getParameter("reason");
                error = bookingService.blockSlotByOwner(user, fieldId, date, start, end, reason);
                if (error == null) {
                    FlashUtil.setSuccess(request, "Đã khóa khung giờ thành công.");
                } else {
                    FlashUtil.setError(request, error);
                }
                response.sendRedirect(request.getContextPath() + "/owner/bookings");
                return;
            }

            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            if ("confirmCash".equals(action)) {
                error = bookingService.confirmCashPayment(user, bookingId);
            } else if ("complete".equals(action)) {
                error = bookingService.completeBooking(user, bookingId);
            } else if ("cancel".equals(action)) {
                error = bookingService.cancelBooking(user, bookingId, request.getParameter("reason"));
            } else {
                error = "Hành động không hợp lệ.";
            }
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request, "Đã cập nhật lịch đặt.");
            }
            response.sendRedirect(request.getContextPath() + "/owner/bookings");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Dữ liệu không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
