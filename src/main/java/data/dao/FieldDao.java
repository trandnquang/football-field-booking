package data.dao;

import java.sql.SQLException;
import java.util.List;
import model.Field;

/** Interface truy cap bang fields. Cai dat o data.impl.FieldImpl. */
public interface FieldDao {

    /** San da duyet, hien thi cong khai. keyword/size/city co the null (bo qua loc). */
    List<Field> findApproved(String keyword, Integer size, String city) throws SQLException;

    List<Field> findAll() throws SQLException;

    List<Field> findByOwner(int ownerId) throws SQLException;

    List<Field> findByApprovalStatus(String approvalStatus) throws SQLException;

    Field findById(int id) throws SQLException;

    int insert(Field field) throws SQLException;

    void update(Field field) throws SQLException;

    void updateApprovalStatus(int id, String approvalStatus) throws SQLException;

    void updateStatus(int id, String status) throws SQLException;
}
