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
import model.User;
import service.BookingService;

/**
 * Nut "Gia lap da thanh toan" o trang thanh toan.
 * Goi cung mot ham confirmMockPayment ma webhook that se goi sau nay.
 */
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
            if (booking == null || (booking.getUserId() != user.getId() && !user.isAdmin())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Khong tim thay lich dat.");
                return;
            }
            bookingService.confirmMockPayment(bookingId);
            request.getSession().setAttribute("flashMessage",
                    "Thanh toan gia lap thanh cong. Lich " + booking.getBookingCode() + " da duoc xac nhan.");
            response.sendRedirect(request.getContextPath() + "/my-bookings");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Ma lich khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
