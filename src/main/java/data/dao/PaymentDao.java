package data.dao;

import java.sql.SQLException;
import model.Payment;

/** Interface truy cập bảng payments. Cài đặt ở data.impl.PaymentImpl. */
public interface PaymentDao {

    int insert(Payment payment) throws SQLException;

    Payment findByBookingId(int bookingId) throws SQLException;

    /** Tìm thanh toán theo mã giao dịch (chống trùng khi SePay gửi IPN nhiều lần). */
    Payment findByTransactionId(String transactionId) throws SQLException;

    /** Đánh dấu đã thanh toán, ghi mã giao dịch. */
    void markPaid(int id, String transactionId) throws SQLException;

    /** Ghi nhận hoàn cọc khi hủy lịch theo chính sách 12h/6h. */
    void updateRefund(int id, int refundAmount, String status) throws SQLException;
}
