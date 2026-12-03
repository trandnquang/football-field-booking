package data.impl;

import data.dao.FieldDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Field;

/** Cai dat FieldDao bang JDBC thuan. */
public class FieldImpl implements FieldDao {

    private static final String COLUMNS = "f.id, f.owner_id, u.full_name AS owner_name, f.name, f.size, "
            + "f.surface, f.address, f.district, f.city, f.description, f.image_url, "
            + "f.price_normal, f.price_peak, f.approval_status, f.status";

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
        return f;
    }

    @Override
    public List<Field> findApproved(String keyword, Integer size, String city) throws SQLException {
        StringBuilder sql = new StringBuilder("SELECT " + COLUMNS
                + " FROM fields f JOIN users u ON u.id = f.owner_id "
                + "WHERE f.approval_status = 'APPROVED' AND f.status = 'ACTIVE'");
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (f.name LIKE ? OR f.address LIKE ? OR f.district LIKE ?)");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (size != null) {
            sql.append(" AND f.size = ?");
            params.add(size);
        }
        if (city != null && !city.isBlank()) {
            sql.append(" AND f.city = ?");
            params.add(city.trim());
        }
        sql.append(" ORDER BY f.id DESC");

        List<Field> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql.toString())) {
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
    public List<Field> findAll() throws SQLException {
        return queryList("SELECT " + COLUMNS
                + " FROM fields f JOIN users u ON u.id = f.owner_id ORDER BY f.id DESC");
    }

    @Override
    public List<Field> findByOwner(int ownerId) throws SQLException {
        List<Field> list = new ArrayList<>();
        String sql = "SELECT " + COLUMNS
                + " FROM fields f JOIN users u ON u.id = f.owner_id "
                + "WHERE f.owner_id = ? ORDER BY f.id DESC";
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
        String sql = "SELECT " + COLUMNS
                + " FROM fields f JOIN users u ON u.id = f.owner_id "
                + "WHERE f.approval_status = ? ORDER BY f.id DESC";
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
        String sql = "SELECT " + COLUMNS
                + " FROM fields f JOIN users u ON u.id = f.owner_id WHERE f.id = ?";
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
                + "description, image_url, price_normal, price_peak, approval_status, status) "
                + "VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)";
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
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public void update(Field field) throws SQLException {
        String sql = "UPDATE fields SET name = ?, size = ?, surface = ?, address = ?, district = ?, "
                + "city = ?, description = ?, image_url = ?, price_normal = ?, price_peak = ?, status = ? "
                + "WHERE id = ?";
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
            st.setInt(12, field.getId());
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
}
