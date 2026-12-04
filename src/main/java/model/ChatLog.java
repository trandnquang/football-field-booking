package model;

import java.sql.Timestamp;

/**
 * Một lượt hỏi/đáp với chatbot, lưu lại để Admin xem
 * người dùng hay hỏi gì và chatbot trả lời có đúng không.
 */
public class ChatLog {

    private int id;
    private Integer userId; // null nếu khách chưa đăng nhập
    private String question;
    private String answer;
    private String mode;    // GEMINI hoặc FAQ (chế độ dự phòng khi chưa có API key)
    private Timestamp createdAt;

    public ChatLog() {
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }
    public String getQuestion() { return question; }
    public void setQuestion(String question) { this.question = question; }
    public String getAnswer() { return answer; }
    public void setAnswer(String answer) { this.answer = answer; }
    public String getMode() { return mode; }
    public void setMode(String mode) { this.mode = mode; }
    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
