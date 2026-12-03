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
import java.util.List;
import model.Booking;
import model.User;
import service.BookingService;

/** Lich dat thuoc san cua chu san; nut hoan thanh sau khi da xong. */
@WebServlet(name = "OwnerBookingServlet", urlPatterns = {"/owner/bookings"})
public class OwnerBookingServlet extends HttpServlet {

    private final BookingService bookingService = new BookingService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Booking> lstBooking = Database.getBookingDao().findByOwner(user.getId());
            request.setAttribute("lstBooking", lstBooking);
            request.setAttribute("title", "Lich dat san cua toi");
            request.getRequestDispatcher("/WEB-INF/views/owner/bookings.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            String error = bookingService.completeBooking(user, bookingId);
            if (error != null) {
                request.getSession().setAttribute("flashError", error);
            } else {
                request.getSession().setAttribute("flashMessage", "Da xac nhan lich hoan thanh.");
            }
        } catch (NumberFormatException e) {
            request.getSession().setAttribute("flashError", "Ma lich khong hop le.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        response.sendRedirect(request.getContextPath() + "/owner/bookings");
    }
}
