package data.impl;

import data.dao.ServiceDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.BookingServiceItem;
import model.ServiceItem;

/** Cài đặt ServiceDao bằng JDBC thuần. */
public class ServiceImpl implements ServiceDao {

    private ServiceItem mapRow(ResultSet rs) throws SQLException {
        return new ServiceItem(
                rs.getInt("id"),
                rs.getInt("field_id"),
                rs.getString("name"),
                rs.getInt("price"),
                rs.getString("status"));
    }

    private List<ServiceItem> queryList(String sql, Object... params) throws SQLException {
        List<ServiceItem> list = new ArrayList<>();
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
    public List<ServiceItem> findActiveByField(int fieldId) throws SQLException {
        return queryList("SELECT id, field_id, name, price, status FROM services "
                + "WHERE field_id = ? AND status = 'ACTIVE' ORDER BY id", fieldId);
    }

    @Override
    public List<ServiceItem> findByField(int fieldId) throws SQLException {
        return queryList("SELECT id, field_id, name, price, status FROM services "
                + "WHERE field_id = ? ORDER BY id", fieldId);
    }

    @Override
    public ServiceItem findById(int id) throws SQLException {
        List<ServiceItem> list = queryList(
                "SELECT id, field_id, name, price, status FROM services WHERE id = ?", id);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public int insert(ServiceItem service) throws SQLException {
        String sql = "INSERT INTO services(field_id, name, price, status) VALUES(?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setInt(1, service.getFieldId());
            st.setString(2, service.getName());
            st.setInt(3, service.getPrice());
            st.setString(4, service.getStatus());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public void update(ServiceItem service) throws SQLException {
        String sql = "UPDATE services SET name = ?, price = ?, status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, service.getName());
            st.setInt(2, service.getPrice());
            st.setString(3, service.getStatus());
            st.setInt(4, service.getId());
            st.executeUpdate();
        }
    }

    @Override
    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE services SET status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, status);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void insertBookingService(BookingServiceItem item) throws SQLException {
        String sql = "INSERT INTO booking_services(booking_id, service_id, quantity, price_snapshot) "
                + "VALUES(?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, item.getBookingId());
            st.setInt(2, item.getServiceId());
            st.setInt(3, item.getQuantity());
            st.setInt(4, item.getPriceSnapshot());
            st.executeUpdate();
        }
    }

    @Override
    public List<BookingServiceItem> findByBooking(int bookingId) throws SQLException {
        List<BookingServiceItem> list = new ArrayList<>();
        String sql = "SELECT bs.booking_id, bs.service_id, s.name AS service_name, "
                + "bs.quantity, bs.price_snapshot FROM booking_services bs "
                + "JOIN services s ON s.id = bs.service_id WHERE bs.booking_id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, bookingId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(new BookingServiceItem(
                            rs.getInt("booking_id"),
                            rs.getInt("service_id"),
                            rs.getString("service_name"),
                            rs.getInt("quantity"),
                            rs.getInt("price_snapshot")));
                }
            }
        }
        return list;
    }
}
