package data.impl;

import data.dao.FieldDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.Field;

/** Cài đặt FieldDao bằng JDBC thuần. */
public class FieldImpl implements FieldDao {

    private static final String COLUMNS = "f.id, f.owner_id, u.full_name AS owner_name, f.name, f.size, "
            + "f.surface, f.address, f.district, f.city, f.description, f.image_url, "
            + "f.price_normal, f.price_peak, f.approval_status, f.status, "
            + "f.avg_rating, f.review_count, f.latitude, f.longitude";
    private static final String FROM = " FROM fields f JOIN users u ON u.id = f.owner_id ";

    private Field mapRow(ResultSet rs) throws SQLException {
        Field f = new Field(
                rs.getInt("id"),
                rs.getInt("owner_id"),
                rs.getString("name"),
                rs.getInt("size"),
                rs.getString("surface"),
                rs.getString("address"),
                rs.getString("district"),
                rs.getString("city"),
                rs.getString("description"),
                rs.getString("image_url"),
                rs.getInt("price_normal"),
                rs.getInt("price_peak"),
                rs.getString("approval_status"),
                rs.getString("status"));
        f.setOwnerName(rs.getString("owner_name"));
        f.setAvgRating(rs.getDouble("avg_rating"));
        f.setReviewCount(rs.getInt("review_count"));
        double lat = rs.getDouble("latitude");
        f.setLatitude(rs.wasNull() ? null : lat);
        double lng = rs.getDouble("longitude");
        f.setLongitude(rs.wasNull() ? null : lng);
        return f;
    }

    /** Dựng mệnh đề WHERE cho tìm kiếm công khai + danh sách tham số đi kèm. */
    private String buildFilter(String keyword, Integer size, String district, String city,
                               Integer maxPrice, Double minRating, List<Object> params) {
        StringBuilder sql = new StringBuilder("WHERE f.approval_status = 'APPROVED' AND f.status = 'ACTIVE'");
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (f.name LIKE ? OR f.address LIKE ? OR f.district LIKE ? OR f.city LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (size != null) {
            sql.append(" AND f.size = ?");
            params.add(size);
        }
        if (district != null && !district.isBlank()) {
            sql.append(" AND f.district = ?");
            params.add(district.trim());
        }
        if (city != null && !city.isBlank()) {
            sql.append(" AND f.city = ?");
            params.add(city.trim());
        }
        if (maxPrice != null) {
            sql.append(" AND f.price_normal <= ?");
            params.add(maxPrice);
        }
        if (minRating != null) {
            sql.append(" AND f.avg_rating >= ?");
            params.add(minRating);
        }
        return sql.toString();
    }

    private String orderBy(String sort) {
        if (sort == null) {
            return " ORDER BY f.id DESC";
        }
        switch (sort) {
            case "priceAsc":
                return " ORDER BY f.price_normal ASC";
            case "priceDesc":
                return " ORDER BY f.price_normal DESC";
            case "rating":
                return " ORDER BY f.avg_rating DESC, f.review_count DESC";
            default:
                return " ORDER BY f.id DESC";
        }
    }

    @Override
    public List<Field> searchApproved(String keyword, Integer size, String district, String city,
                                      Integer maxPrice, Double minRating, String sort,
                                      int offset, int limit) throws SQLException {
        List<Object> params = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM
                + buildFilter(keyword, size, district, city, maxPrice, minRating, params)
                + orderBy(sort) + " LIMIT ? OFFSET ?";
        params.add(limit);
        params.add(offset);
        List<Field> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                st.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public int countApproved(String keyword, Integer size, String district, String city,
                             Integer maxPrice, Double minRating) throws SQLException {
        List<Object> params = new ArrayList<>();
        String sql = "SELECT COUNT(*) " + FROM
                + buildFilter(keyword, size, district, city, maxPrice, minRating, params);
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                st.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public List<Field> findApproved(String keyword, Integer size, String city) throws SQLException {
        return searchApproved(keyword, size, null, city, null, null, "newest", 0, 100);
    }

    @Override
    public List<Field> findTopRated(int limit) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE f.approval_status = 'APPROVED' AND f.status = 'ACTIVE' "
                + "ORDER BY f.avg_rating DESC, f.review_count DESC LIMIT ?";
        List<Field> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, limit);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Field> findAll() throws SQLException {
        return queryList("SELECT " + COLUMNS + FROM + "ORDER BY f.id DESC");
    }

    @Override
    public List<Field> findByOwner(int ownerId) throws SQLException {
        List<Field> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM + "WHERE f.owner_id = ? ORDER BY f.id DESC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, ownerId);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    @Override
    public List<Field> findByApprovalStatus(String approvalStatus) throws SQLException {
        List<Field> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS + FROM + "WHERE f.approval_status = ? ORDER BY f.id DESC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, approvalStatus);
            try (ResultSet rs = st.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    private List<Field> queryList(String sql) throws SQLException {
        List<Field> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    @Override
    public Field findById(int id) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "WHERE f.id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, id);
            try (ResultSet rs = st.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    @Override
    public int insert(Field field) throws SQLException {
        String sql = "INSERT INTO fields(owner_id, name, size, surface, address, district, city, "
                + "description, image_url, price_normal, price_peak, approval_status, status, "
                + "latitude, longitude) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setInt(1, field.getOwnerId());
            st.setString(2, field.getName());
            st.setInt(3, field.getSize());
            st.setString(4, field.getSurface());
            st.setString(5, field.getAddress());
            st.setString(6, field.getDistrict());
            st.setString(7, field.getCity());
            st.setString(8, field.getDescription());
            st.setString(9, field.getImageUrl());
            st.setInt(10, field.getPriceNormal());
            st.setInt(11, field.getPricePeak());
            st.setString(12, field.getApprovalStatus());
            st.setString(13, field.getStatus());
            if (field.getLatitude() != null) {
                st.setDouble(14, field.getLatitude());
            } else {
                st.setNull(14, java.sql.Types.DOUBLE);
            }
            if (field.getLongitude() != null) {
                st.setDouble(15, field.getLongitude());
            } else {
                st.setNull(15, java.sql.Types.DOUBLE);
            }
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public void update(Field field) throws SQLException {
        String sql = "UPDATE fields SET name = ?, size = ?, surface = ?, address = ?, district = ?, "
                + "city = ?, description = ?, image_url = ?, price_normal = ?, price_peak = ?, "
                + "status = ?, latitude = ?, longitude = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, field.getName());
            st.setInt(2, field.getSize());
            st.setString(3, field.getSurface());
            st.setString(4, field.getAddress());
            st.setString(5, field.getDistrict());
            st.setString(6, field.getCity());
            st.setString(7, field.getDescription());
            st.setString(8, field.getImageUrl());
            st.setInt(9, field.getPriceNormal());
            st.setInt(10, field.getPricePeak());
            st.setString(11, field.getStatus());
            if (field.getLatitude() != null) {
                st.setDouble(12, field.getLatitude());
            } else {
                st.setNull(12, java.sql.Types.DOUBLE);
            }
            if (field.getLongitude() != null) {
                st.setDouble(13, field.getLongitude());
            } else {
                st.setNull(13, java.sql.Types.DOUBLE);
            }
            st.setInt(14, field.getId());
            st.executeUpdate();
        }
    }

    @Override
    public void updateApprovalStatus(int id, String approvalStatus) throws SQLException {
        String sql = "UPDATE fields SET approval_status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, approvalStatus);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE fields SET status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, status);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void updateRatingStats(int fieldId, double avgRating, int reviewCount) throws SQLException {
        String sql = "UPDATE fields SET avg_rating = ?, review_count = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setDouble(1, avgRating);
            st.setInt(2, reviewCount);
            st.setInt(3, fieldId);
            st.executeUpdate();
        }
    }

    @Override
    public Map<String, List<String>> findCityDistrictMap() throws SQLException {
        Map<String, List<String>> map = new LinkedHashMap<>();
        String sql = "SELECT DISTINCT city, district FROM fields "
                + "WHERE approval_status = 'APPROVED' AND status = 'ACTIVE' "
                + "AND city IS NOT NULL AND city <> '' "
                + "AND district IS NOT NULL AND district <> '' "
                + "ORDER BY city ASC, district ASC";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql);
             ResultSet rs = st.executeQuery()) {
            while (rs.next()) {
                String c = rs.getString("city");
                String d = rs.getString("district");
                map.computeIfAbsent(c, k -> new ArrayList<>()).add(d);
            }
        }
        return map;
    }
}
