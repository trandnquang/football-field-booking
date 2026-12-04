package model;

import java.sql.Timestamp;

/**
 * Thông báo trong web cho người dùng (đặt sân thành công, lịch bị hủy...).
 * Hiển thị ở chuông thông báo trên header.
 */
public class Notification {

    private int id;
    private int userId;
    private String title;
    private String content;
    private boolean read;
    private Timestamp createdAt;

    public Notification() {
    }

    public Notification(int userId, String title, String content) {
        this.userId = userId;
        this.title = title;
        this.content = content;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }
    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }
    public boolean isRead() { return read; }
    public void setRead(boolean read) { this.read = read; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
