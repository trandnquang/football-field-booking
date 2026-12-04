package controller;

import data.dao.Database;
import data.utils.FlashUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import service.ReviewService;

/** Admin kiểm duyệt đánh giá: ẩn/hiện review vi phạm. */
@WebServlet(name = "AdminReviewServlet", urlPatterns = {"/admin/reviews"})
public class AdminReviewServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("lstReview", Database.getReviewDao().findAll());
            request.setAttribute("title", "Kiểm duyệt đánh giá");
            request.getRequestDispatcher("/WEB-INF/views/admin/reviews.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            String action = request.getParameter("action");
            String error = null;
            if ("hide".equals(action)) {
                error = reviewService.setReviewStatus(reviewId, "HIDDEN");
            } else if ("show".equals(action)) {
                error = reviewService.setReviewStatus(reviewId, "VISIBLE");
            }
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request, "Đã cập nhật đánh giá.");
            }
            response.sendRedirect(request.getContextPath() + "/admin/reviews");
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã đánh giá không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
