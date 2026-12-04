package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.PriceUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import model.Booking;
import model.Field;
import model.User;

/** Tổng quan kênh chủ sân: số sân, tổng lượt đặt, doanh thu thực nhận, tỷ lệ lấp đầy giờ vàng. */
@WebServlet(name = "OwnerDashboardServlet", urlPatterns = {"/owner/dashboard"})
public class OwnerDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            List<Field> lstField = Database.getFieldDao().findByOwner(user.getId());
            List<Booking> lstBooking = Database.getBookingDao().findByOwner(user.getId());

            // Tính tỷ lệ lấp đầy giờ vàng (17:00-21:00 = 240 phút/ngày/sân) trong 7 ngày gần nhất
            LocalDate fromDate = LocalDate.now().minusDays(6);
            LocalDate toDate = LocalDate.now();
            int bookedPeakMinutes = 0;
            for (Booking b : lstBooking) {
                if (!"CONFIRMED".equals(b.getStatus()) && !"COMPLETED".equals(b.getStatus())) {
                    continue;
                }
                LocalDate d = b.getBookingDate().toLocalDate();
                if (d.isBefore(fromDate) || d.isAfter(toDate)) {
                    continue;
                }
                int s = Math.max(PriceUtil.toMinutes(b.getStartTime()), Constants.PEAK_START_HOUR * 60);
                int e = Math.min(PriceUtil.toMinutes(b.getEndTime()), Constants.PEAK_END_HOUR * 60);
                if (e > s) {
                    bookedPeakMinutes += (e - s);
                }
            }
            int totalPeakMinutes = Math.max(1, lstField.size() * 7 * (Constants.PEAK_END_HOUR - Constants.PEAK_START_HOUR) * 60);
            int peakFillRate = Math.min(100, (int) Math.round(bookedPeakMinutes * 100.0 / totalPeakMinutes));

            request.setAttribute("fieldCount", lstField.size());
            request.setAttribute("bookingCount", lstBooking.size());
            request.setAttribute("revenue", Database.getBookingDao().sumRevenueByOwner(user.getId()));
            request.setAttribute("peakFillRate", peakFillRate);
            request.setAttribute("lstField", lstField);
            request.setAttribute("title", "Kênh chủ sân");
            request.getRequestDispatcher("/WEB-INF/views/owner/dashboard.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
