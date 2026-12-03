package data.utils;

import java.sql.Date;
import java.sql.Time;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;

/**
 * Tien ich ngay gio cho nghiep vu dat san.
 * Gio dat phai theo buoc 30 phut (phut = 00 hoac 30).
 */
public class DateTimeUtil {

    /** Chuyen chuoi "HH:mm" tu form thanh Time, tra null neu sai dinh dang. */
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

    /** Chuyen chuoi "yyyy-MM-dd" tu form thanh Date, tra null neu sai dinh dang. */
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

    /** Gio hop le khi phut la 00 hoac 30 va nam trong gio mo cua. */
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

    /** Hai khung gio [s1,e1) va [s2,e2) co chong lan nhau khong? */
    public static boolean overlaps(Time s1, Time e1, Time s2, Time e2) {
        int a = PriceUtil.toMinutes(s1);
        int b = PriceUtil.toMinutes(e1);
        int c = PriceUtil.toMinutes(s2);
        int d = PriceUtil.toMinutes(e2);
        return a < d && c < b;
    }

    /** Ngay dat co phai hom nay tro di khong? */
    public static boolean isTodayOrFuture(Date date) {
        if (date == null) {
            return false;
        }
        return !date.toLocalDate().isBefore(LocalDate.now());
    }

    /** Con du thoi gian de huy lich khong (con tren N tieng truoc gio da)? */
    public static boolean canCancel(Date date, Time startTime) {
        LocalDateTime kickoff = LocalDateTime.of(date.toLocalDate(), startTime.toLocalTime());
        LocalDateTime limit = LocalDateTime.now().plusHours(Constants.CANCEL_BEFORE_HOURS);
        return kickoff.isAfter(limit);
    }
}
