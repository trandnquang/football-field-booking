package model;

/**
 * Một dòng dịch vụ trong một lịch đặt (bảng booking_services).
 * priceSnapshot: giá dịch vụ tại thời điểm đặt, để sau này chủ sân
 * đổi giá thì lịch cũ vẫn giữ nguyên số tiền đã tính.
 */
public class BookingServiceItem {

    private int bookingId;
    private int serviceId;
    private String serviceName;
    private int quantity;
    private int priceSnapshot;

    public BookingServiceItem() {
    }

    public BookingServiceItem(int bookingId, int serviceId, String serviceName,
                              int quantity, int priceSnapshot) {
        this.bookingId = bookingId;
        this.serviceId = serviceId;
        this.serviceName = serviceName;
        this.quantity = quantity;
        this.priceSnapshot = priceSnapshot;
    }

    public int getBookingId() { return bookingId; }
    public void setBookingId(int bookingId) { this.bookingId = bookingId; }
    public int getServiceId() { return serviceId; }
    public void setServiceId(int serviceId) { this.serviceId = serviceId; }
    public String getServiceName() { return serviceName; }
    public void setServiceName(String serviceName) { this.serviceName = serviceName; }
    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }
    public int getPriceSnapshot() { return priceSnapshot; }
    public void setPriceSnapshot(int priceSnapshot) { this.priceSnapshot = priceSnapshot; }
}
