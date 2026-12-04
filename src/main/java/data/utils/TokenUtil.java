package data.utils;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * Tạo token ngẫu nhiên cho chức năng đặt lại mật khẩu.
 * Token gốc gửi cho người dùng qua "email" (email_outbox),
 * database chỉ lưu bản băm SHA-256 để lộ DB cũng không dùng được token.
 */
public class TokenUtil {

    private static final SecureRandom RANDOM = new SecureRandom();

    /** Token ngẫu nhiên 32 byte, mã hóa URL-safe. */
    public static String generate() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    /** Băm SHA-256, trả về chuỗi hex. */
    public static String hash(String token) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(token.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new IllegalStateException("Không băm được token", e);
        }
    }
}
