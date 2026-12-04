package model;

import java.sql.Timestamp;

/**
 * Đánh giá sân của người chơi sau khi đá xong.
 * Mỗi lịch COMPLETED chỉ được đánh giá đúng 1 lần (booking_id UNIQUE).
 * status: VISIBLE (hiển thị công khai), HIDDEN (Admin ẩn khi vi phạm).
 * ownerReply: chủ sân trả lời bình luận (có thể null).
 */
public class Review {

    private int id;
    private int bookingId;
    private int userId;
    private String userName;
    private int fieldId;
    private String fieldName;
    private int rating; // 1..5 sao
    private String comment;
    private String ownerReply;
    private String status;
    private Timestamp createdAt;

    public Review() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }
    public int getFieldId() { return fieldId; }
    public void setFieldId(int fieldId) { this.fieldId = fieldId; }
    public String getFieldName() { return fieldName; }
    public void setFieldName(String fieldName) { this.fieldName = fieldName; }
    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }
    public String getComment() { return comment; }
    public void setComment(String comment) { this.comment = comment; }
    public String getOwnerReply() { return ownerReply; }
    public void setOwnerReply(String ownerReply) { this.ownerReply = ownerReply; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
