package data.impl;

import data.dao.BookingDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Booking;

/** Cai dat BookingDao bang JDBC thuan. */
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

    @Override
    public List<Booking> findActiveByFieldAndDate(int fieldId, Date date) throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE b.field_id = ? AND b.booking_date = ? "
                + "AND b.status IN ('PENDING','CONFIRMED') ORDER BY b.start_time";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, fieldId);
            st.setDate(2, date);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Booking> findByUser(int userId) throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE b.user_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, userId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Booking> findByOwner(int ownerId) throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE f.owner_id = ? ORDER BY b.booking_date DESC, b.start_time DESC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, ownerId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Booking> findAll() throws SQLException {
        List<Booking> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM
                + "ORDER BY b.booking_date DESC, b.start_time DESC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public Booking findById(int id) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "WHERE b.id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, id);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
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
