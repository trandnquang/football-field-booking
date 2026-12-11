package service;

import data.dao.BookingDao;
import data.dao.Database;
import data.dao.FieldDao;
import data.dao.ReviewDao;
import java.sql.SQLException;
import model.Booking;
import model.Review;
import model.User;

/**
 * Nghiệp vụ đánh giá sân.
 * Chỉ người chơi có lịch COMPLETED tại sân mới viết được review,
 * mỗi lịch đúng 1 review. Review hiển thị công khai cho người ngoài đọc.
 * Chủ sân trả lời được bình luận; Admin ẩn được review vi phạm.
 */
public class ReviewService {

    private final ReviewDao reviewDao = Database.getReviewDao();
    private final BookingDao bookingDao = Database.getBookingDao();
    private final FieldDao fieldDao = Database.getFieldDao();

    /**
     * Tạo review cho một lịch đã đá xong.
     * Trả về lỗi tiếng Việt, hoặc null nếu thành công.
     */
    public String createReview(User user, int bookingId, int rating, String comment) throws SQLException {
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null || booking.getUserId() != user.getId()) {
            return "Không tìm thấy lịch đặt của bạn.";
        }
        if (!"COMPLETED".equals(booking.getStatus())) {
            return "Chỉ đánh giá được sau khi đã đá xong.";
        }
        if (rating < 1 || rating > 5) {
            return "Điểm đánh giá phải từ 1 đến 5 sao.";
        }
        if (reviewDao.findByBookingId(bookingId) != null) {
            return "Lịch này đã được đánh giá rồi.";
        }
        Review review = new Review();
        review.setBookingId(bookingId);
        review.setUserId(user.getId());
        review.setFieldId(booking.getFieldId());
        review.setRating(rating);
        review.setComment(comment == null ? "" : comment.trim());
        // Chèn đánh giá + tính lại avg_rating & review_count của sân trong cùng 1
        // transaction
        reviewDao.insertAndRefreshRatingTransactional(review);
        return null;
    }

    /** Chủ sân trả lời bình luận trên sân của mình. */
    public String replyReview(User owner, int reviewId, String reply) throws SQLException {
        // Tìm review qua danh sách của chủ sân để chắc chắn đúng sân của mình
        for (Review r : reviewDao.findByOwner(owner.getId())) {
            if (r.getId() == reviewId) {
                if (reply == null || reply.isBlank()) {
                    return "Vui lòng nhập nội dung trả lời.";
                }
                reviewDao.updateOwnerReply(reviewId, reply.trim());
                return null;
            }
        }
        return "Không tìm thấy bình luận thuộc sân của bạn.";
    }

    /**
     * Admin ẩn/hiện review và cập nhật lại điểm trung bình của sân trong cùng
     * transaction.
     */
    public String setReviewStatus(int reviewId, String status) throws SQLException {
        for (Review r : reviewDao.findAll()) {
            if (r.getId() == reviewId) {
                reviewDao.updateStatusAndRefreshRatingTransactional(reviewId, r.getFieldId(), status);
                return null;
            }
        }
        return "Không tìm thấy đánh giá.";
    }

    /** Tính lại avg_rating + review_count cho sân từ các review đang hiển thị. */
    public void refreshFieldRating(int fieldId) throws SQLException {
        double[] stats = reviewDao.ratingStats(fieldId);
        double avg = Math.round(stats[0] * 10) / 10.0; // làm tròn 1 chữ số thập phân
        fieldDao.updateRatingStats(fieldId, avg, (int) stats[1]);
    }

    /** Người dùng này có lịch COMPLETED nào tại sân chưa được đánh giá không? */
    public Booking findReviewableBooking(User user, int fieldId) throws SQLException {
        if (user == null) {
            return null;
        }
        for (Booking b : bookingDao.findCompletedByUserAndField(user.getId(), fieldId)) {
            if (reviewDao.findByBookingId(b.getId()) == null) {
                return b;
            }
        }
        return null;
    }
}
