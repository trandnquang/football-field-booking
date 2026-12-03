package data.utils;

import java.sql.Time;

/**
 * Tinh tien dat san theo tung block 30 phut.
 * Block nao bat dau trong khung 17:00-21:00 thi dung gia cao diem,
 * cac block con lai dung gia thuong.
 * Vi du: dat 16:30-18:00, gia thuong 300k/gio, cao diem 500k/gio
 *   -> 16:30-17:00: 150k, 17:00-17:30: 250k, 17:30-18:00: 250k => tong 650k.
 */
public class PriceUtil {

    public static int calculate(Time startTime, Time endTime, int priceNormal, int pricePeak) {
        int startMin = toMinutes(startTime);
        int endMin = toMinutes(endTime);
        int total = 0;
        for (int m = startMin; m < endMin; m += 30) {
            int hour = m / 60;
            boolean isPeak = hour >= Constants.PEAK_START_HOUR && hour < Constants.PEAK_END_HOUR;
            int pricePerHour = isPeak ? pricePeak : priceNormal;
            total += pricePerHour / 2; // gia 1 block 30 phut = gia gio / 2
        }
        return total;
    }

    public static int toMinutes(Time time) {
        String s = time.toString(); // dang HH:mm:ss
        int hour = Integer.parseInt(s.substring(0, 2));
        int minute = Integer.parseInt(s.substring(3, 5));
        return hour * 60 + minute;
    }
}
