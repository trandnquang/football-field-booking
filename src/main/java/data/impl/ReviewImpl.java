package data.impl;

import data.dao.ReviewDao;
import data.driver.MySQLDriver;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Review;

/** Cài đặt ReviewDao bằng JDBC thuần. */
public class ReviewImpl implements ReviewDao {

    private static final String COLUMNS = "r.id, r.booking_id, r.user_id, u.full_name AS user_name, "
            + "r.field_id, f.name AS field_name, r.rating, r.comment, r.owner_reply, "
            + "r.status, r.created_at";
    private static final String FROM = " FROM reviews r "
            + "JOIN users u ON u.id = r.user_id JOIN fields f ON f.id = r.field_id ";

    private Review mapRow(ResultSet rs) throws SQLException {
        Review r = new Review();
        r.setId(rs.getInt("id"));
        r.setBookingId(rs.getInt("booking_id"));
        r.setUserId(rs.getInt("user_id"));
        r.setUserName(rs.getString("user_name"));
        r.setFieldId(rs.getInt("field_id"));
        r.setFieldName(rs.getString("field_name"));
        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        r.setOwnerReply(rs.getString("owner_reply"));
        r.setStatus(rs.getString("status"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        return r;
    }

    private List<Review> queryList(String sql, Object... params) throws SQLException {
        List<Review> list = new ArrayList<>();
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                st.setObject(i + 1, params[i]);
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
    public List<Review> findVisibleByField(int fieldId, int offset, int limit) throws SQLException {
        return findVisibleByField(fieldId, null, offset, limit);
    }

    @Override
    public List<Review> findVisibleByField(int fieldId, Integer rating, int offset, int limit) throws SQLException {
        if (rating != null && rating >= 1 && rating <= 5) {
            String sql = "SELECT " + COLUMNS + FROM
                    + "WHERE r.field_id = ? AND r.status = 'VISIBLE' AND r.rating = ? "
                    + "ORDER BY r.created_at DESC LIMIT ? OFFSET ?";
            return queryList(sql, fieldId, rating, limit, offset);
        }
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE r.field_id = ? AND r.status = 'VISIBLE' "
                + "ORDER BY r.created_at DESC LIMIT ? OFFSET ?";
        return queryList(sql, fieldId, limit, offset);
    }

    @Override
    public Review findByBookingId(int bookingId) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "WHERE r.booking_id = ?";
        List<Review> list = queryList(sql, bookingId);
        return list.isEmpty() ? null : list.get(0);
    }

    @Override
    public List<Review> findAll() throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM + "ORDER BY r.created_at DESC LIMIT 200";
        return queryList(sql);
    }

    @Override
    public List<Review> findByOwner(int ownerId) throws SQLException {
        String sql = "SELECT " + COLUMNS + FROM
                + "WHERE f.owner_id = ? ORDER BY r.created_at DESC LIMIT 100";
        return queryList(sql, ownerId);
    }

    @Override
    public int insert(Review review) throws SQLException {
        String sql = "INSERT INTO reviews(booking_id, user_id, field_id, rating, comment, status) "
                + "VALUES(?,?,?,?,?,'VISIBLE')";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            st.setInt(1, review.getBookingId());
            st.setInt(2, review.getUserId());
            st.setInt(3, review.getFieldId());
            st.setInt(4, review.getRating());
            st.setString(5, review.getComment());
            st.executeUpdate();
            try (ResultSet rs = st.getGeneratedKeys()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    @Override
    public int insertAndRefreshRatingTransactional(Review review) throws SQLException {
        try (Connection con = MySQLDriver.getConnection()) {
            con.setAutoCommit(false);
            try {
                // Khóa dòng sân để đồng bộ khi nhiều người đánh giá cùng lúc
                try (PreparedStatement lockSt = con.prepareStatement("SELECT id FROM fields WHERE id = ? FOR UPDATE")) {
                    lockSt.setInt(1, review.getFieldId());
                    lockSt.executeQuery();
                }

                int reviewId = 0;
                String insertSql = "INSERT INTO reviews(booking_id, user_id, field_id, rating, comment, status) "
                        + "VALUES(?,?,?,?,?,'VISIBLE')";
                try (PreparedStatement st = con.prepareStatement(insertSql, Statement.RETURN_GENERATED_KEYS)) {
                    st.setInt(1, review.getBookingId());
                    st.setInt(2, review.getUserId());
                    st.setInt(3, review.getFieldId());
                    st.setInt(4, review.getRating());
                    st.setString(5, review.getComment());
                    st.executeUpdate();
                    try (ResultSet rs = st.getGeneratedKeys()) {
                        if (rs.next()) {
                            reviewId = rs.getInt(1);
                        }
                    }
                }
                refreshFieldRatingInTx(con, review.getFieldId());
                con.commit();
                return reviewId;
            } catch (SQLException | RuntimeException e) {
                try {
                    con.rollback();
                } catch (SQLException ignored) {
                }
                throw e;
            } finally {
                try {
                    con.setAutoCommit(true);
                } catch (SQLException ignored) {
                }
            }
        }
    }

    @Override
    public void updateStatusAndRefreshRatingTransactional(int reviewId, int fieldId, String status)
            throws SQLException {
        try (Connection con = MySQLDriver.getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement lockSt = con.prepareStatement("SELECT id FROM fields WHERE id = ? FOR UPDATE")) {
                    lockSt.setInt(1, fieldId);
                    lockSt.executeQuery();
                }
                try (PreparedStatement st = con.prepareStatement("UPDATE reviews SET status = ? WHERE id = ?")) {
                    st.setString(1, status);
                    st.setInt(2, reviewId);
                    st.executeUpdate();
                }
                refreshFieldRatingInTx(con, fieldId);
                con.commit();
            } catch (SQLException | RuntimeException e) {
                try {
                    con.rollback();
                } catch (SQLException ignored) {
                }
                throw e;
            } finally {
                try {
                    con.setAutoCommit(true);
                } catch (SQLException ignored) {
                }
            }
        }
    }

    /** Tính lại avg_rating và review_count cho bảng fields trên cùng Connection transaction. */
    private void refreshFieldRatingInTx(Connection con, int fieldId) throws SQLException {
        double avg = 0;
        int count = 0;
        String statsSql = "SELECT COALESCE(AVG(rating),0), COUNT(*) FROM reviews "
                + "WHERE field_id = ? AND status = 'VISIBLE'";
        try (PreparedStatement st = con.prepareStatement(statsSql)) {
            st.setInt(1, fieldId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    avg = Math.round(rs.getDouble(1) * 10) / 10.0;
                    count = rs.getInt(2);
                }
            }
        }
        try (PreparedStatement up = con.prepareStatement(
                "UPDATE fields SET avg_rating = ?, review_count = ? WHERE id = ?")) {
            up.setDouble(1, avg);
            up.setInt(2, count);
            up.setInt(3, fieldId);
            up.executeUpdate();
        }
    }

    @Override
    public void updateOwnerReply(int id, String reply) throws SQLException {
        String sql = "UPDATE reviews SET owner_reply = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, reply);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public void updateStatus(int id, String status) throws SQLException {
        String sql = "UPDATE reviews SET status = ? WHERE id = ?";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setString(1, status);
            st.setInt(2, id);
            st.executeUpdate();
        }
    }

    @Override
    public double[] ratingStats(int fieldId) throws SQLException {
        String sql = "SELECT COALESCE(AVG(rating),0), COUNT(*) FROM reviews "
                + "WHERE field_id = ? AND status = 'VISIBLE'";
        try (Connection con = MySQLDriver.getConnection();
             PreparedStatement st = con.prepareStatement(sql)) {
            st.setInt(1, fieldId);
            try (ResultSet rs = st.executeQuery()) {
                if (rs.next()) {
                    return new double[]{rs.getDouble(1), rs.getInt(2)};
                }
                return new double[]{0, 0};
            }
        }
    }
}
