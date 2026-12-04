package data.impl;

import data.dao.PaymentDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import model.Payment;

/** Cài đặt PaymentDao bằng JDBC thuần. */
public class PaymentImpl implements PaymentDao {

    private Payment mapRow(ResultSet rs) throws SQLException {
        Payment p = new Payment(
                rs.getInt("id"),
                rs.getInt("booking_id"),
                rs.getInt("amount"),
                rs.getString("method"),
                rs.getString("status"),
                rs.getString("transaction_id"));
        p.setRefundAmount(rs.getInt("refund_amount"));
        return p;
    }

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
        String sql = "SELECT id, booking_id, amount, method, status, transaction_id, refund_amount "
                + "FROM payments WHERE booking_id = ? ORDER BY id DESC LIMIT 1";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, bookingId);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public Payment findByTransactionId(String transactionId) throws SQLException {
        if (transactionId == null) {
            return null;
        }
        String sql = "SELECT id, booking_id, amount, method, status, transaction_id, refund_amount "
                + "FROM payments WHERE transaction_id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, transactionId);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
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

    @Override
    public void updateRefund(int id, int refundAmount, String status) throws SQLException {
        String sql = "UPDATE payments SET refund_amount = ?, status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, refundAmount);
            st.setString(2, status);
            st.setInt(3, id);
            st.executeUpdate();
        }
    }
}
