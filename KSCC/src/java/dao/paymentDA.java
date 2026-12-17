package dao;

import dao.DBConnection;
import model.payment;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class paymentDA {

    // Payment sekarang cuma simpan data bayaran. Data lain diambil dari BOOKING / CUSTOMER / PACKAGE
    private static final String PAY_SELECT =
        "SELECT p.PAYMENTID, p.BOOKINGID, p.PAYMENTOPTION, p.AMOUNTPAID, p.RECEIPTFILE, "
      + "       p.PAYMENTMETHOD, p.PAYMENTDATE, p.PAYMENTSTATUS, p.REJECTIONREASON, "
      + "       c.custName AS CUSTOMERNAME, b.organizationName AS ORGANIZATION, "
      + "       pk.packageName AS PACKAGETYPE, pk.packageName AS PACKAGENAME, "
      + "       b.checkInDate AS CHECKINDATE, b.checkOutDate AS CHECKOUTDATE, b.numberOfPax AS PAX, "
      + "       (SELECT GROUP_CONCAT(a.addOnName SEPARATOR ', ') FROM booking_addon ba "
      + "          JOIN add_on a ON a.addOnID = ba.addOnID WHERE ba.bookID = b.bookID) AS ADDON, "
      + "       b.totAmount AS SUBTOTAL, 0 AS DISCOUNT, 'NONE' AS DISCOUNTTYPE, b.totAmount AS AMOUNT "
      + "FROM payment p "
      + "LEFT JOIN booking b ON b.bookID = p.BOOKINGID "
      + "LEFT JOIN customer c ON c.custID = b.custID "
      + "LEFT JOIN package pk ON pk.packageID = b.packageID ";

    private payment mapRow(ResultSet rs) throws SQLException {
        payment p = new payment();
        p.setPaymentID(rs.getInt("PAYMENTID"));
        p.setBookingID(rs.getString("BOOKINGID"));
        p.setCustomerName(rs.getString("CUSTOMERNAME"));
        
        try { p.setOrganization(rs.getString("ORGANIZATION")); } catch(Exception e) {}
        try { p.setPackageType(rs.getString("PACKAGETYPE")); } catch(Exception e) {}
        try { p.setPackageName(rs.getString("PACKAGENAME")); } catch(Exception e) {}
        try { p.setCheckInDate(rs.getDate("CHECKINDATE")); } catch(Exception e) {}
        try { p.setCheckOutDate(rs.getDate("CHECKOUTDATE")); } catch(Exception e) {}
        try { p.setPax(rs.getInt("PAX")); } catch(Exception e) {}
        try { p.setAddOn(rs.getString("ADDON")); } catch(Exception e) {}
        try { p.setSubtotal(rs.getDouble("SUBTOTAL")); } catch(Exception e) {}
        try { p.setDiscount(rs.getDouble("DISCOUNT")); } catch(Exception e) {}
        try { p.setDiscountType(rs.getString("DISCOUNTTYPE")); } catch(Exception e) {}
        p.setAmount(rs.getDouble("AMOUNT"));
        try { p.setPaymentOption(rs.getString("PAYMENTOPTION")); } catch(Exception e) {}
        try { p.setAmountPaid(rs.getDouble("AMOUNTPAID")); } catch(Exception e) {}
        try { p.setReceiptFile(rs.getString("RECEIPTFILE")); } catch(Exception e) {}
        p.setPaymentMethod(rs.getString("PAYMENTMETHOD"));
        p.setPaymentDate(rs.getDate("PAYMENTDATE"));
        p.setPaymentStatus(rs.getString("PAYMENTSTATUS"));
        try { p.setRejectionReason(rs.getString("REJECTIONREASON")); } catch(Exception e) {}
        return p;
    }

    public List<payment> getAllPayments() {
        List<payment> list = new ArrayList<>();
        String sql = PAY_SELECT + "ORDER BY p.PAYMENTID DESC";
        
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (Exception e) {
            System.err.println("[paymentDA Error] Failed to fetch payments:");
            e.printStackTrace();
        }
        return list;
    }

    public payment getPaymentByBookingID(String bookingID) {
        String sql = PAY_SELECT + "WHERE UPPER(p.BOOKINGID) = UPPER(?) ORDER BY p.PAYMENTID DESC LIMIT 1";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, bookingID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean updatePaymentStatus(String bookingID, String status, String reason) {
        String sql = "UPDATE payment SET PAYMENTSTATUS = ?, REJECTIONREASON = ? WHERE UPPER(BOOKINGID) = UPPER(?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, reason);
            ps.setString(3, bookingID);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updatePaymentStatus(int paymentID, String status) {
        String sql = "UPDATE payment SET PAYMENTSTATUS = ? WHERE PAYMENTID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, paymentID);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}