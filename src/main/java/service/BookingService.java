package service;

import data.dao.BookingDao;
import data.dao.Database;
import data.dao.FieldDao;
import data.dao.PaymentDao;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import data.utils.PriceUtil;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.util.List;
import model.Booking;
import model.Field;
import model.Payment;
import model.User;

/**
 * Nghiep vu dat san: kiem tra hop le, chong trung lich, tinh tien, huy lich.
 * Day la lop quan trong nhat khi bao ve truoc thay.
 */
public class BookingService {

    private final BookingDao bookingDao = Database.getBookingDao();
    private final FieldDao fieldDao = Database.getFieldDao();
    private final PaymentDao paymentDao = Database.getPaymentDao();

    /**
     * Tao lich dat moi o trang thai PENDING (cho thanh toan gia lap).
     * Tra ve Booking vua tao, hoac nem IllegalArgumentException voi thong bao tieng Viet.
     */
    public Booking createBooking(User user, int fieldId, Date date, Time start, Time end, String note)
            throws SQLException {
        Field field = fieldDao.findById(fieldId);
        if (field == null || !field.isBookable()) {
            throw new IllegalArgumentException("San nay hien khong dat duoc.");
        }
        if (date == null || !DateTimeUtil.isTodayOrFuture(date)) {
            throw new IllegalArgumentException("Ngay dat phai la hom nay tro di.");
        }
        if (!DateTimeUtil.isValidSlot(start) || !DateTimeUtil.isValidSlot(end)) {
            throw new IllegalArgumentException("Gio dat phai theo buoc 30 phut, tu 05:00 den 23:00.");
        }
        int duration = PriceUtil.toMinutes(end) - PriceUtil.toMinutes(start);
        if (duration < Constants.MIN_MINUTES) {
            throw new IllegalArgumentException("Thoi luong dat toi thieu 60 phut.");
        }
        if (duration > Constants.MAX_MINUTES) {
            throw new IllegalArgumentException("Thoi luong dat toi da 240 phut.");
        }
        // Chong trung: cung san + cung ngay + lich dang giu cho + chong lan thoi gian
        List<Booking> existing = bookingDao.findActiveByFieldAndDate(fieldId, date);
        for (Booking b : existing) {
            if (DateTimeUtil.overlaps(start, end, b.getStartTime(), b.getEndTime())) {
                throw new IllegalArgumentException("Khung gio nay da co nguoi dat ("
                        + b.getStartTime().toString().substring(0, 5) + "-"
                        + b.getEndTime().toString().substring(0, 5) + "). Vui long chon gio khac.");
            }
        }
        int total = PriceUtil.calculate(start, end, field.getPriceNormal(), field.getPricePeak());

        Booking booking = new Booking(0, "TMP" + System.currentTimeMillis(), user.getId(), fieldId,
                date, start, end, total, "PENDING", note == null ? "" : note.trim());
        int id = bookingDao.insert(booking);
        booking.setId(id);
        // Ma dat de doc: SAN + id (vi du SAN1024)
        String code = "SAN" + (1000 + id);
        bookingDao.updateBookingCode(id, code);
        booking.setBookingCode(code);

        // Tao ban ghi thanh toan gia lap chua tra
        paymentDao.insert(new Payment(0, id, total, "MOCK", "UNPAID", null));
        return booking;
    }

    /** Xac nhan thanh toan gia lap: Payment -> PAID, Booking -> CONFIRMED. */
    public void confirmMockPayment(int bookingId) throws SQLException {
        Payment payment = paymentDao.findByBookingId(bookingId);
        if (payment != null && "UNPAID".equals(payment.getStatus())) {
            paymentDao.markPaid(payment.getId(), "MOCK" + System.currentTimeMillis());
        }
        bookingDao.updateStatus(bookingId, "CONFIRMED");
    }

    /**
     * Huy lich dat.
     * Nguoi choi chi huy lich cua minh va con tren 2 tieng truoc gio da.
     * Chu san/Admin huy duoc lich thuoc san cua minh / toan he thong.
     */
    public String cancelBooking(User currentUser, int bookingId) throws SQLException {
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Khong tim thay lich dat.";
        }
        if ("CANCELLED".equals(booking.getStatus()) || "COMPLETED".equals(booking.getStatus())) {
            return "Lich nay khong huy duoc nua.";
        }
        if (currentUser.isAdmin()) {
            bookingDao.updateStatus(bookingId, "CANCELLED");
            return null;
        }
        if (currentUser.isOwner()) {
            Field field = fieldDao.findById(booking.getFieldId());
            if (field != null && field.getOwnerId() == currentUser.getId()) {
                bookingDao.updateStatus(bookingId, "CANCELLED");
                return null;
            }
        }
        if (booking.getUserId() != currentUser.getId()) {
            return "Ban chi huy duoc lich cua minh.";
        }
        if (!DateTimeUtil.canCancel(booking.getBookingDate(), booking.getStartTime())) {
            return "Chi huy duoc truoc gio da it nhat 2 tieng.";
        }
        bookingDao.updateStatus(bookingId, "CANCELLED");
        return null;
    }

    /** Chu san xac nhan lich da da xong. */
    public String completeBooking(User owner, int bookingId) throws SQLException {
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Khong tim thay lich dat.";
        }
        Field field = fieldDao.findById(booking.getFieldId());
        if (!owner.isAdmin() && (field == null || field.getOwnerId() != owner.getId())) {
            return "Ban chi xu ly duoc lich thuoc san cua minh.";
        }
        if (!"CONFIRMED".equals(booking.getStatus())) {
            return "Chi lich da xac nhan moi chuyen sang hoan thanh duoc.";
        }
        bookingDao.updateStatus(bookingId, "COMPLETED");
        return null;
    }
}
