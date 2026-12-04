package data.utils;

import java.sql.Date;
import java.sql.Time;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Tiện ích ngày giờ cho nghiệp vụ đặt sân.
 * Giờ đặt phải theo bước 30 phút (phút = 00 hoặc 30).
 */
public class DateTimeUtil {

    /** Chuyển chuỗi "HH:mm" từ form thành Time, trả null nếu sai định dạng. */
    public static Time parseTime(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            LocalTime t = LocalTime.parse(value.trim());
            return Time.valueOf(t);
        } catch (Exception e) {
            return null;
        }
    }

    /** Chuyển chuỗi "yyyy-MM-dd" từ form thành Date, trả null nếu sai định dạng. */
    public static Date parseDate(String value) {
        if (value == null || value.isBlank()) {
            return null;
        }
        try {
            LocalDate d = LocalDate.parse(value.trim());
            return Date.valueOf(d);
        } catch (Exception e) {
            return null;
        }
    }

    /** Giờ hợp lệ khi phút là 00 hoặc 30 và nằm trong giờ mở cửa. */
    public static boolean isValidSlot(Time time) {
        if (time == null) {
            return false;
        }
        int minutes = PriceUtil.toMinutes(time);
        int minutePart = minutes % 60;
        if (minutePart != 0 && minutePart != 30) {
            return false;
        }
        return minutes >= Constants.OPEN_HOUR * 60 && minutes <= Constants.CLOSE_HOUR * 60;
    }

    /** Hai khung giờ [s1,e1) và [s2,e2) có chồng lấn nhau không? */
    public static boolean overlaps(Time s1, Time e1, Time s2, Time e2) {
        int a = PriceUtil.toMinutes(s1);
        int b = PriceUtil.toMinutes(e1);
        int c = PriceUtil.toMinutes(s2);
        int d = PriceUtil.toMinutes(e2);
        return a < d && c < b;
    }

    /** Ngày đặt có phải hôm nay trở đi không? */
    public static boolean isTodayOrFuture(Date date) {
        if (date == null) {
            return false;
        }
        return !date.toLocalDate().isBefore(LocalDate.now());
    }

    /** Số giờ còn lại từ bây giờ đến giờ đá (âm nếu đã qua). */
    public static double hoursUntil(Date date, Time startTime) {
        LocalDateTime kickoff = LocalDateTime.of(date.toLocalDate(), startTime.toLocalTime());
        return Duration.between(LocalDateTime.now(), kickoff).toMinutes() / 60.0;
    }

    /** Còn đủ thời gian để đổi lịch không (còn trên 2 tiếng trước giờ đá)? */
    public static boolean canReschedule(Date date, Time startTime) {
        return hoursUntil(date, startTime) > Constants.RESCHEDULE_BEFORE_HOURS;
    }
}
