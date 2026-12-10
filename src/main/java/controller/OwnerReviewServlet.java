package controller;

import data.dao.Database;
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

/** Chủ sân xem và trả lời bình luận trên các sân của mình. */
@WebServlet(name = "OwnerReviewServlet", urlPatterns = {"/owner/reviews"})
public class OwnerReviewServlet extends HttpServlet {

    private final ReviewService reviewService = new ReviewService();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            request.setAttribute("lstReview", Database.getReviewDao().findByOwner(user.getId()));
            request.setAttribute("title", "Đánh giá sân của tôi");
            request.getRequestDispatcher("/WEB-INF/views/owner/reviews.jsp").forward(request, response);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = (User) request.getSession().getAttribute(Constants.SESSION_USER);
        try {
            int reviewId = Integer.parseInt(request.getParameter("reviewId"));
            String error = reviewService.replyReview(user, reviewId, request.getParameter("reply"));
            if (error != null) {
                FlashUtil.setError(request, error);
            } else {
                FlashUtil.setSuccess(request, "Đã trả lời bình luận.");
            }
            String back = request.getParameter("back");
            String safeBack = (back != null && back.startsWith("/") && !back.startsWith("//"))
                    ? back : "/owner/reviews";
            response.sendRedirect(request.getContextPath() + safeBack);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Mã đánh giá không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
