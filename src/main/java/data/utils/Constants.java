package data.utils;

/**
 * Hằng số dùng chung cho toàn bộ ứng dụng Kèo Sân.
 * Giá trị DB ở đây là mặc định khi chạy local (XAMPP).
 * Khi deploy, AppConfig sẽ đọc biến môi trường để ghi đè.
 */
public class Constants {

    // Tên thương hiệu hiển thị khắp website
    public static final String APP_NAME = "Kèo Sân";

    // Kết nối MySQL local (XAMPP mặc định: user root, không mật khẩu)
    public static final String DB_URL = "jdbc:mysql://localhost:3306/football_booking"
            + "?useSSL=false&serverTimezone=Asia/Ho_Chi_Minh&allowPublicKeyRetrieval=true";
    public static final String USER = "root";
    public static final String PASS = "";

    // Quy tắc nghiệp vụ đặt sân
    public static final int OPEN_HOUR = 5;         // mở cửa 05:00
    public static final int CLOSE_HOUR = 23;       // đóng cửa 23:00
    public static final int PEAK_START_HOUR = 17;  // giờ cao điểm từ 17:00
    public static final int PEAK_END_HOUR = 21;    // giờ cao điểm đến 21:00
    public static final int MIN_MINUTES = 60;      // đặt tối thiểu 60 phút
    public static final int MAX_MINUTES = 240;     // đặt tối đa 240 phút
    public static final int MAX_REPEAT_WEEKS = 8;  // đặt cố định tối đa 8 tuần

    // Chính sách hủy/hoàn cọc 12h-6h (xem BookingService.calculateRefund)
    public static final int REFUND_FULL_HOURS = 12;  // hủy trước >= 12h: hoàn 100%
    public static final int REFUND_HALF_HOURS = 6;   // hủy trước 6-12h: hoàn 50%, dưới 6h: 0%
    // Đổi lịch (reschedule) yêu cầu còn trên 6 tiếng trước giờ đá
    public static final int RESCHEDULE_BEFORE_HOURS = 6;

    // Đặt lại mật khẩu: token sống 30 phút
    public static final int RESET_TOKEN_MINUTES = 30;

    // Chatbot: tối đa 20 tin nhắn / giờ / session
    public static final int CHAT_MAX_PER_HOUR = 20;
    public static final int CHAT_MAX_MESSAGE_LENGTH = 500;

    // Phân trang danh sách sân
    public static final int PAGE_SIZE = 9;

    // Tên thuộc tính lưu người dùng đăng nhập trong Session
    public static final String SESSION_USER = "currentUser";
    // Tên thuộc tính lưu đề xuất đặt sân từ chatbot chờ xác nhận
    public static final String SESSION_CHAT_PROPOSAL = "chatProposal";
}
