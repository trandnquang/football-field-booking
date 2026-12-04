package model;

/**
 * Dịch vụ đi kèm do chủ sân khai cho từng sân:
 * nước uống, bib, bóng, trọng tài...
 * status: ACTIVE (đang bán), INACTIVE (tạm ngưng).
 */
public class ServiceItem {

    private int id;
    private int fieldId;
    private String name;
    private int price; // VNĐ / đơn vị
    private String status;

    public ServiceItem() {
    }

    public ServiceItem(int id, int fieldId, String name, int price, String status) {
        this.id = id;
        this.fieldId = fieldId;
        this.name = name;
        this.price = price;
        this.status = status;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getFieldId() { return fieldId; }
    public void setFieldId(int fieldId) { this.fieldId = fieldId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public int getPrice() { return price; }
    public void setPrice(int price) { this.price = price; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
