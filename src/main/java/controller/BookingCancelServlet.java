package controller;

import data.utils.Constants;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import service.BookingService;

/** Hủy lịch đặt (tiền hoàn theo chính sách 12h/6h, xem BookingService). */
@WebServlet(name = "BookingCancelServlet", urlPatterns = {"/booking/cancel"})
public class BookingCancelServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String back = request.getParameter("back");
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String error = bookingService.cancelBooking(user, bookingId);
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request,
                        "Đã hủy lịch. Tiền hoàn (nếu có) được ghi nhận theo chính sách 12h/6h.");
            }
        } catch (NumberFormatException e) {
            FlashUtil.setError(request, "Mã lịch không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        String safeBack = (back != null && back.startsWith("/") && !back.startsWith("//"))
                ? back : "/my-bookings";
        response.sendRedirect(request.getContextPath() + safeBack);
    }
}
