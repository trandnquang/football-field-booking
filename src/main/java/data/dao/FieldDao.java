package data.dao;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import model.Field;

/** Interface truy cập bảng fields. Cài đặt ở data.impl.FieldImpl. */
public interface FieldDao {

    /**
     * Tìm sân đã duyệt hiển thị công khai, có lọc và phân trang.
     * Tham số nào null/rỗng thì bỏ qua điều kiện lọc đó.
     * sort: "newest" (mới nhất), "priceAsc", "priceDesc", "rating" (điểm cao).
     */
    List<Field> searchApproved(String keyword, Integer size, String district, String city,
                               Integer maxPrice, Double minRating, String sort,
                               int offset, int limit) throws SQLException;

    /** Đếm tổng số sân khớp bộ lọc (để tính số trang). */
    int countApproved(String keyword, Integer size, String district, String city,
                      Integer maxPrice, Double minRating) throws SQLException;

    /** Sân đã duyệt, không phân trang (dùng cho trang chủ/chatbot). */
    List<Field> findApproved(String keyword, Integer size, String city) throws SQLException;

    /** Sân được đánh giá cao nhất (trang chủ). */
    List<Field> findTopRated(int limit) throws SQLException;

    List<Field> findAll() throws SQLException;

    List<Field> findByOwner(int ownerId) throws SQLException;

    List<Field> findByApprovalStatus(String approvalStatus) throws SQLException;

    Field findById(int id) throws SQLException;

    int insert(Field field) throws SQLException;

    void update(Field field) throws SQLException;

    void updateApprovalStatus(int id, String approvalStatus) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    /** Cập nhật điểm trung bình + số lượt đánh giá sau khi có review mới/ẩn review. */
    void updateRatingStats(int fieldId, double avgRating, int reviewCount) throws SQLException;

    /** Lấy bản đồ Thành phố -> Danh sách Quận/Huyện (đã duyệt & đang hoạt động) cho bộ lọc. */
    Map<String, List<String>> findCityDistrictMap() throws SQLException;
}
