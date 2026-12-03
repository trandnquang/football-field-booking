package config;

import data.utils.Constants;

/**
 * Doc cau hinh ket noi DB.
 * Uu tien bien moi truong (khi deploy tren Render), neu khong co thi dung Constants (local).
 * Nho vay code chay duoc ca o may ca nhan lan tren cloud ma khong sua code.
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
}
