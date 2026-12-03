package model;

/**
 * San bong do chu san dang len nen tang.
 * size: 5, 7 hoac 11 nguoi
 * approvalStatus: PENDING (cho duyet), APPROVED (da duyet), REJECTED (tu choi)
 * status: ACTIVE, MAINTENANCE (bao tri), INACTIVE
 * Gia tinh bang VND/gio, dung int de tranh sai so thap phan.
 */
public class Field {

    private int id;
    private int ownerId;
    private String ownerName;
    private String name;
    private int size;
    private String surface;
    private String address;
    private String district;
    private String city;
    private String description;
    private String imageUrl;
    private int priceNormal;
    private int pricePeak;
    private String approvalStatus;
    private String status;

    public Field() {
    }

    public Field(int id, int ownerId, String name, int size, String surface,
                 String address, String district, String city, String description,
                 String imageUrl, int priceNormal, int pricePeak,
                 String approvalStatus, String status) {
        this.id = id;
        this.ownerId = ownerId;
        this.name = name;
        this.size = size;
        this.surface = surface;
        this.address = address;
        this.district = district;
        this.city = city;
        this.description = description;
        this.imageUrl = imageUrl;
        this.priceNormal = priceNormal;
        this.pricePeak = pricePeak;
        this.approvalStatus = approvalStatus;
        this.status = status;
    }

    /** San co the dat duoc khi da duyet va dang hoat dong. */
    public boolean isBookable() {
        return "APPROVED".equals(approvalStatus) && "ACTIVE".equals(status);
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public int getOwnerId() { return ownerId; }
    public void setOwnerId(int ownerId) { this.ownerId = ownerId; }
    public String getOwnerName() { return ownerName; }
    public void setOwnerName(String ownerName) { this.ownerName = ownerName; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public int getSize() { return size; }
    public void setSize(int size) { this.size = size; }
    public String getSurface() { return surface; }
    public void setSurface(String surface) { this.surface = surface; }
    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }
    public String getDistrict() { return district; }
    public void setDistrict(String district) { this.district = district; }
    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public String getImageUrl() { return imageUrl; }
    public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
    public int getPriceNormal() { return priceNormal; }
    public void setPriceNormal(int priceNormal) { this.priceNormal = priceNormal; }
    public int getPricePeak() { return pricePeak; }
    public void setPricePeak(int pricePeak) { this.pricePeak = pricePeak; }
    public String getApprovalStatus() { return approvalStatus; }
    public void setApprovalStatus(String approvalStatus) { this.approvalStatus = approvalStatus; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}
