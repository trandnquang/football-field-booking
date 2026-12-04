package controller;

import config.AppConfig;
import data.dao.Database;
import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.Booking;
import model.Payment;
import model.User;

/**
 * Trang thanh toán.
 * Nếu đã cấu hình SEPAY_MERCHANT_ID -> hiện form SePay Sandbox,
 * SePay sẽ gọi IPN về /payment/sepay-ipn khi có tiền vào.
 * Nếu chưa cấu hình -> hiện nút thanh toán giả lập (MOCK) cho demo.
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/payment"})
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String bookingIdParam = request.getParameter("bookingId");
        if (bookingIdParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã lịch đặt.");
            return;
        }
        try {
            Booking booking = Database.getBookingDao().findById(Integer.parseInt(bookingIdParam));
            if (booking == null || (booking.getUserId() != user.getId() && !user.isAdmin())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy lịch đặt.");
                return;
            }
            Payment payment = Database.getPaymentDao().findByBookingId(booking.getId());
            request.setAttribute("booking", booking);
            request.setAttribute("payment", payment);
            request.setAttribute("lstService", Database.getServiceDao().findByBooking(booking.getId()));
            request.setAttribute("sepayMerchantId", AppConfig.getSepayMerchantId());
            request.setAttribute("title", "Thanh toán");
            request.getRequestDispatcher("/WEB-INF/views/payment/pay.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã lịch không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
