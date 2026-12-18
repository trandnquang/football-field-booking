package data.utils;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import model.Field;

/**
 * Đọc danh sách sân mẫu từ file database/seed.sql làm nguồn dự phòng
 * khi kết nối TiDB/MySQL gặp sự cố, đảm bảo chatbot luôn trả lời theo dữ liệu thật
 * chứ không tự bịa đáp án.
 */
public final class SeedFieldFallback {

    private static volatile List<Field> cachedApprovedFields;

    private SeedFieldFallback() {
    }

    /** Trả về các sân APPROVED & ACTIVE từ seed.sql (được cache sau lần đọc đầu). */
    public static List<Field> loadApprovedFields() {
        List<Field> cached = cachedApprovedFields;
        if (cached != null) {
            return cached;
        }
        String sql = readSeedSql();
        if (sql == null || sql.isEmpty()) {
            return Collections.emptyList();
        }
        List<Field> fields = parseFields(sql);
        fields.sort(Comparator.comparingDouble(Field::getAvgRating).reversed()
                .thenComparingInt(Field::getReviewCount).reversed());
        cachedApprovedFields = Collections.unmodifiableList(fields);
        return cachedApprovedFields;
    }

    private static String readSeedSql() {
        String[] fileCandidates = {"database/seed.sql", "../database/seed.sql"};
        for (String path : fileCandidates) {
            File file = new File(path);
            if (file.isFile()) {
                try (InputStream is = new FileInputStream(file)) {
                    return readStream(is);
                } catch (Exception ignored) {
                    // Thử nguồn khác
                }
            }
        }
        try (InputStream is = SeedFieldFallback.class.getResourceAsStream("/seed.sql")) {
            if (is != null) {
                return readStream(is);
            }
        } catch (Exception ignored) {
            // Bỏ qua
        }
        return null;
    }

    private static String readStream(InputStream is) throws Exception {
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
            String line;
            while ((line = br.readLine()) != null) {
                if (!line.trim().startsWith("--")) {
                    sb.append(line).append('\n');
                }
            }
        }
        return sb.toString();
    }

    private static List<Field> parseFields(String sql) {
        List<Field> list = new ArrayList<>();
        String marker = "INSERT INTO fields(";
        int idx = 0;
        while ((idx = sql.indexOf(marker, idx)) >= 0) {
            int valuesIdx = sql.indexOf("VALUES", idx);
            if (valuesIdx < 0) {
                break;
            }
            int pos = valuesIdx + "VALUES".length();
            int len = sql.length();
            while (pos < len) {
                char c = sql.charAt(pos);
                if (c == ';') {
                    pos++;
                    break;
                }
                if (c == '(') {
                    int[] nextPos = new int[1];
                    List<String> cols = parseTuple(sql, pos + 1, nextPos);
                    pos = nextPos[0];
                    if (cols.size() >= 16) {
                        Field f = buildField(cols);
                        if (f != null && "APPROVED".equalsIgnoreCase(f.getApprovalStatus())
                                && "ACTIVE".equalsIgnoreCase(f.getStatus())) {
                            list.add(f);
                        }
                    }
                } else {
                    pos++;
                }
            }
            idx = pos;
        }
        return list;
    }

    private static List<String> parseTuple(String sql, int start, int[] outNextPos) {
        List<String> cols = new ArrayList<>();
        StringBuilder cur = new StringBuilder();
        boolean inString = false;
        int i = start;
        int len = sql.length();
        while (i < len) {
            char c = sql.charAt(i);
            if (inString) {
                if (c == '\\' && i + 1 < len) {
                    cur.append(sql.charAt(i + 1));
                    i += 2;
                    continue;
                }
                if (c == '\'') {
                    if (i + 1 < len && sql.charAt(i + 1) == '\'') {
                        cur.append('\'');
                        i += 2;
                        continue;
                    }
                    inString = false;
                    i++;
                    continue;
                }
                cur.append(c);
                i++;
            } else {
                if (c == '\'') {
                    inString = true;
                    i++;
                } else if (c == ',') {
                    cols.add(cur.toString().trim());
                    cur.setLength(0);
                    i++;
                } else if (c == ')') {
                    cols.add(cur.toString().trim());
                    outNextPos[0] = i + 1;
                    return cols;
                } else {
                    cur.append(c);
                    i++;
                }
            }
        }
        outNextPos[0] = i;
        return cols;
    }

    private static Field buildField(List<String> c) {
        try {
            int id = parseInt(c.get(0), 0);
            int ownerId = parseInt(c.get(1), 0);
            String name = c.get(2);
            int size = parseInt(c.get(3), 5);
            String surface = c.get(4);
            String address = c.get(5);
            String district = c.get(6);
            String city = c.get(7);
            String description = c.get(8);
            String imageUrl = c.get(9);
            int priceNormal = parseInt(c.get(10), 0);
            int pricePeak = parseInt(c.get(11), 0);
            String approvalStatus = c.get(12);
            String status = c.get(13);
            double avgRating = parseDouble(c.get(14), 0.0);
            int reviewCount = parseInt(c.get(15), 0);

            Field f = new Field(id, ownerId, name, size, surface, address, district, city,
                    description, imageUrl, priceNormal, pricePeak, approvalStatus, status);
            f.setAvgRating(avgRating);
            f.setReviewCount(reviewCount);
            if (c.size() > 17) {
                Double lat = parseNullableDouble(c.get(16));
                Double lng = parseNullableDouble(c.get(17));
                f.setLatitude(lat);
                f.setLongitude(lng);
            }
            return f;
        } catch (Exception e) {
            return null;
        }
    }

    private static int parseInt(String s, int fallback) {
        try {
            return Integer.parseInt(s);
        } catch (Exception e) {
            return fallback;
        }
    }

    private static double parseDouble(String s, double fallback) {
        try {
            return Double.parseDouble(s);
        } catch (Exception e) {
            return fallback;
        }
    }

    private static Double parseNullableDouble(String s) {
        if (s == null || s.isEmpty() || "NULL".equalsIgnoreCase(s)) {
            return null;
        }
        try {
            return Double.parseDouble(s);
        } catch (Exception e) {
            return null;
        }
    }
}
