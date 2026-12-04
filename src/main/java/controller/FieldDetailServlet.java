package controller;

import data.dao.Database;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;
import model.Booking;
import model.Field;
import model.Review;
import model.ServiceItem;
import model.User;
import service.ReviewService;

/**
 * Chi tiết sân: thông tin, lưới ô giờ theo ngày, dịch vụ đi kèm,
 * đánh giá công khai (người chưa đăng nhập vẫn xem được).
 */
@WebServlet(name = "FieldDetailServlet", urlPatterns = {"/fields/detail"})
public class FieldDetailServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu mã sân.");
            return;
        }
        try {
            int fieldId = Integer.parseInt(idParam);
            Field field = Database.getFieldDao().findById(fieldId);
            if (field == null || !"APPROVED".equals(field.getApprovalStatus())) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy sân.");
                return;
            }
            Date date = DateTimeUtil.parseDate(request.getParameter("date"));
            if (date == null) {
                date = Date.valueOf(LocalDate.now());
            }
            List<Booking> lstBooked = Database.getBookingDao().findActiveByFieldAndDate(fieldId, date);
            List<ServiceItem> lstService = Database.getServiceDao().findActiveByField(fieldId);
            List<Review> lstReview = Database.getReviewDao().findVisibleByField(fieldId, 0, 10);

            // Nếu người chơi có lịch đã đá xong chưa đánh giá -> hiện form viết review
            User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
            Booking reviewable = reviewService.findReviewableBooking(user, fieldId);

            request.setAttribute("field", field);
            request.setAttribute("date", date.toString());
            request.setAttribute("today", LocalDate.now().toString());
            request.setAttribute("lstBooked", lstBooked);
            request.setAttribute("lstService", lstService);
            request.setAttribute("lstReview", lstReview);
            request.setAttribute("reviewableBooking", reviewable);
            request.setAttribute("title", field.getName());
            request.getRequestDispatcher("/WEB-INF/views/field/detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã sân không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
