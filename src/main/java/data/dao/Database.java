package data.dao;

import data.impl.BookingImpl;
import data.impl.ChatLogImpl;
import data.impl.EmailOutboxImpl;
import data.impl.FieldImpl;
import data.impl.NotificationImpl;
import data.impl.PasswordResetImpl;
import data.impl.PaymentImpl;
import data.impl.ReviewImpl;
import data.impl.ServiceImpl;
import data.impl.UserImpl;

/**
 * Factory lấy DAO, giống cách làm trong code mẫu của thầy:
 * Database.getProductDao() -> ở đây là Database.getFieldDao(), getUserDao(), ...
 */
public class Database {

    public static UserDao getUserDao() {
        return new UserImpl();
    }

    public static FieldDao getFieldDao() {
        return new FieldImpl();
    }

    public static BookingDao getBookingDao() {
        return new BookingImpl();
    }

    public static PaymentDao getPaymentDao() {
        return new PaymentImpl();
    }

    public static ReviewDao getReviewDao() {
        return new ReviewImpl();
    }

    public static ServiceDao getServiceDao() {
        return new ServiceImpl();
    }

    public static NotificationDao getNotificationDao() {
        return new NotificationImpl();
    }

    public static ChatLogDao getChatLogDao() {
        return new ChatLogImpl();
    }

    public static PasswordResetDao getPasswordResetDao() {
        return new PasswordResetImpl();
    }

    public static EmailOutboxDao getEmailOutboxDao() {
        return new EmailOutboxImpl();
    }
}
