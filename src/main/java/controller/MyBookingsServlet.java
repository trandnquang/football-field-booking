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
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Booking;
import model.Payment;
import model.User;
import service.BookingService;

/**
 * Lịch đặt của tôi: xem trạng thái, thanh toán, hủy (kèm tiền hoàn dự kiến),
 * đổi lịch (trên 6 tiếng), viết review.
 */
@WebServlet(name = "MyBookingsServlet", urlPatterns = {"/my-bookings"})
public class MyBookingsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Booking> lstBooking = Database.getBookingDao().findByUser(user.getId());
            Map<Integer, Boolean> reviewed = new HashMap<>();
            Map<Integer, Boolean> canRescheduleMap = new HashMap<>();
            Map<Integer, Integer> refundAmountMap = new HashMap<>();
            Map<Integer, Integer> refundPercentMap = new HashMap<>();

            for (Booking b : lstBooking) {
                if ("COMPLETED".equals(b.getStatus())) {
                    reviewed.put(b.getId(),
                            Database.getReviewDao().findByBookingId(b.getId()) != null);
                }
                if ("PENDING".equals(b.getStatus()) || "CONFIRMED".equals(b.getStatus())) {
                    double hours = DateTimeUtil.hoursUntil(b.getBookingDate(), b.getStartTime());
                    canRescheduleMap.put(b.getId(), hours > Constants.RESCHEDULE_BEFORE_HOURS);

                    // Tính trước số tiền cọc được hoàn theo chính sách 12h/6h để hiển thị trên Modal hủy
                    Payment payment = Database.getPaymentDao().findByBookingId(b.getId());
                    int paidAmount = (payment != null && "PAID".equals(payment.getStatus())) ? payment.getAmount() : 0;
                    int refund = BookingService.calculateRefund(paidAmount, hours);
                    int percent = hours >= Constants.REFUND_FULL_HOURS ? 100
                            : (hours >= Constants.REFUND_HALF_HOURS ? 50 : 0);
                    refundAmountMap.put(b.getId(), refund);
                    refundPercentMap.put(b.getId(), percent);
                }
            }
            request.setAttribute("lstBooking", lstBooking);
            request.setAttribute("reviewedMap", reviewed);
            request.setAttribute("canRescheduleMap", canRescheduleMap);
            request.setAttribute("refundAmountMap", refundAmountMap);
            request.setAttribute("refundPercentMap", refundPercentMap);
            request.setAttribute("title", "Lịch của tôi");
            request.getRequestDispatcher("/WEB-INF/views/booking/my-bookings.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
