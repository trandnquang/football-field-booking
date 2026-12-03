package data.utils;

/**
 * Hang so dung chung cho toan bo ung dung.
 * Gia tri DB o day la gia tri mac dinh khi chay local (XAMPP).
 * Khi deploy, AppConfig se doc bien moi truong de ghi de.
 */
public class Constants {

    // Ket noi MySQL local (XAMPP mac dinh: user root, khong mat khau)
    public static final String DB_URL = "jdbc:mysql://localhost:3306/football_booking"
            + "?useSSL=false&serverTimezone=Asia/Ho_Chi_Minh&allowPublicKeyRetrieval=true";
    public static final String USER = "root";
    public static final String PASS = "";

    // Quy tac nghiep vu dat san
    public static final int OPEN_HOUR = 5;        // mo cua 05:00
    public static final int CLOSE_HOUR = 23;      // dong cua 23:00
    public static final int PEAK_START_HOUR = 17; // gio cao diem tu 17:00
    public static final int PEAK_END_HOUR = 21;   // gio cao diem den 21:00
    public static final int MIN_MINUTES = 60;     // dat toi thieu 60 phut
    public static final int MAX_MINUTES = 240;    // dat toi da 240 phut
    public static final int CANCEL_BEFORE_HOURS = 2; // huy truoc gio da it nhat 2 tieng

    // Ten thuoc tinh luu nguoi dung dang nhap trong Session
    public static final String SESSION_USER = "currentUser";
}
