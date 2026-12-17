
package dao;

import model.Staff;
import java.sql.*;

public class StaffDA {

    public Staff loginStaff(String email) {

        String sql = "SELECT staffID, staffName, staffEmail, "
                   + "staffPhoneNumber, staffPassword "
                   + "FROM staff WHERE staffEmail = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    Staff staff = new Staff();

                    staff.setStaffID(rs.getInt("staffID"));
                    staff.setStaffName(rs.getString("staffName"));
                    staff.setStaffEmail(rs.getString("staffEmail"));
                    staff.setStaffPhoneNumber(rs.getString("staffPhoneNumber"));
                    staff.setStaffPassword(rs.getString("staffPassword"));

                    return staff;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }
}
