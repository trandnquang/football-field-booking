package controller;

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
 * Trang thanh toan gia lap (MVP).
 * Hien QR VietQR mau va thong tin chuyen khoan gia lap.
 * Sau MVP se thay bang SePay Sandbox (form + IPN Servlet).
 */
@WebServlet(name = "PaymentServlet", urlPatterns = {"/payment"})
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String bookingIdParam = request.getParameter("bookingId");
        if (bookingIdParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thieu ma lich dat.");
            return;
        }
        try {
            Booking booking = Database.getBookingDao().findById(Integer.parseInt(bookingIdParam));
            if (booking == null || (booking.getUserId() != user.getId() && !user.isAdmin())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Khong tim thay lich dat.");
                return;
            }
            Payment payment = Database.getPaymentDao().findByBookingId(booking.getId());
            request.setAttribute("booking", booking);
            request.setAttribute("payment", payment);
            request.setAttribute("title", "Thanh toan");
            request.getRequestDispatcher("/WEB-INF/views/payment/mock.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Ma lich khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
