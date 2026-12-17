package dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

import model.Booking;

public class BookingDA {

    // Query asas: booking + customer + staff + package + info payment
    private static final String BASE =
        "SELECT b.*, c.custName, c.custEmail, s.staffName, "
      + "       pk.packageName, pk.price AS packagePrice, pk.duration AS packageDuration, "
      + "  (SELECT COALESCE(SUM(p.AMOUNTPAID),0) FROM payment p WHERE p.BOOKINGID = b.bookID) AS amountPaid, "
      + "  0 AS subtotal, 0 AS discount, NULL AS discountType, "   // column ni tak wujud dalam table payment
      + "  (SELECT GROUP_CONCAT(a.addOnName SEPARATOR ', ') FROM booking_addon ba "
      + "     JOIN add_on a ON a.addOnID = ba.addOnID WHERE ba.bookID = b.bookID) AS addOns "
      + "FROM booking b "
      + "JOIN customer c ON c.custID = b.custID "
      + "LEFT JOIN staff s ON s.staffID = b.staffID "
      + "LEFT JOIN package pk ON pk.packageID = b.packageID ";

    /** Semua booking, yang terbaru dulu. */
    public List<Booking> getAll() {
        List<Booking> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(BASE + "ORDER BY b.bookDate DESC, b.bookID DESC");
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** My Bookings (customer): booking Pending/Approved milik customer ini, boleh tapis. */
    public List<Booking> getByCustomerEmail(String email, String status, String pkg,
                                            int day, int month, int year) {
        List<Booking> list = new ArrayList<>();
        String sql = BASE
                + "WHERE c.custEmail = ? "
                + "AND b.bookingStatus IN ('Pending Verification', 'Approved', 'Rejected') "
                + "AND (? = '' OR b.bookingStatus = ?) "
                + "AND (? = '' OR pk.packageName = ?) "
                + "AND (? = 0 OR DAY(b.checkInDate) = ?) "
                + "AND (? = 0 OR MONTH(b.checkInDate) = ?) "
                + "AND (? = 0 OR YEAR(b.checkInDate) = ?) "
                + "ORDER BY b.checkInDate";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            int i = 1;
            ps.setString(i++, email);
            ps.setString(i++, status); ps.setString(i++, status);
            ps.setString(i++, pkg);    ps.setString(i++, pkg);
            ps.setInt(i++, day);       ps.setInt(i++, day);
            ps.setInt(i++, month);     ps.setInt(i++, month);
            ps.setInt(i++, year);      ps.setInt(i++, year);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Semua booking satu customer (untuk Manage Customer > View Bookings). */
    public List<Booking> getByCustID(int custID) {
        List<Booking> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     BASE + "WHERE b.custID = ? ORDER BY b.bookDate DESC, b.bookID DESC")) {
            ps.setInt(1, custID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** Satu booking (untuk page details). */
    public Booking getById(String bookID) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(BASE + "WHERE b.bookID = ?")) {
            ps.setString(1, bookID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** Untuk 4 kad atas: [total, pending verification, active/ongoing, completed today]. */
    public int[] getStats() {
        String sql = "SELECT COUNT(*), "
                   + " SUM(bookingStatus = 'Pending Verification'), "
                   + " SUM(bookingStatus = 'Approved' AND CURDATE() BETWEEN checkInDate AND checkOutDate), "
                   + " SUM(bookingStatus = 'Completed' AND checkOutDate = CURDATE()) "
                   + "FROM booking";
        int[] stats = new int[4];
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                for (int i = 0; i < 4; i++) stats[i] = rs.getInt(i + 1);   // NULL jadi 0
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return stats;
    }

    // ===== Action =====

    /** Approve: booking jadi Approved, payment yang Pending jadi Approved. */
    public boolean approve(String bookID) {
        return changeStatus(bookID, Booking.APPROVED, Booking.PENDING, "Approved", null);
    }

    /** Reject: booking jadi Rejected, payment yang Pending jadi Rejected + sebab. */
    public boolean reject(String bookID, String reason) {
        return changeStatus(bookID, Booking.REJECTED, Booking.PENDING, "Rejected", reason);
    }

    /** Mark as completed (hanya booking yang Approved). */
    public boolean complete(String bookID) {
        return changeStatus(bookID, Booking.COMPLETED, Booking.APPROVED, null, null);
    }

    /**
     * Tukar status booking (hanya kalau status semasa = fromStatus),
     * dan kalau payStatus ada, kemas kini payment yang masih Pending. Satu transaction.
     */
    private boolean changeStatus(String bookID, String newStatus, String fromStatus,
                                 String payStatus, String reason) {
        Connection con = null;
        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            int rows;
            try (PreparedStatement ps = con.prepareStatement(
                    "UPDATE booking SET bookingStatus = ? WHERE bookID = ? AND bookingStatus = ?")) {
                ps.setString(1, newStatus);
                ps.setString(2, bookID);
                ps.setString(3, fromStatus);
                rows = ps.executeUpdate();
            }
            if (rows == 0) {            // status dah bukan yang dijangka
                con.rollback();
                return false;
            }

            if (payStatus != null) {
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE payment SET PAYMENTSTATUS = ?, REJECTIONREASON = ? "
                      + "WHERE BOOKINGID = ? AND PAYMENTSTATUS = 'Pending'")) {
                    ps.setString(1, payStatus);
                    ps.setString(2, reason);
                    ps.setString(3, bookID);
                    ps.executeUpdate();
                }
            }
            con.commit();
            return true;

        } catch (SQLException e) {
            e.printStackTrace();
            try { if (con != null) con.rollback(); } catch (SQLException ignore) { }
            return false;
        } finally {
            try { if (con != null) con.close(); } catch (SQLException ignore) { }
        }
    }

    private Booking mapRow(ResultSet rs) throws SQLException {
        Booking b = new Booking();
        b.setBookID(rs.getString("bookID"));
        b.setOrganizationName(rs.getString("organizationName"));
        b.setCoordinatorName(rs.getString("coordinatorName"));
        b.setBookingStatus(rs.getString("bookingStatus"));
        b.setPaymentOption(rs.getString("paymentOption"));
        b.setRemarks(rs.getString("remarks"));
        b.setNumberOfPax(rs.getInt("numberOfPax"));
        b.setCustID(rs.getInt("custID"));
        b.setTotAmount(rs.getDouble("totAmount"));
        b.setDepositAmount(rs.getDouble("depositAmount"));
        b.setBalanceAmount(rs.getDouble("balanceAmount"));

        java.sql.Date d;
        if ((d = rs.getDate("bookDate")) != null)     b.setBookDate(d.toLocalDate());
        if ((d = rs.getDate("checkInDate")) != null)  b.setCheckInDate(d.toLocalDate());
        if ((d = rs.getDate("checkOutDate")) != null) b.setCheckOutDate(d.toLocalDate());

        b.setCustomerName(rs.getString("custName"));
        b.setCustomerEmail(rs.getString("custEmail"));
        b.setStaffName(rs.getString("staffName"));
        b.setPackageName(rs.getString("packageName"));
        b.setPackageDuration(rs.getString("packageDuration"));
        b.setPackagePrice(rs.getDouble("packagePrice"));
        b.setAmountPaid(rs.getDouble("amountPaid"));
        b.setSubtotal(rs.getDouble("subtotal"));
        b.setDiscount(rs.getDouble("discount"));
        b.setDiscountType(rs.getString("discountType"));
        b.setAddOns(rs.getString("addOns"));
        return b;
    }
}