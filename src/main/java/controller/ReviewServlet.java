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
import service.ReviewService;

/** Người chơi viết đánh giá cho lịch đã đá xong. */
@WebServlet(name = "ReviewServlet", urlPatterns = {"/review/create"})
public class ReviewServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewService();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        String back = request.getParameter("back");
        try {
            int bookingId = Integer.parseInt(request.getParameter("bookingId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String error = reviewService.createReview(user, bookingId, rating,
                    request.getParameter("comment"));
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request, "Cảm ơn bạn đã đánh giá sân!");
            }
        } catch (NumberFormatException e) {
            FlashUtil.setError(request, "Dữ liệu đánh giá không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        String safeBack = (back != null && back.startsWith("/") && !back.startsWith("//"))
                ? back : "/my-bookings";
        response.sendRedirect(request.getContextPath() + safeBack);
    }
}
