package data.dao;

import data.impl.BookingImpl;
import data.impl.FieldImpl;
import data.impl.PaymentImpl;
import data.impl.UserImpl;

/**
 * Factory lay DAO, giong cach lam trong code mau cua thay:
 * Database.getProductDao() -> o day la Database.getFieldDao(), getUserDao(), ...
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
}
