package data.dao;

import java.sql.Date;
import java.sql.SQLException;
import java.util.List;
import model.Booking;

/** Interface truy cap bang bookings. Cai dat o data.impl.BookingImpl. */
public interface BookingDao {

    /** Cac lich dang giu cho (PENDING/CONFIRMED) cua mot san trong mot ngay. */
    List<Booking> findActiveByFieldAndDate(int fieldId, Date date) throws SQLException;

    List<Booking> findByUser(int userId) throws SQLException;

    List<Booking> findByOwner(int ownerId) throws SQLException;

    List<Booking> findAll() throws SQLException;

    Booking findById(int id) throws SQLException;

    int insert(Booking booking) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;

    void updateBookingCode(int id, String bookingCode) throws SQLException;

    int countAll() throws SQLException;

    /** Tong doanh thu tu cac lich CONFIRMED/COMPLETED. */
    long sumRevenue() throws SQLException;

    long sumRevenueByOwner(int ownerId) throws SQLException;
}
