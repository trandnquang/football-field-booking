package model;

/**
 * Thanh toán cho một lịch đặt sân.
 * method: MOCK (giả lập) hoặc SEPAY (SePay Sandbox).
 * status: UNPAID, PAID, REFUNDED (đã ghi nhận hoàn cọc khi hủy lịch).
 * refundAmount: số tiền hoàn theo chính sách 12h/6h khi hủy lịch (VNĐ).
 */
public class Payment {

    private int id;
    private int bookingId;
    private int amount;
    private String method;
    private String status;
    private String transactionId;
    private int refundAmount;

    public Payment() {
    }

    public Payment(int id, int bookingId, int amount, String method,
                   String status, String transactionId) {
        this.id = id;
        this.bookingId = bookingId;
        this.amount = amount;
        this.method = method;
        this.status = status;
        this.transactionId = transactionId;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }
    public int getAmount() { return amount; }
    public void setAmount(int amount) { this.amount = amount; }
    public String getMethod() { return method; }
    public void setMethod(String method) { this.method = method; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getTransactionId() { return transactionId; }
    public void setTransactionId(String transactionId) { this.transactionId = transactionId; }
    public int getRefundAmount() { return refundAmount; }
    public void setRefundAmount(int refundAmount) { this.refundAmount = refundAmount; }
}
