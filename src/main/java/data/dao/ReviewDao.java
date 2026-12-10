package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.Review;

/** Interface truy cập bảng reviews. Cài đặt ở data.impl.ReviewImpl. */
public interface ReviewDao {

    /** Review hiển thị công khai của một sân, mới nhất trước (có thể lọc theo số sao 1..5). */
    List<Review> findVisibleByField(int fieldId, int offset, int limit) throws SQLException;

    List<Review> findVisibleByField(int fieldId, Integer rating, int offset, int limit) throws SQLException;

    /** Review của một lịch đặt (mỗi lịch tối đa 1 review). */
    Review findByBookingId(int bookingId) throws SQLException;

    /** Toàn bộ review (cho Admin kiểm duyệt). */
    List<Review> findAll() throws SQLException;

    /** Review thuộc các sân của một chủ sân (để chủ sân trả lời). */
    List<Review> findByOwner(int ownerId) throws SQLException;

    int insert(Review review) throws SQLException;

    /**
     * Chèn đánh giá mới và tính lại avg_rating, review_count của bảng fields
     * trong cùng một JDBC Transaction (setAutoCommit(false)).
     */
    int insertAndRefreshRatingTransactional(Review review) throws SQLException;

    void updateOwnerReply(int id, String reply) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    /** Cập nhật trạng thái review (VISIBLE/HIDDEN) và tính lại rating sân trong 1 Transaction. */
    void updateStatusAndRefreshRatingTransactional(int reviewId, int fieldId, String status) throws SQLException;

    /** Điểm trung bình và số review đang hiển thị của một sân: [avg, count]. */
    double[] ratingStats(int fieldId) throws SQLException;
}
