
package dao;

import model.Admin;
import java.sql.*;

public class AdminDA {

    public Admin loginAdmin(String email) {

        String sql = "SELECT adminID, adminName, adminEmail, "
                   + "adminPhoneNum, adminPassword "
                   + "FROM admin WHERE adminEmail = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Admin admin = new Admin();

                    admin.setAdminID(rs.getInt("adminID"));
                    admin.setAdminName(rs.getString("adminName"));
                    admin.setAdminEmail(rs.getString("adminEmail"));
                    admin.setAdminPhoneNum(rs.getString("adminPhoneNum"));
                    admin.setAdminPassword(rs.getString("adminPassword"));

                    return admin;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }
}
