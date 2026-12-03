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
import model.Field;
import model.User;

/** Tong quan cho chu san: so san, so lich, doanh thu uoc tinh. */
@WebServlet(name = "OwnerDashboardServlet", urlPatterns = {"/owner/dashboard"})
public class OwnerDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Field> lstField = Database.getFieldDao().findByOwner(user.getId());
            List<Booking> lstBooking = Database.getBookingDao().findByOwner(user.getId());
            long revenue = Database.getBookingDao().sumRevenueByOwner(user.getId());
            request.setAttribute("fieldCount", lstField.size());
            request.setAttribute("bookingCount", lstBooking.size());
            request.setAttribute("revenue", revenue);
            request.setAttribute("lstBooking", lstBooking.size() > 5 ? lstBooking.subList(0, 5) : lstBooking);
            request.setAttribute("title", "Tong quan chu san");
            request.getRequestDispatcher("/WEB-INF/views/owner/dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
