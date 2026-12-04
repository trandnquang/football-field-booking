package data.dao;

import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.util.List;
import model.Booking;
import model.BookingServiceItem;
import model.Payment;

/** Interface truy cập bảng bookings. Cài đặt ở data.impl.BookingImpl. */
public interface BookingDao {

    /** Các lịch đang giữ chỗ (PENDING/CONFIRMED) của một sân trong một ngày. */
    List<Booking> findActiveByFieldAndDate(int fieldId, Date date) throws SQLException;

    List<Booking> findByUser(int userId) throws SQLException;

    List<Booking> findByOwner(int ownerId) throws SQLException;

    List<Booking> findAll() throws SQLException;

    Booking findById(int id) throws SQLException;

    /** Lịch đã đá xong (COMPLETED) của một người chơi tại một sân — điều kiện để viết review. */
    List<Booking> findCompletedByUserAndField(int userId, int fieldId) throws SQLException;

    int insert(Booking booking) throws SQLException;

    /**
     * Chèn đơn đặt sân + dịch vụ đi kèm + thanh toán trong một JDBC Transaction
     * có khóa hàng (SELECT ... FOR UPDATE) để chống trùng lịch tuyệt đối.
     */
    int insertTransactional(Booking booking, List<BookingServiceItem> services, Payment payment)
            throws SQLException;

    /**
     * Đặt cố định nhiều tuần trong cùng một JDBC Transaction (all-or-nothing):
     * kiểm tra trùng tất cả các tuần trước, nếu hợp lệ mới chèn toàn bộ.
     */
    void insertRecurringTransactional(List<Booking> bookings, List<BookingServiceItem> services,
                                      String paymentMethod) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    void updateBookingCode(int id, String bookingCode) throws SQLException;

    /** Đổi lịch: cập nhật ngày/giờ và tổng tiền mới. */
    void updateSchedule(int id, Date date, Time start, Time end, int totalPrice) throws SQLException;

    /** Đổi lịch trong JDBC Transaction có khóa hàng để chống trùng lịch đồng thời. */
    void updateScheduleTransactional(int bookingId, int fieldId, Date date, Time start, Time end,
                                     int totalPrice) throws SQLException;

    /** Xác nhận thanh toán + chuyển trạng thái booking sang CONFIRMED trong một Transaction. */
    void confirmPaymentTransactional(int bookingId, int paymentId, String transactionId)
            throws SQLException;

    int countAll() throws SQLException;

    /** Tổng doanh thu từ các lịch CONFIRMED/COMPLETED. */
    long sumRevenue() throws SQLException;

    long sumRevenueByOwner(int ownerId) throws SQLException;
}
