package service;

import data.dao.BookingDao;
import data.dao.Database;
import data.dao.FieldDao;
import data.dao.NotificationDao;
import data.dao.PaymentDao;
import data.dao.ServiceDao;
import data.utils.Constants;
import data.utils.DateTimeUtil;
import data.utils.PriceUtil;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import model.Booking;
import model.BookingServiceItem;
import model.Field;
import model.Notification;
import model.Payment;
import model.ServiceItem;
import model.User;

/**
 * Nghiệp vụ đặt sân: kiểm tra hợp lệ, chống trùng lịch, tính tiền,
 * hủy lịch theo chính sách hoàn cọc 12h/6h, đổi lịch, đặt cố định theo tuần.
 * Đây là lớp quan trọng nhất khi bảo vệ trước thầy.
 */
public class BookingService {

    private final BookingDao bookingDao = Database.getBookingDao();
    private final FieldDao fieldDao = Database.getFieldDao();
    private final PaymentDao paymentDao = Database.getPaymentDao();
    private final ServiceDao serviceDao = Database.getServiceDao();
    private final NotificationDao notificationDao = Database.getNotificationDao();

    /**
     * Kiểm tra một khung giờ có đặt được không (dùng chung cho đặt mới,
     * đổi lịch, đặt cố định và chatbot). excludeBookingId dùng khi đổi lịch
     * để không tự trùng với chính lịch đang đổi.
     * Trả về thông báo lỗi tiếng Việt, hoặc null nếu hợp lệ.
     */
    public String validateSlot(Field field, Date date, Time start, Time end, int excludeBookingId)
            throws SQLException {
        if (field == null || !field.isBookable()) {
            return "Sân này hiện không đặt được.";
        }
        if (date == null || !DateTimeUtil.isTodayOrFuture(date)) {
            return "Ngày đặt phải là hôm nay trở đi.";
        }
        if (!DateTimeUtil.isValidSlot(start) || !DateTimeUtil.isValidSlot(end)) {
            return "Giờ đặt phải theo bước 30 phút, từ 05:00 đến 23:00.";
        }
        int duration = PriceUtil.toMinutes(end) - PriceUtil.toMinutes(start);
        if (duration < Constants.MIN_MINUTES) {
            return "Thời lượng đặt tối thiểu 60 phút.";
        }
        if (duration > Constants.MAX_MINUTES) {
            return "Thời lượng đặt tối đa 240 phút.";
        }
        // Chống trùng: cùng sân + cùng ngày + lịch đang giữ chỗ + chồng lấn thời gian
        List<Booking> existing = bookingDao.findActiveByFieldAndDate(field.getId(), date);
        for (Booking b : existing) {
            if (b.getId() == excludeBookingId) {
                continue;
            }
            if (DateTimeUtil.overlaps(start, end, b.getStartTime(), b.getEndTime())) {
                return "Khung giờ này đã có người đặt ("
                        + b.getStartTime().toString().substring(0, 5) + "-"
                        + b.getEndTime().toString().substring(0, 5) + "). Vui lòng chọn giờ khác.";
            }
        }
        return null;
    }

    /**
     * Tạo lịch đặt mới ở trạng thái PENDING (chờ thanh toán).
     * serviceIds: các dịch vụ đi kèm người chơi đã tick (có thể rỗng).
     * Ném IllegalArgumentException với thông báo tiếng Việt nếu không hợp lệ.
     */
    public Booking createBooking(User user, int fieldId, Date date, Time start, Time end,
            String note, List<Integer> serviceIds) throws SQLException {
        if (user == null) {
            throw new IllegalArgumentException("Bạn cần đăng nhập để đặt sân.");
        }
        Field field = fieldDao.findById(fieldId);
        String error = validateSlot(field, date, start, end, 0);
        if (error != null) {
            throw new IllegalArgumentException(error);
        }
        int total = PriceUtil.calculate(start, end, field.getPriceNormal(), field.getPricePeak());

        // Cộng tiền dịch vụ đi kèm (chỉ lấy dịch vụ ACTIVE của đúng sân này)
        List<BookingServiceItem> bookingServices = new ArrayList<>();
        if (serviceIds != null) {
            for (Integer sid : serviceIds) {
                ServiceItem item = serviceDao.findById(sid);
                if (item != null && item.getFieldId() == fieldId && "ACTIVE".equals(item.getStatus())) {
                    bookingServices.add(new BookingServiceItem(0, item.getId(), item.getName(), 1, item.getPrice()));
                    total += item.getPrice();
                }
            }
        }

        Booking booking = new Booking(0, "TMP" + System.currentTimeMillis(), user.getId(), fieldId,
                date, start, end, total, "PENDING", note == null ? "" : note.trim());
        booking.setFieldName(field.getName());
        String method = config.AppConfig.getSepayMerchantId() != null ? "SEPAY" : "MOCK";
        Payment payment = new Payment(0, 0, total, method, "UNPAID", null);

        // Chạy kiểm tra trùng lịch + chèn booking + dịch vụ + payment trong 1 JDBC
        // Transaction
        bookingDao.insertTransactional(booking, bookingServices, payment);

        notify(user.getId(), "Đặt sân thành công",
                "Lịch " + booking.getBookingCode() + " tại " + field.getName() + " ngày " + date
                        + " đang chờ thanh toán.");
        notify(field.getOwnerId(), "Có lịch đặt mới",
                "Sân " + field.getName() + " có lịch " + booking.getBookingCode() + " ngày " + date + ".");
        return booking;
    }

    /**
     * Đặt cố định theo tuần: lặp lại cùng thứ/giờ trong N tuần (tối đa 8).
     * Kiểm tra trùng cho từng buổi trước; nếu có buổi nào trùng thì báo lỗi
     * liệt kê các ngày trùng và KHÔNG tạo buổi nào (all-or-nothing).
     */
    public List<Booking> createRecurringBooking(User user, int fieldId, Date firstDate,
            Time start, Time end, String note,
            List<Integer> serviceIds, int weeks)
            throws SQLException {
        if (user == null) {
            throw new IllegalArgumentException("Bạn cần đăng nhập để đặt sân.");
        }
        if (weeks < 1 || weeks > Constants.MAX_REPEAT_WEEKS) {
            throw new IllegalArgumentException("Số tuần đặt cố định phải từ 1 đến "
                    + Constants.MAX_REPEAT_WEEKS + ".");
        }
        Field field = fieldDao.findById(fieldId);
        // Kiểm tra hợp lệ khung giờ cho tất cả các buổi trước
        List<String> conflicts = new ArrayList<>();
        for (int i = 0; i < weeks; i++) {
            Date d = Date.valueOf(firstDate.toLocalDate().plusWeeks(i));
            String error = validateSlot(field, d, start, end, 0);
            if (error != null) {
                conflicts.add(d + " (" + error + ")");
            }
        }
        if (!conflicts.isEmpty()) {
            throw new IllegalArgumentException("Không đặt được các buổi: "
                    + String.join("; ", conflicts));
        }

        int total = PriceUtil.calculate(start, end, field.getPriceNormal(), field.getPricePeak());
        List<BookingServiceItem> bookingServices = new ArrayList<>();
        if (serviceIds != null) {
            for (Integer sid : serviceIds) {
                ServiceItem item = serviceDao.findById(sid);
                if (item != null && item.getFieldId() == fieldId && "ACTIVE".equals(item.getStatus())) {
                    bookingServices.add(new BookingServiceItem(0, item.getId(), item.getName(), 1, item.getPrice()));
                    total += item.getPrice();
                }
            }
        }

        List<Booking> created = new ArrayList<>();
        for (int i = 0; i < weeks; i++) {
            Date d = Date.valueOf(firstDate.toLocalDate().plusWeeks(i));
            Booking b = new Booking(0, "TMP" + System.currentTimeMillis() + "_" + i,
                    user.getId(), fieldId, d, start, end, total, "PENDING",
                    note == null ? "" : note.trim());
            b.setFieldName(field.getName());
            created.add(b);
        }
        String method = config.AppConfig.getSepayMerchantId() != null ? "SEPAY" : "MOCK";
        // Chèn toàn bộ N tuần trong cùng 1 JDBC Transaction (all-or-nothing)
        bookingDao.insertRecurringTransactional(created, bookingServices, method);

        for (Booking b : created) {
            notify(user.getId(), "Đặt sân thành công",
                    "Lịch " + b.getBookingCode() + " tại " + field.getName() + " ngày " + b.getBookingDate()
                            + " đang chờ thanh toán.");
        }
        notify(field.getOwnerId(), "Có lịch đặt cố định mới",
                "Sân " + field.getName() + " có " + created.size() + " buổi đặt cố định mới.");
        return created;
    }

    /**
     * Xác nhận thanh toán giả lập: kiểm tra quyền sở hữu và trạng thái PENDING,
     * sau đó cập nhật Payment -> PAID và Booking -> CONFIRMED trong một
     * Transaction.
     */
    public String confirmMockPayment(User currentUser, int bookingId) throws SQLException {
        if (currentUser == null) {
            return "Bạn cần đăng nhập để thanh toán.";
        }
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Không tìm thấy lịch đặt.";
        }
        if (!currentUser.isAdmin() && booking.getUserId() != currentUser.getId()) {
            return "Bạn không có quyền thanh toán lịch này.";
        }
        if (!"PENDING".equals(booking.getStatus())) {
            return "Chỉ lịch đang chờ thanh toán mới xác nhận được.";
        }
        Payment payment = paymentDao.findByBookingId(bookingId);
        int paymentId = (payment != null && "UNPAID".equals(payment.getStatus())) ? payment.getId() : 0;
        bookingDao.confirmPaymentTransactional(bookingId, paymentId, "MOCK" + System.currentTimeMillis());
        return null;
    }

    /**
     * Tính tiền hoàn cọc theo chính sách 12h/6h:
     * hủy trước >= 12h hoàn 100%, 6-12h hoàn 50%, dưới 6h hoàn 0%.
     * Hàm thuần (không đụng DB) để dễ kiểm thử và giải thích.
     */
    public static int calculateRefund(int amount, double hoursBeforeKickoff) {
        if (hoursBeforeKickoff >= Constants.REFUND_FULL_HOURS) {
            return amount;
        }
        if (hoursBeforeKickoff >= Constants.REFUND_HALF_HOURS) {
            return amount / 2;
        }
        return 0;
    }

    /**
     * Hủy lịch đặt. Người chơi hủy được lịch của mình bất cứ lúc nào trước giờ đá,
     * tiền hoàn tính theo chính sách 12h/6h và ghi vào payments.refund_amount.
     * Chủ sân/Admin hủy được lịch thuộc sân của mình / toàn hệ thống.
     * Trả về thông báo lỗi, hoặc null nếu hủy thành công.
     */
    public String cancelBooking(User currentUser, int bookingId) throws SQLException {
        return cancelBooking(currentUser, bookingId, null);
    }

    /**
     * Hủy lịch đặt kèm lý do (tùy chọn). Người chơi hủy được lịch của mình
     * bất cứ lúc nào trước giờ đá, tiền hoàn tính theo chính sách 12h/6h.
     * Chủ sân/Admin hủy được lịch thuộc sân của mình / toàn hệ thống.
     */
    public String cancelBooking(User currentUser, int bookingId, String reason) throws SQLException {
        if (currentUser == null) {
            return "Bạn cần đăng nhập.";
        }
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Không tìm thấy lịch đặt.";
        }
        if ("CANCELLED".equals(booking.getStatus()) || "COMPLETED".equals(booking.getStatus())) {
            return "Lịch này không hủy được nữa.";
        }
        boolean allowed = currentUser.isAdmin() || booking.getUserId() == currentUser.getId();
        Field field = fieldDao.findById(booking.getFieldId());
        if (!allowed && field != null && field.getOwnerId() == currentUser.getId()) {
            allowed = true;
        }
        if (!allowed) {
            return "Bạn chỉ hủy được lịch của mình.";
        }
        if (DateTimeUtil.hoursUntil(booking.getBookingDate(), booking.getStartTime()) <= 0) {
            return "Lịch đã qua giờ đá, không hủy được nữa.";
        }
        // Ghi nhận hoàn cọc nếu đã thanh toán
        Payment payment = paymentDao.findByBookingId(bookingId);
        int refund = 0;
        if (payment != null && "PAID".equals(payment.getStatus())) {
            double hours = DateTimeUtil.hoursUntil(booking.getBookingDate(), booking.getStartTime());
            refund = calculateRefund(payment.getAmount(), hours);
            paymentDao.updateRefund(payment.getId(), refund, "REFUNDED");
        }
        bookingDao.updateStatus(bookingId, "CANCELLED");
        String reasonText = (reason != null && !reason.isBlank()) ? " Lý do: " + reason.trim() + "." : "";
        notify(booking.getUserId(), "Lịch đã bị hủy",
                "Lịch " + booking.getBookingCode() + " đã hủy." + reasonText
                        + (refund > 0 ? " Số tiền hoàn ghi nhận: " + refund + "đ." : ""));
        if (field != null && field.getOwnerId() != currentUser.getId()) {
            notify(field.getOwnerId(), "Khách hủy lịch",
                    "Lịch " + booking.getBookingCode() + " tại " + field.getName() + " đã bị hủy.");
        }
        return null;
    }

    /**
     * Đổi lịch (reschedule): chỉ lịch PENDING/CONFIRMED, còn trên 2 tiếng
     * trước giờ đá cũ, khung giờ mới phải hợp lệ và không trùng.
     * Tổng tiền tính lại theo khung giờ mới (dịch vụ đi kèm giữ nguyên).
     */
    public String rescheduleBooking(User currentUser, int bookingId, Date newDate,
            Time newStart, Time newEnd) throws SQLException {
        if (currentUser == null) {
            return "Bạn cần đăng nhập.";
        }
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Không tìm thấy lịch đặt.";
        }
        if (booking.getUserId() != currentUser.getId() && !currentUser.isAdmin()) {
            return "Bạn chỉ đổi được lịch của mình.";
        }
        if (!"PENDING".equals(booking.getStatus()) && !"CONFIRMED".equals(booking.getStatus())) {
            return "Lịch này không đổi được nữa.";
        }
        if (!DateTimeUtil.canReschedule(booking.getBookingDate(), booking.getStartTime())) {
            return "Chỉ đổi lịch được khi còn trên " + Constants.RESCHEDULE_BEFORE_HOURS + " tiếng trước giờ đá.";
        }
        Field field = fieldDao.findById(booking.getFieldId());
        String error = validateSlot(field, newDate, newStart, newEnd, bookingId);
        if (error != null) {
            return error;
        }
        int fieldPrice = PriceUtil.calculate(newStart, newEnd,
                field.getPriceNormal(), field.getPricePeak());
        int servicesTotal = 0;
        for (BookingServiceItem item : serviceDao.findByBooking(bookingId)) {
            servicesTotal += item.getPriceSnapshot() * item.getQuantity();
        }
        try {
            bookingDao.updateScheduleTransactional(
                    bookingId, field.getId(), newDate, newStart, newEnd, fieldPrice + servicesTotal);
        } catch (IllegalArgumentException e) {
            return e.getMessage();
        }
        notify(booking.getUserId(), "Đã đổi lịch",
                "Lịch " + booking.getBookingCode() + " chuyển sang ngày " + newDate + ".");
        return null;
    }

    /** Chủ sân xác nhận lịch đã đá xong. */
    public String completeBooking(User owner, int bookingId) throws SQLException {
        if (owner == null) {
            return "Bạn cần đăng nhập.";
        }
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Không tìm thấy lịch đặt.";
        }
        Field field = fieldDao.findById(booking.getFieldId());
        if (!owner.isAdmin() && (field == null || field.getOwnerId() != owner.getId())) {
            return "Bạn chỉ xử lý được lịch thuộc sân của mình.";
        }
        if (!"CONFIRMED".equals(booking.getStatus())) {
            return "Chỉ lịch đã xác nhận mới chuyển sang hoàn thành được.";
        }
        bookingDao.updateStatus(bookingId, "COMPLETED");
        notify(booking.getUserId(), "Cảm ơn bạn đã đá tại Kèo Sân",
                "Lịch " + booking.getBookingCode() + " đã hoàn thành. "
                        + "Hãy đánh giá sân để giúp đội khác chọn sân tốt hơn nhé.");
        return null;
    }

    /** Chủ sân xác nhận đã thu tiền mặt cho lịch PENDING thuộc sân của mình. */
    public String confirmCashPayment(User owner, int bookingId) throws SQLException {
        if (owner == null) {
            return "Bạn cần đăng nhập.";
        }
        Booking booking = bookingDao.findById(bookingId);
        if (booking == null) {
            return "Không tìm thấy lịch đặt.";
        }
        Field field = fieldDao.findById(booking.getFieldId());
        if (!owner.isAdmin() && (field == null || field.getOwnerId() != owner.getId())) {
            return "Bạn chỉ xác nhận được lịch thuộc sân của mình.";
        }
        if (!"PENDING".equals(booking.getStatus())) {
            return "Chỉ lịch đang chờ thanh toán mới xác nhận thu tiền được.";
        }
        Payment payment = paymentDao.findByBookingId(bookingId);
        int paymentId = (payment != null && "UNPAID".equals(payment.getStatus())) ? payment.getId() : 0;
        bookingDao.confirmPaymentTransactional(bookingId, paymentId, "CASH" + System.currentTimeMillis());
        notify(booking.getUserId(), "Đã xác nhận thanh toán tiền mặt",
                "Chủ sân đã xác nhận thu tiền cho lịch " + booking.getBookingCode() + ".");
        return null;
    }

    /**
     * Chủ sân khóa nhanh khung giờ (bảo trì sân hoặc khách đặt trực tiếp ngoài nền tảng).
     * Chèn bản ghi CONFIRMED trong transaction để đồng bộ lịch trống theo thời gian thực.
     */
    public String blockSlotByOwner(User owner, int fieldId, Date date, Time start, Time end, String reason)
            throws SQLException {
        if (owner == null) {
            return "Bạn cần đăng nhập.";
        }
        Field field = fieldDao.findById(fieldId);
        if (field == null || (!owner.isAdmin() && field.getOwnerId() != owner.getId())) {
            return "Bạn chỉ khóa được lịch thuộc sân của mình.";
        }
        if (date == null || !DateTimeUtil.isTodayOrFuture(date)) {
            return "Ngày khóa phải là hôm nay trở đi.";
        }
        if (!DateTimeUtil.isValidSlot(start) || !DateTimeUtil.isValidSlot(end)) {
            return "Giờ khóa phải theo bước 30 phút, từ 05:00 đến 23:00.";
        }
        int duration = PriceUtil.toMinutes(end) - PriceUtil.toMinutes(start);
        if (duration < Constants.MIN_MINUTES || duration > Constants.MAX_MINUTES) {
            return "Thời lượng khóa từ 60 đến 240 phút.";
        }
        String noteText = "[KHÓA LỊCH] " + ((reason == null || reason.isBlank()) ? "Khách đặt trực tiếp / Bảo trì" : reason.trim());
        Booking blockBooking = new Booking(0, "TMP" + System.currentTimeMillis(), owner.getId(), fieldId,
                date, start, end, 0, "CONFIRMED", noteText);
        try {
            bookingDao.insertTransactional(blockBooking, new ArrayList<>(), null);
            return null;
        } catch (IllegalArgumentException e) {
            return e.getMessage();
        }
    }

    /** Gửi thông báo trong web, bỏ qua lỗi để không làm hỏng nghiệp vụ chính. */
    private void notify(int userId, String title, String content) {
        try {
            notificationDao.insert(new Notification(userId, title, content));
        } catch (SQLException ignored) {
            // Thông báo là phụ; lỗi ở đây không được làm hỏng đặt sân
        }
    }

    /** Ngày hôm nay dạng LocalDate (tiện cho Servlet). */
    public static LocalDate today() {
        return LocalDate.now();
    }
}
