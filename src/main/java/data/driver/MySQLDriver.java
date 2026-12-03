package data.driver;

import config.AppConfig;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Tao ket noi MySQL.
 * Khac voi ban mau cua thay: dung driver moi com.mysql.cj.jdbc.Driver
 * va nem SQLException ro rang thay vi tra null (tranh loi NullPointerException).
 * Moi lan goi tra ve mot Connection MOI; ben goi phai dong bang try-with-resources.
 */
public class MySQLDriver {

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Khong tim thay MySQL driver", e);
        }
        return DriverManager.getConnection(
                AppConfig.getDbUrl(), AppConfig.getDbUser(), AppConfig.getDbPass());
    }
}
