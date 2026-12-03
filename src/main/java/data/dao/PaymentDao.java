package data.dao;

import java.sql.SQLException;
import model.Payment;

/** Interface truy cap bang payments. Cai dat o data.impl.PaymentImpl. */
public interface PaymentDao {

    int insert(Payment payment) throws SQLException;

    Payment findByBookingId(int bookingId) throws SQLException;

    /** Danh dau da thanh toan, ghi ma giao dich. */
    void markPaid(int id, String transactionId) throws SQLException;
}
