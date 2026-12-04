package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.Booking;
import model.User;
import service.BookingService;

/** Xác nhận thanh toán giả lập (chỉ dùng khi chưa cấu hình SePay). */
@WebServlet(name = "MockConfirmServlet", urlPatterns = {"/payment/mock-confirm"})
public class MockConfirmServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            Booking booking = Database.getBookingDao().findById(bookingId);
            String error = bookingService.confirmMockPayment(user, bookingId);
            if (error != null) {
                if (booking == null) {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, error);
                    return;
                }
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request,
                        "Thanh toán thành công! Lịch " + booking.getBookingCode() + " đã được xác nhận.");
            }
            response.sendRedirect(request.getContextPath() + "/my-bookings");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã lịch không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
