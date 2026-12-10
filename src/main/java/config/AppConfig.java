package config;

import data.utils.Constants;

/**
 * Đọc cấu hình từ biến môi trường (khi deploy trên Render),
 * nếu không có thì dùng giá trị mặc định trong Constants (chạy local).
 * Nhờ vậy code chạy được cả ở máy cá nhân lẫn trên cloud mà không sửa code.
 *
 * Các biến môi trường v4 dùng:
 *   DB_URL, DB_USER, DB_PASS          - kết nối MySQL/TiDB
 *   GEMINI_API_KEY, GEMINI_MODEL      - chatbot AI (không có key thì dùng FAQ dự phòng)
 *   SEPAY_MERCHANT_ID, SEPAY_API_KEY  - thanh toán SePay Sandbox (không có thì giả lập)
 *   APP_BASE_URL                      - URL gốc của web, dùng tạo link đặt lại mật khẩu
 */
public class AppConfig {

    public static String getDbUrl() {
        String url = System.getenv("DB_URL");
        return (url != null && !url.isBlank()) ? url : Constants.DB_URL;
    }

    public static String getDbUser() {
        String user = System.getenv("DB_USER");
        return (user != null && !user.isBlank()) ? user : Constants.USER;
    }

    public static String getDbPass() {
        String pass = System.getenv("DB_PASS");
        return (pass != null) ? pass : Constants.PASS;
    }

    /** API key Gemini. Trả về null nếu chưa cấu hình -> chatbot chạy chế độ FAQ. */
    public static String getGeminiApiKey() {
        String key = System.getenv("GEMINI_API_KEY");
        return (key != null && !key.isBlank()) ? key.trim() : null;
    }

    public static String getGeminiModel() {
        String model = System.getenv("GEMINI_MODEL");
        return (model != null && !model.isBlank()) ? model.trim() : "gemini-3.6-flash";
    }

    /** Mã merchant SePay Sandbox. Null nếu chưa cấu hình -> dùng thanh toán giả lập. */
    public static String getSepayMerchantId() {
        String id = System.getenv("SEPAY_MERCHANT_ID");
        return (id != null && !id.isBlank()) ? id.trim() : null;
    }

    /** API key để xác thực webhook IPN của SePay (header Authorization). */
    public static String getSepayApiKey() {
        String key = System.getenv("SEPAY_API_KEY");
        return (key != null && !key.isBlank()) ? key.trim() : null;
    }

    /** URL gốc, ví dụ https://keo-san.onrender.com (không có dấu / ở cuối). */
    public static String getAppBaseUrl() {
        String url = System.getenv("APP_BASE_URL");
        if (url != null && !url.isBlank()) {
            return url.trim().replaceAll("/+$", "");
        }
        return "http://localhost:8080";
    }
}
