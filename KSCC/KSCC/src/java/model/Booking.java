package model;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

public class Booking {

    public static final String PENDING   = "Pending Verification";
    public static final String APPROVED  = "Approved";
    public static final String REJECTED  = "Rejected";
    public static final String COMPLETED = "Completed";

    // ===== ikut table booking =====
    private String bookID, organizationName, coordinatorName, bookingStatus, paymentOption, remarks;
    private LocalDate bookDate, checkInDate, checkOutDate;
    private int numberOfPax, custID;
    private double totAmount, depositAmount, balanceAmount;

    // ===== dari join (untuk paparan) =====
    private String customerName, customerEmail, staffName, packageName, packageDuration, addOns, discountType;
    private double packagePrice, amountPaid, subtotal, discount;

    public Booking() { }

    // ===== Getters & Setters =====
    public String getBookID() { return bookID; }
    public void setBookID(String v) { bookID = v; }
    public String getOrganizationName() { return organizationName; }
    public void setOrganizationName(String v) { organizationName = v; }
    public String getCoordinatorName() { return coordinatorName; }
    public void setCoordinatorName(String v) { coordinatorName = v; }
    public String getBookingStatus() { return bookingStatus; }
    public void setBookingStatus(String v) { bookingStatus = v; }
    public String getPaymentOption() { return paymentOption; }
    public void setPaymentOption(String v) { paymentOption = v; }
    public String getRemarks() { return remarks; }
    public void setRemarks(String v) { remarks = v; }
    public LocalDate getBookDate() { return bookDate; }
    public void setBookDate(LocalDate v) { bookDate = v; }
    public LocalDate getCheckInDate() { return checkInDate; }
    public void setCheckInDate(LocalDate v) { checkInDate = v; }
    public LocalDate getCheckOutDate() { return checkOutDate; }
    public void setCheckOutDate(LocalDate v) { checkOutDate = v; }
    public int getNumberOfPax() { return numberOfPax; }
    public void setNumberOfPax(int v) { numberOfPax = v; }
    public int getCustID() { return custID; }
    public void setCustID(int v) { custID = v; }
    public double getTotAmount() { return totAmount; }
    public void setTotAmount(double v) { totAmount = v; }
    public double getDepositAmount() { return depositAmount; }
    public void setDepositAmount(double v) { depositAmount = v; }
    public double getBalanceAmount() { return balanceAmount; }
    public void setBalanceAmount(double v) { balanceAmount = v; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String v) { customerName = v; }
    public String getCustomerEmail() { return customerEmail; }
    public void setCustomerEmail(String v) { customerEmail = v; }
    public String getStaffName() { return staffName; }
    public void setStaffName(String v) { staffName = v; }
    public String getPackageName() { return packageName; }
    public void setPackageName(String v) { packageName = v; }
    public String getPackageDuration() { return packageDuration; }
    public void setPackageDuration(String v) { packageDuration = v; }
    public String getAddOns() { return addOns; }
    public void setAddOns(String v) { addOns = v; }
    public String getDiscountType() { return discountType; }
    public void setDiscountType(String v) { discountType = v; }
    public double getPackagePrice() { return packagePrice; }
    public void setPackagePrice(double v) { packagePrice = v; }
    public double getAmountPaid() { return amountPaid; }
    public void setAmountPaid(double v) { amountPaid = v; }
    public double getSubtotal() { return subtotal; }
    public void setSubtotal(double v) { subtotal = v; }
    public double getDiscount() { return discount; }
    public void setDiscount(double v) { discount = v; }

    // ===== Helper methods (status) =====
    public boolean isPending()   { return PENDING.equals(bookingStatus); }
    public boolean isApproved()  { return APPROVED.equals(bookingStatus); }

    /** Teks status untuk admin DAN page customer. */
    public String getStatusLabel() {
        if (APPROVED.equals(bookingStatus))  return "Booking Approved";
        if (REJECTED.equals(bookingStatus))  return "Booking Rejected";
        if (COMPLETED.equals(bookingStatus)) return "Completed";
        return "Pending Verification";
    }

    /** Class CSS: pending (kuning), approved (biru), rejected (merah), completed (hijau). */
    public String getStatusClass() {
        if (APPROVED.equals(bookingStatus))  return "approved";
        if (REJECTED.equals(bookingStatus))  return "rejected";
        if (COMPLETED.equals(bookingStatus)) return "completed";
        return "pending";
    }

    // ===== Helper methods (paparan) =====
    private static String rm(double v) { return String.format("RM %,.2f", v); }

    public String getEventDateText() {
        if (checkInDate == null) return "-";
        DateTimeFormatter f = DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH);
        if (checkOutDate == null || checkOutDate.equals(checkInDate)) return checkInDate.format(f);
        return checkInDate.format(f) + " \u2013 " + checkOutDate.format(f);
    }

    public String getTotAmountText()  { return rm(totAmount); }
    public String getAmountPaidText() { return rm(amountPaid); }
    public String getSubtotalText()   { return rm(subtotal > 0 ? subtotal : totAmount + discount); }
    public String getDiscountText()   { return discount > 0 ? "- " + rm(discount) : "-"; }
    public String getDiscountLabel()  { return (discountType == null || discountType.isEmpty()) ? "DISCOUNT" : discountType; }
    public String getPackageRateText() {
        return (packageDuration == null ? "" : packageDuration + " \u2013 ") + rm(packagePrice) + "/PAX";
    }
    public String getAddOnsText() { return (addOns == null || addOns.isEmpty()) ? "-" : addOns; }

    // ===== Helper untuk page My Bookings (customer) =====
    /** Berapa hari lagi sebelum check-in (untuk syarat cancel < 7 hari). */
    public long getDaysLeft() {
        if (checkInDate == null) return 9999;
        return java.time.temporal.ChronoUnit.DAYS.between(LocalDate.now(), checkInDate);
    }

    /** Contoh: "13 Oct - 15 Oct 2026". */
    public String getDateRangeText() {
        if (checkInDate == null) return "-";
        DateTimeFormatter a = DateTimeFormatter.ofPattern("dd MMM", Locale.ENGLISH);
        DateTimeFormatter z = DateTimeFormatter.ofPattern("dd MMM yyyy", Locale.ENGLISH);
        LocalDate end = (checkOutDate == null) ? checkInDate : checkOutDate;
        return checkInDate.format(a) + " - " + end.format(z);
    }

    /** Tarikh tempahan dibuat, contoh "19/06/2026". */
    public String getBookDateText() {
        return bookDate == null ? "-" : bookDate.format(DateTimeFormatter.ofPattern("dd/MM/yyyy", Locale.ENGLISH));
    }
}
