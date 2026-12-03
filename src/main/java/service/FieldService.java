package service;

import data.dao.Database;
import data.dao.FieldDao;
import data.dao.UserDao;
import java.sql.SQLException;
import model.Field;
import model.User;

/**
 * Nghiep vu san bong: chu san tao san (cho duyet), Admin duyet,
 * kiem tra quyen so huu truoc khi sua.
 */
public class FieldService {

    private final FieldDao fieldDao = Database.getFieldDao();
    private final UserDao userDao = Database.getUserDao();

    /**
     * Chu san tao san moi. San o trang thai PENDING cho Admin duyet.
     * Neu tai khoan dang la CUSTOMER thi nang len OWNER.
     * Tra ve loi tieng Viet, hoac null neu thanh cong.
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

    /** Sua san: chi chu so huu (hoac Admin) moi sua duoc. */
    public String updateField(User currentUser, Field field) throws SQLException {
        Field existing = fieldDao.findById(field.getId());
        if (existing == null) {
            return "Khong tim thay san.";
        }
        if (!currentUser.isAdmin() && existing.getOwnerId() != currentUser.getId()) {
            return "Ban chi sua duoc san cua minh.";
        }
        String error = validate(field);
        if (error != null) {
            return error;
        }
        field.setOwnerId(existing.getOwnerId());
        fieldDao.update(field);
        return null;
    }

    private String validate(Field f) {
        if (f.getName() == null || f.getName().isBlank()) {
            return "Vui long nhap ten san.";
        }
        if (f.getSize() != 5 && f.getSize() != 7 && f.getSize() != 11) {
            return "Loai san chi gom 5, 7 hoac 11 nguoi.";
        }
        if (f.getPriceNormal() <= 0 || f.getPricePeak() <= 0) {
            return "Gia san phai lon hon 0.";
        }
        if (f.getPricePeak() < f.getPriceNormal()) {
            return "Gia cao diem khong duoc thap hon gia thuong.";
        }
        return null;
    }
}
