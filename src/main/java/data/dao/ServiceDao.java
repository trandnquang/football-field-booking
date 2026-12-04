package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.BookingServiceItem;
import model.ServiceItem;

/**
 * Interface truy cập bảng services + booking_services.
 * Cài đặt ở data.impl.ServiceImpl.
 */
public interface ServiceDao {

    /** Dịch vụ đang bán của một sân (hiển thị ở form đặt sân). */
    List<ServiceItem> findActiveByField(int fieldId) throws SQLException;

    /** Toàn bộ dịch vụ của một sân (trang quản lý của chủ sân). */
    List<ServiceItem> findByField(int fieldId) throws SQLException;

    ServiceItem findById(int id) throws SQLException;

    int insert(ServiceItem service) throws SQLException;

    void update(ServiceItem service) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    /** Gắn một dịch vụ vào lịch đặt, lưu giá tại thời điểm đặt. */
    void insertBookingService(BookingServiceItem item) throws SQLException;

    /** Các dịch vụ đã chọn của một lịch đặt. */
    List<BookingServiceItem> findByBooking(int bookingId) throws SQLException;
}
