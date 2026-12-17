package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import model.Customer;


public class CustomerDA {

    // Untuk table Manage Customer: password & gambar tak perlu ambil
    private static final String SELECT_LIST =
            "SELECT c.custID, c.custName, c.custEmail, c.custPhoneNum, c.custStatus, "
          + "       c.isEligible, c.custJoinedDate, "
          + "       (SELECT COUNT(*) FROM booking b WHERE b.custID = c.custID) AS bookingCount "
          + "FROM customer c ORDER BY c.custID";

    /** Ambil semua customer (untuk doGet). */
    public List<Customer> getAll() {
        List<Customer> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(SELECT_LIST);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Ambil satu customer ikut ID (berguna untuk View Bookings nanti). */
    public Customer getById(int id) {
        String sql = "SELECT c.custID, c.custName, c.custEmail, c.custPhoneNum, c.custStatus, "
                   + "       c.isEligible, c.custJoinedDate, "
                   + "       (SELECT COUNT(*) FROM booking b WHERE b.custID = c.custID) AS bookingCount "
                   + "FROM customer c WHERE c.custID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Update nama & phone (butang Save). */
    public boolean update(int id, String name, String phone) {
        String sql = "UPDATE customer SET custName = ?, custPhoneNum = ? WHERE custID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name);
            ps.setString(2, phone);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Tukar status (butang Deactivate). */
    public boolean setStatus(int id, String status) {
        String sql = "UPDATE customer SET custStatus = ? WHERE custID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** Set isEligible (discount) untuk customer. */
    public boolean setEligible(int id, boolean eligible) {
        String sql = "UPDATE customer SET isEligible = ? WHERE custID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setBoolean(1, eligible);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    public boolean refreshEligibility(int id) {
        String sql = "UPDATE customer SET isEligible = "
                   + "(EXISTS (SELECT 1 FROM booking b WHERE b.custID = ?)) "
                   + "WHERE custID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);
            ps.setInt(2, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /** Login customer menggunakan email. */
    public Customer loginCustomer(String email) {

        String sql = "SELECT custID, custName, custEmail, "
                   + "custPhoneNum, custPassword, custStatus "
                   + "FROM customer WHERE custEmail = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    Customer c = new Customer();

                    c.setCustID(rs.getInt("custID"));
                    c.setCustName(rs.getString("custName"));
                    c.setCustEmail(rs.getString("custEmail"));
                    c.setCustPhoneNum(rs.getString("custPhoneNum"));
                    c.setCustPassword(rs.getString("custPassword"));
                    c.setCustStatus(rs.getString("custStatus"));

                    return c;
                }
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }

        return null;
    }


    /** Tukar satu row ResultSet jadi object Customer. */
    private Customer mapRow(ResultSet rs) throws SQLException {
        Customer c = new Customer();
        c.setCustID(rs.getInt("custID"));
        c.setCustName(rs.getString("custName"));
        c.setCustEmail(rs.getString("custEmail"));
        c.setCustPhoneNum(rs.getString("custPhoneNum"));
        c.setCustStatus(rs.getString("custStatus"));
        c.setIsEligible(rs.getBoolean("isEligible"));
        c.setBookingCount(rs.getInt("bookingCount"));

        Date joined = rs.getDate("custJoinedDate");
        if (joined != null) {
            c.setJoinedDate(joined.toLocalDate());
        }
        return c;
    }
    
}
