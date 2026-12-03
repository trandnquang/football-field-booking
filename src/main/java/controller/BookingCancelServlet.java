package controller;

import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import model.User;
import service.BookingService;

/** Huy lich dat (POST). Quyen huy do BookingService kiem tra. */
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
                request.getSession().setAttribute("flashError", error);
            } else {
                request.getSession().setAttribute("flashMessage", "Da huy lich dat.");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("flashError", "Ma lich khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        String target = (back != null && back.startsWith("/")) ? back : "/my-bookings";
        response.sendRedirect(request.getContextPath() + target);
    }
}
