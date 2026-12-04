package data.impl;

import data.dao.BookingDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Time;
import java.util.ArrayList;
import java.util.List;
import model.Booking;
import model.BookingServiceItem;
import model.Payment;

/** Cài đặt BookingDao bằng JDBC thuần. */
public class BookingImpl implements BookingDao {

    private static final String COLUMNS = "b.id, b.booking_code, b.user_id, u.full_name AS user_name, "
            + "b.field_id, f.name AS field_name, b.booking_date, b.start_time, b.end_time, "
            + "b.total_price, b.status, b.note";
    private static final String FROM = " FROM bookings b "
            + "JOIN users u ON u.id = b.user_id JOIN fields f ON f.id = b.field_id ";

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking b = new Booking(
                rs.getInt("id"),
                rs.getString("booking_code"),
                rs.getInt("user_id"),
                rs.getInt("field_id"),
                rs.getDate("booking_date"),
                rs.getTime("start_time"),
                rs.getTime("end_time"),
                rs.getInt("total_price"),
                rs.getString("status"),
                rs.getString("note"));
        b.setUserName(rs.getString("user_name"));
        b.setFieldName(rs.getString("field_name"));
        return b;
    }

    private List<Booking> queryList(String sql, Object... params) throws SQLException {
        List<Booking> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                st.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Booking> findActiveByFieldAndDate(int fieldId, Date date) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE b.field_id = ? AND b.booking_date = ? "
                + "AND b.status IN ('PENDING','CONFIRMED') ORDER BY b.start_time";
        return queryList(sql, fieldId, date);
    }

    @Override
    public List<Booking> findByUser(int userId) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE b.user_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        return queryList(sql, userId);
    }

    @Override
    public List<Booking> findByOwner(int ownerId) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE f.owner_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        return queryList(sql, ownerId);
    }

    @Override
    public List<Booking> findAll() throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "ORDER BY b.booking_date DESC, b.start_time DESC";
        return queryList(sql);
    }

    @Override
    public Booking findById(int id) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "WHERE b.id = ?";
        List<Booking> list = queryList(sql, id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<Booking> findCompletedByUserAndField(int userId, int fieldId) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE b.user_id = ? AND b.field_id = ? AND b.status = 'COMPLETED' "
                + "ORDER BY b.booking_date DESC";
        return queryList(sql, userId, fieldId);
    }

    @Override
    public int insert(Booking booking) throws SQLException {
        String sql = "INSERT INTO bookings(booking_code, user_id, field_id, booking_date, "
                + "start_time, end_time, total_price, status, note) VALUES(?,?,?,?,?,?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setString(1, booking.getBookingCode());
            st.setInt(2, booking.getUserId());
            st.setInt(3, booking.getFieldId());
            st.setDate(4, booking.getBookingDate());
            st.setTime(5, booking.getStartTime());
            st.setTime(6, booking.getEndTime());
            st.setInt(7, booking.getTotalPrice());
            st.setString(8, booking.getStatus());
            st.setString(9, booking.getNote());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /**
     * Khóa bản ghi sân (SELECT ... FOR UPDATE) trong transaction hiện tại.
     * Nhờ khóa hàng trên bảng fields, hai request đặt cùng 1 sân cùng lúc
     * sẽ phải tuần tự hóa tại đây, loại bỏ hoàn toàn race condition trùng lịch.
     */
    private void lockFieldRow(Connection con, int fieldId) throws SQLException {
        String sql = "SELECT id FROM fields WHERE id = ? FOR UPDATE";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, fieldId);
            try (ResultSet rs = st.executeQuery()) {
                if (!rs.next()) {
                    throw new IllegalArgumentException("Không tìm thấy sân.");
                }
            }
        }
    }

    /**
     * Kiểm tra khung giờ có bị trùng với lịch đang giữ chỗ (PENDING/CONFIRMED)
     * trong cùng transaction (kèm FOR UPDATE để khóa các dòng liên quan).
     * Trả về chuỗi giờ trùng (ví dụ "17:00-18:00"), hoặc null nếu trống.
     */
    private String findOverlapRange(Connection con, int fieldId, Date date,
                                    Time start, Time end, int excludeBookingId) throws SQLException {
        String sql = "SELECT start_time, end_time FROM bookings "
                + "WHERE field_id = ? AND booking_date = ? "
                + "AND status IN ('PENDING','CONFIRMED') AND id <> ? "
                + "AND start_time < ? AND end_time > ? LIMIT 1 FOR UPDATE";
        try (PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, fieldId);
            st.setDate(2, date);
            st.setInt(3, excludeBookingId);
            st.setTime(4, end);
            st.setTime(5, start);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return rs.getTime("start_time").toString().substring(0, 5)
                            + "-" + rs.getTime("end_time").toString().substring(0, 5);
                }
            }
        }
        return null;
    }

    /** Chèn 1 đơn đặt + cập nhật mã SANxxxx + dịch vụ + payment trên cùng Connection transaction. */
    private int insertBookingWithDetails(Connection con, Booking booking,
                                           List<BookingServiceItem> services, Payment payment)
            throws SQLException {
        String insertSql = "INSERT INTO bookings(booking_code, user_id, field_id, booking_date, "
                + "start_time, end_time, total_price, status, note) VALUES(?,?,?,?,?,?,?,?,?)";
        int id = 0;
        try (PreparedStatement st = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
            st.setString(1, booking.getBookingCode());
            st.setInt(2, booking.getUserId());
            st.setInt(3, booking.getFieldId());
            st.setDate(4, booking.getBookingDate());
            st.setTime(5, booking.getStartTime());
            st.setTime(6, booking.getEndTime());
            st.setInt(7, booking.getTotalPrice());
            st.setString(8, booking.getStatus());
            st.setString(9, booking.getNote());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                if (rs.next()) {
                    id = rs.getInt(1);
                }
            }
        }
        if (id <= 0) {
            throw new SQLException("Không thể tạo mã lịch đặt sân.");
        }
        // Tạo mã đặt dễ đọc: SAN + (1000 + id) ngay trong transaction
        String code = "SAN" + (1000 + id);
        try (PreparedStatement st = con.prepareStatement(
                "UPDATE bookings SET booking_code = ? WHERE id = ?")) {
            st.setString(1, code);
            st.setInt(2, id);
            st.executeUpdate();
        }
        booking.setId(id);
        booking.setBookingCode(code);

        if (services != null && !services.isEmpty()) {
            String bsSql = "INSERT INTO booking_services(booking_id, service_id, quantity, price_snapshot) "
                    + "VALUES(?,?,?,?)";
            try (PreparedStatement st = con.prepareStatement(bsSql)) {
                for (BookingServiceItem item : services) {
                    st.setInt(1, id);
                    st.setInt(2, item.getServiceId());
                    st.setInt(3, item.getQuantity());
                    st.setInt(4, item.getPriceSnapshot());
                    st.addBatch();
                }
                st.executeBatch();
            }
        }

        if (payment != null) {
            String paySql = "INSERT INTO payments(booking_id, amount, method, status, transaction_id) "
                    + "VALUES(?,?,?,?,?)";
            try (PreparedStatement st = con.prepareStatement(paySql)) {
                st.setInt(1, id);
                st.setInt(2, payment.getAmount());
                st.setString(3, payment.getMethod());
                st.setString(4, payment.getStatus());
                st.setString(5, payment.getTransactionId());
                st.executeUpdate();
            }
        }
        return id;
    }

    private void rollbackQuietly(Connection con) {
        if (con != null) {
            try {
                con.rollback();
            } catch (SQLException ignored) {
                // Giữ nguyên exception gốc khi rollback thất bại
            }
        }
    }

    private void restoreAutoCommitQuietly(Connection con) {
        if (con != null) {
            try {
                con.setAutoCommit(true);
            } catch (SQLException ignored) {
                // Connection sắp được đóng bởi try-with-resources
            }
        }
    }

    @Override
    public int insertTransactional(Booking booking, List<BookingServiceItem> services, Payment payment)
            throws SQLException {
        try (Connection con = MySQLDriver.getConnection()) {
            // Bắt đầu transaction: tắt auto-commit để kiểm tra trùng + chèn đơn là bất khả phân
            con.setAutoCommit(false);
            try {
                lockFieldRow(con, booking.getFieldId());
                String overlap = findOverlapRange(con, booking.getFieldId(), booking.getBookingDate(),
                        booking.getStartTime(), booking.getEndTime(), 0);
                if (overlap != null) {
                    throw new IllegalArgumentException("Khung giờ này đã có người đặt ("
                            + overlap + "). Vui lòng chọn giờ khác.");
                }
                int id = insertBookingWithDetails(con, booking, services, payment);
                con.commit();
                return id;
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(con);
                throw e;
            } finally {
                restoreAutoCommitQuietly(con);
            }
        }
    }

    @Override
    public void insertRecurringTransactional(List<Booking> bookings, List<BookingServiceItem> services,
                                             String paymentMethod) throws SQLException {
        if (bookings == null || bookings.isEmpty()) {
            return;
        }
        try (Connection con = MySQLDriver.getConnection()) {
            // Bọc toàn bộ N tuần trong 1 transaction: chỉ cần 1 tuần trùng là rollback tất cả
            con.setAutoCommit(false);
            try {
                int fieldId = bookings.get(0).getFieldId();
                lockFieldRow(con, fieldId);

                List<String> conflicts = new ArrayList<>();
                for (Booking b : bookings) {
                    String overlap = findOverlapRange(con, b.getFieldId(), b.getBookingDate(),
                            b.getStartTime(), b.getEndTime(), 0);
                    if (overlap != null) {
                        conflicts.add(b.getBookingDate() + " (trùng " + overlap + ")");
                    }
                }
                if (!conflicts.isEmpty()) {
                    throw new IllegalArgumentException("Không đặt được các buổi: "
                            + String.join("; ", conflicts));
                }

                for (Booking b : bookings) {
                    Payment pay = new Payment(0, 0, b.getTotalPrice(), paymentMethod, "UNPAID", null);
                    insertBookingWithDetails(con, b, services, pay);
                }
                con.commit();
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(con);
                throw e;
            } finally {
                restoreAutoCommitQuietly(con);
            }
        }
    }

    @Override
    public void updateScheduleTransactional(int bookingId, int fieldId, Date date, Time start, Time end,
                                            int totalPrice) throws SQLException {
        try (Connection con = MySQLDriver.getConnection()) {
            con.setAutoCommit(false);
            try {
                lockFieldRow(con, fieldId);
                String overlap = findOverlapRange(con, fieldId, date, start, end, bookingId);
                if (overlap != null) {
                    throw new IllegalArgumentException("Khung giờ mới đã có người đặt ("
                            + overlap + "). Vui lòng chọn giờ khác.");
                }
                String sql = "UPDATE bookings SET booking_date = ?, start_time = ?, end_time = ?, "
                        + "total_price = ? WHERE id = ?";
                try (PreparedStatement st = con.prepareStatement(sql)) {
                    st.setDate(1, date);
                    st.setTime(2, start);
                    st.setTime(3, end);
                    st.setInt(4, totalPrice);
                    st.setInt(5, bookingId);
                    st.executeUpdate();
                }
                con.commit();
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(con);
                throw e;
            } finally {
                restoreAutoCommitQuietly(con);
            }
        }
    }

    @Override
    public void confirmPaymentTransactional(int bookingId, int paymentId, String transactionId)
            throws SQLException {
        try (Connection con = MySQLDriver.getConnection()) {
            con.setAutoCommit(false);
            try {
                if (paymentId > 0) {
                    String paySql = "UPDATE payments SET status = 'PAID', transaction_id = ?, paid_at = NOW() "
                            + "WHERE id = ? AND status = 'UNPAID'";
                    try (PreparedStatement st = con.prepareStatement(paySql)) {
                        st.setString(1, transactionId);
                        st.setInt(2, paymentId);
                        st.executeUpdate();
                    }
                }
                String bookingSql = "UPDATE bookings SET status = 'CONFIRMED' WHERE id = ? AND status = 'PENDING'";
                try (PreparedStatement st = con.prepareStatement(bookingSql)) {
                    st.setInt(1, bookingId);
                    st.executeUpdate();
                }
                con.commit();
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(con);
                throw e;
            } finally {
                restoreAutoCommitQuietly(con);
            }
        }
    }

    @Override
    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE bookings SET status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, status);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void updateBookingCode(int id, String bookingCode) throws SQLException {
        String sql = "UPDATE bookings SET booking_code = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, bookingCode);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void updateSchedule(int id, Date date, Time start, Time end, int totalPrice) throws SQLException {
        String sql = "UPDATE bookings SET booking_date = ?, start_time = ?, end_time = ?, "
                + "total_price = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setDate(1, date);
            st.setTime(2, start);
            st.setTime(3, end);
            st.setInt(4, totalPrice);
            st.setInt(5, id);
            st.executeUpdate();
        }
    }

    @Override
    public int countAll() throws SQLException {
        String sql = "SELECT COUNT(*) FROM bookings";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    @Override
    public long sumRevenue() throws SQLException {
        String sql = "SELECT COALESCE(SUM(total_price),0) FROM bookings "
                + "WHERE status IN ('CONFIRMED','COMPLETED')";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0;
        }
    }

    @Override
    public long sumRevenueByOwner(int ownerId) throws SQLException {
        String sql = "SELECT COALESCE(SUM(b.total_price),0) FROM bookings b "
                + "JOIN fields f ON f.id = b.field_id "
                + "WHERE f.owner_id = ? AND b.status IN ('CONFIRMED','COMPLETED')";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, ownerId);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0;
            }
        }
    }
}
