package service;

import data.dao.Database;
import data.dao.FieldDao;
import data.dao.ServiceDao;
import data.dao.UserDao;
import java.sql.SQLException;
import model.Field;
import model.ServiceItem;
import model.User;

/**
 * Nghiệp vụ sân bóng: chủ sân tạo sân (chờ duyệt), Admin duyệt,
 * kiểm tra quyền sở hữu chặt chẽ trước mọi thao tác sửa/đổi trạng thái/dịch vụ.
 */
public class FieldService {

    private final FieldDao fieldDao = Database.getFieldDao();
    private final ServiceDao serviceDao = Database.getServiceDao();
    private final UserDao userDao = Database.getUserDao();

    /** Kiểm tra quyền sở hữu: chỉ đúng chủ sân (owner_id) hoặc Admin mới được thao tác. */
    private boolean isOwnerOrAdmin(User currentUser, Field field) {
        return currentUser != null && field != null
                && (currentUser.isAdmin() || field.getOwnerId() == currentUser.getId());
    }

    /** Lấy thông tin sân nếu thuộc quyền sở hữu của currentUser (hoặc Admin), ngược lại trả null. */
    public Field getOwnedField(User currentUser, int fieldId) throws SQLException {
        Field field = fieldDao.findById(fieldId);
        return isOwnerOrAdmin(currentUser, field) ? field : null;
    }

    /**
     * Chủ sân tạo sân mới. Sân ở trạng thái PENDING chờ Admin duyệt.
     * Nếu tài khoản đang là CUSTOMER thì nâng lên OWNER.
     * Trả về lỗi tiếng Việt, hoặc null nếu thành công.
     */
    public String createField(User owner, Field field) throws SQLException {
        String error = validate(field);
        if (error != null) {
            return error;
        }
        field.setOwnerId(owner.getId());
        field.setApprovalStatus("PENDING");
        field.setStatus("ACTIVE");
        fieldDao.insert(field);
        if ("CUSTOMER".equals(owner.getRole())) {
            userDao.updateRole(owner.getId(), "OWNER");
            owner.setRole("OWNER");
        }
        return null;
    }

    /** Sửa sân: chỉ chủ sở hữu (hoặc Admin) mới sửa được. */
    public String updateField(User currentUser, Field field) throws SQLException {
        if (currentUser == null) {
            return "Bạn cần đăng nhập.";
        }
        Field existing = fieldDao.findById(field.getId());
        if (existing == null) {
            return "Không tìm thấy sân.";
        }
        if (!isOwnerOrAdmin(currentUser, existing)) {
            return "Bạn chỉ sửa được sân của mình.";
        }
        String error = validate(field);
        if (error != null) {
            return error;
        }
        if (!isValidFieldStatus(field.getStatus())) {
            field.setStatus(existing.getStatus());
        }
        field.setOwnerId(existing.getOwnerId());
        fieldDao.update(field);
        return null;
    }

    /** Chủ sân bật/tắt trạng thái hoạt động của sân (ACTIVE / MAINTENANCE / INACTIVE). */
    public String updateFieldStatus(User currentUser, int fieldId, String status) throws SQLException {
        if (currentUser == null) {
            return "Bạn cần đăng nhập.";
        }
        Field existing = fieldDao.findById(fieldId);
        if (existing == null) {
            return "Không tìm thấy sân.";
        }
        if (!isOwnerOrAdmin(currentUser, existing)) {
            return "Bạn chỉ cập nhật được trạng thái sân của mình.";
        }
        if (!isValidFieldStatus(status)) {
            return "Trạng thái sân không hợp lệ.";
        }
        fieldDao.updateStatus(fieldId, status);
        return null;
    }

    /** Chủ sân thêm dịch vụ đi kèm cho sân thuộc quyền sở hữu của mình. */
    public String createService(User currentUser, int fieldId, String name, int price) throws SQLException {
        Field existing = getOwnedField(currentUser, fieldId);
        if (existing == null) {
            return "Không tìm thấy sân thuộc quyền quản lý của bạn.";
        }
        if (name == null || name.isBlank() || price <= 0) {
            return "Tên dịch vụ và giá phải hợp lệ.";
        }
        serviceDao.insert(new ServiceItem(0, fieldId, name.trim(), price, "ACTIVE"));
        return null;
    }

    /** Chủ sân bật/tắt dịch vụ đi kèm trên sân thuộc quyền sở hữu của mình. */
    public String toggleService(User currentUser, int fieldId, int serviceId) throws SQLException {
        Field existing = getOwnedField(currentUser, fieldId);
        if (existing == null) {
            return "Không tìm thấy sân thuộc quyền quản lý của bạn.";
        }
        ServiceItem item = serviceDao.findById(serviceId);
        if (item == null || item.getFieldId() != fieldId) {
            return "Không tìm thấy dịch vụ thuộc sân này.";
        }
        String next = "ACTIVE".equals(item.getStatus()) ? "INACTIVE" : "ACTIVE";
        serviceDao.updateStatus(serviceId, next);
        return null;
    }

    private boolean isValidFieldStatus(String status) {
        return "ACTIVE".equals(status) || "MAINTENANCE".equals(status) || "INACTIVE".equals(status);
    }

    private String validate(Field f) {
        if (f.getName() == null || f.getName().isBlank()) {
            return "Vui lòng nhập tên sân.";
        }
        if (f.getSize() != 5 && f.getSize() != 7 && f.getSize() != 11) {
            return "Loại sân chỉ gồm 5, 7 hoặc 11 người.";
        }
        if (f.getPriceNormal() <= 0 || f.getPricePeak() <= 0) {
            return "Giá sân phải lớn hơn 0.";
        }
        if (f.getPricePeak() < f.getPriceNormal()) {
            return "Giá cao điểm không được thấp hơn giá thường.";
        }
        return null;
    }
}
