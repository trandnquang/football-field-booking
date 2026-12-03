package data.utils;

import org.mindrot.jbcrypt.BCrypt;

/**
 * Bam va kiem tra mat khau bang BCrypt.
 * Khong bao gio luu mat khau goc vao database.
 */
public class PasswordUtil {

    public static String hash(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt());
    }

    public static boolean check(String plainPassword, String hashedPassword) {
        if (plainPassword == null || hashedPassword == null) {
            return false;
        }
        try {
            return BCrypt.checkpw(plainPassword, hashedPassword);
        } catch (Exception e) {
            return false;
        }
    }
}
