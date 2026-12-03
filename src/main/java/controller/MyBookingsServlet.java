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

/** Danh sach lich dat cua nguoi choi dang dang nhap. */
@WebServlet(name = "MyBookingsServlet", urlPatterns = {"/my-bookings"})
public class MyBookingsServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Booking> lstBooking = Database.getBookingDao().findByUser(user.getId());
            request.setAttribute("lstBooking", lstBooking);
            request.setAttribute("title", "Lich dat cua toi");
            request.getRequestDispatcher("/WEB-INF/views/booking/my-bookings.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
