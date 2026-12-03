package model;

import java.sql.Date;
import java.sql.Time;

/**
 * Mot lich dat san.
 * status: PENDING (cho thanh toan), CONFIRMED (da xac nhan),
 *         COMPLETED (da da xong), CANCELLED (da huy)
 */
public class Booking {

    private int id;
    private String bookingCode;
    private int userId;
    private String userName;
    private int fieldId;
    private String fieldName;
    private Date bookingDate;
    private Time startTime;
    private Time endTime;
    private int totalPrice;
    private String status;
    private String note;

    public Booking() {
    }

    public Booking(int id, String bookingCode, int userId, int fieldId,
                   Date bookingDate, Time startTime, Time endTime,
                   int totalPrice, String status, String note) {
        this.id = id;
        this.bookingCode = bookingCode;
        this.userId = userId;
        this.fieldId = fieldId;
        this.bookingDate = bookingDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.totalPrice = totalPrice;
        this.status = status;
        this.note = note;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getBookingCode() { return bookingCode; }
    public void setBookingCode(String bookingCode) { this.bookingCode = bookingCode; }
    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }
    public String getUserName() { return userName; }
    public void setUserName(String userName) { this.userName = userName; }
    public int getFieldId() { return fieldId; }
    public void setFieldId(int fieldId) { this.fieldId = fieldId; }
    public String getFieldName() { return fieldName; }
    public void setFieldName(String fieldName) { this.fieldName = fieldName; }
    public Date getBookingDate() { return bookingDate; }
    public void setBookingDate(Date bookingDate) { this.bookingDate = bookingDate; }
    public Time getStartTime() { return startTime; }
    public void setStartTime(Time startTime) { this.startTime = startTime; }
    public Time getEndTime() { return endTime; }
    public void setEndTime(Time endTime) { this.endTime = endTime; }
    public int getTotalPrice() { return totalPrice; }
    public void setTotalPrice(int totalPrice) { this.totalPrice = totalPrice; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
}
