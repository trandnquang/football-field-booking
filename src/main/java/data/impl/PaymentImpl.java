package data.impl;

import data.dao.PaymentDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import model.Payment;

/** Cai dat PaymentDao bang JDBC thuan. */
public class PaymentImpl implements PaymentDao {

    @Override
    public int insert(Payment payment) throws SQLException {
        String sql = "INSERT INTO payments(booking_id, amount, method, status, transaction_id) "
                + "VALUES(?,?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setInt(1, payment.getBookingId());
            st.setInt(2, payment.getAmount());
            st.setString(3, payment.getMethod());
            st.setString(4, payment.getStatus());
            st.setString(5, payment.getTransactionId());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public Payment findByBookingId(int bookingId) throws SQLException {
        String sql = "SELECT id, booking_id, amount, method, status, transaction_id "
                + "FROM payments WHERE booking_id = ? ORDER BY id DESC LIMIT 1";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, bookingId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return new Payment(
                            rs.getInt("id"),
                            rs.getInt("booking_id"),
                            rs.getInt("amount"),
                            rs.getString("method"),
                            rs.getString("status"),
                            rs.getString("transaction_id"));
                }
                return null;
            }
        }
    }

    @Override
    public void markPaid(int id, String transactionId) throws SQLException {
        String sql = "UPDATE payments SET status = 'PAID', transaction_id = ?, paid_at = NOW() WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, transactionId);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }
}
