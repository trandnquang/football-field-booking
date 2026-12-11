package data.utils;

import com.google.gson.Gson;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * Tiện ích đọc dữ liệu chuẩn Tỉnh/Thành phố và Quận/Huyện/Phường/Xã
 * từ file classpath vietnam-locations.json.
 * Dùng thống nhất cho bộ lọc Trang chủ, Danh sách sân và Form đăng/sửa sân.
 */
public class LocationUtil {

    private static final Map<String, List<String>> CITY_DISTRICT_MAP;
    private static final String CITY_DISTRICT_JSON;

    static {
        Map<String, List<String>> map = new LinkedHashMap<>();
        try (InputStream is = LocationUtil.class.getResourceAsStream("/vietnam-locations.json")) {
            if (is != null) {
                JsonArray arr = JsonParser.parseReader(
                        new InputStreamReader(is, StandardCharsets.UTF_8)).getAsJsonArray();
                for (JsonElement el : arr) {
                    JsonObject obj = el.getAsJsonObject();
                    String city = obj.get("city").getAsString();
                    List<String> districts = new ArrayList<>();
                    for (JsonElement d : obj.getAsJsonArray("district")) {
                        districts.add(d.getAsString());
                    }
                    map.put(city, Collections.unmodifiableList(districts));
                }
            }
        } catch (Exception e) {
            System.err.println("[Kèo Sân] Không đọc được vietnam-locations.json: " + e.getMessage());
        }
        CITY_DISTRICT_MAP = Collections.unmodifiableMap(map);
        CITY_DISTRICT_JSON = new Gson().toJson(CITY_DISTRICT_MAP);
    }

    private LocationUtil() {
    }

    public static Map<String, List<String>> getCityDistrictMap() {
        return CITY_DISTRICT_MAP;
    }

    public static Set<String> getCities() {
        return CITY_DISTRICT_MAP.keySet();
    }

    public static List<String> getDistricts(String city) {
        if (city == null) {
            return Collections.emptyList();
        }
        return CITY_DISTRICT_MAP.getOrDefault(city, Collections.emptyList());
    }

    public static String getCityDistrictJson() {
        return CITY_DISTRICT_JSON;
    }
}
