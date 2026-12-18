package config;

import data.utils.Constants;
import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

/**
 * Đọc cấu hình từ biến môi trường (khi deploy trên Render),
 * nếu không có thì đọc từ file .env (khi chạy local) rồi mới dùng giá trị mặc
 * định trong Constants.
 * Nhờ vậy code chạy được cả ở máy cá nhân lẫn trên cloud mà không sửa code.
 *
 * Các biến môi trường v4 dùng:
 * DB_URL, DB_USER, DB_PASS - kết nối MySQL/TiDB
 * GEMINI_API_KEY, GEMINI_MODEL - chatbot AI (không có key thì dùng FAQ dự
 * phòng)
 * SEPAY_MERCHANT_ID, SEPAY_API_KEY - thanh toán SePay Sandbox (không có thì giả
 * lập)
 * APP_BASE_URL - URL gốc của web, dùng tạo link đặt lại mật khẩu
 */
public class AppConfig {

    private static final Map<String, String> DOT_ENV = loadDotEnv();

    private static Map<String, String> loadDotEnv() {
        Map<String, String> map = new HashMap<>();
        String[] candidates = { ".env", "../.env" };
        for (String path : candidates) {
            File f = new File(path);
            if (!f.isFile()) {
                continue;
            }
            try (BufferedReader br = new BufferedReader(
                    new InputStreamReader(new FileInputStream(f), StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) {
                    line = line.trim();
                    if (line.isEmpty() || line.startsWith("#")) {
                        continue;
                    }
                    int eq = line.indexOf('=');
                    if (eq > 0) {
                        String key = line.substring(0, eq).trim();
                        String val = line.substring(eq + 1).trim();
                        if ((val.startsWith("\"") && val.endsWith("\""))
                                || (val.startsWith("'") && val.endsWith("'"))) {
                            val = val.substring(1, val.length() - 1);
                        }
                        map.putIfAbsent(key, val);
                    }
                }
                break;
            } catch (Exception ignored) {
                // Bỏ qua nếu không đọc được .env
            }
        }
        return map;
    }

    private static String getEnv(String key) {
        String val = System.getenv(key);
        if (val != null && !val.isBlank()) {
            return val;
        }
        String dotVal = DOT_ENV.get(key);
        return (dotVal != null && !dotVal.isBlank()) ? dotVal : null;
    }

    public static String getDbUrl() {
        String url = getEnv("DB_URL");
        return (url != null) ? url : Constants.DB_URL;
    }

    public static String getDbUser() {
        String user = getEnv("DB_USER");
        return (user != null) ? user : Constants.USER;
    }

    public static String getDbPass() {
        String pass = getEnv("DB_PASS");
        return (pass != null) ? pass : Constants.PASS;
    }

    /** API key Gemini. Trả về null nếu chưa cấu hình -> chatbot chạy chế độ FAQ. */
    public static String getGeminiApiKey() {
        String key = getEnv("GEMINI_API_KEY");
        return (key != null) ? key.trim() : null;
    }

    public static String getGeminiModel() {
        String model = getEnv("GEMINI_MODEL");
        return (model != null) ? model.trim() : "gemini-3.8-flash";
    }

    /**
     * Mã merchant SePay Sandbox. Null nếu chưa cấu hình -> dùng thanh toán giả lập.
     */
    public static String getSepayMerchantId() {
        String id = getEnv("SEPAY_MERCHANT_ID");
        return (id != null) ? id.trim() : null;
    }

    /** API key để xác thực webhook IPN của SePay (header Authorization). */
    public static String getSepayApiKey() {
        String key = getEnv("SEPAY_API_KEY");
        return (key != null) ? key.trim() : null;
    }

    /** URL gốc, ví dụ https://keo-san.onrender.com (không có dấu / ở cuối). */
    public static String getAppBaseUrl() {
        String url = getEnv("APP_BASE_URL");
        if (url != null) {
            return url.trim().replaceAll("/+$", "");
        }
        return "http://localhost:8080";
    }
}
