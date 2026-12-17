package model;
import java.sql.Date;

public class payment {
    private int paymentID;
    private String bookingID;
    private String customerName;
    private String organization;
    private String packageType;
    private String packageName;
    private Date checkInDate;
    private Date checkOutDate;
    private int pax;
    private String addOn;
    private double subtotal;
    private double discount;
    private String discountType;
    private double amount;
    private String paymentOption;
    private double amountPaid;
    private String receiptFile;
    private String paymentMethod;
    private Date paymentDate;
    private String paymentStatus;
    private String rejectionReason;

    public payment() {}

    // Payment ID Getters & Setters
    public int getPaymentID() { return paymentID; }
    public int getPaymentId() { return paymentID; }
    public void setPaymentID(int paymentID) { this.paymentID = paymentID; }
    public void setPaymentId(int paymentID) { this.paymentID = paymentID; }

    // Booking ID Getters & Setters
    public String getBookingID() { return bookingID; }
    public String getBookingId() { return bookingID; }
    public void setBookingID(String bookingID) { this.bookingID = bookingID; }
    public void setBookingId(String bookingID) { this.bookingID = bookingID; }

    // Customer Name
    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    // Organization / orgName
    public String getOrganization() { return organization; }
    public String getOrgName() { return organization; }
    public void setOrganization(String organization) { this.organization = organization; }
    public void setOrgName(String orgName) { this.organization = orgName; }

    // Package Type
    public String getPackageType() { return packageType; }
    public void setPackageType(String packageType) { this.packageType = packageType; }

    // Package Name
    public String getPackageName() { return packageName; }
    public void setPackageName(String packageName) { this.packageName = packageName; }

    // Dates
    public Date getCheckInDate() { return checkInDate; }
    public Date getStartDate() { return checkInDate; }
    public void setCheckInDate(Date checkInDate) { this.checkInDate = checkInDate; }
    public void setStartDate(Date startDate) { this.checkInDate = startDate; }

    public Date getCheckOutDate() { return checkOutDate; }
    public Date getEndDate() { return checkOutDate; }
    public void setCheckOutDate(Date checkOutDate) { this.checkOutDate = checkOutDate; }
    public void setEndDate(Date endDate) { this.checkOutDate = endDate; }

    // Pax
    public int getPax() { return pax; }
    public void setPax(int pax) { this.pax = pax; }

    // AddOn
    public String getAddOn() { return addOn; }
    public void setAddOn(String addOn) { this.addOn = addOn; }

    // Subtotal
    public double getSubtotal() { return subtotal; }
    public void setSubtotal(double subtotal) { this.subtotal = subtotal; }

    // Discount
    public double getDiscount() { return discount; }
    public void setDiscount(double discount) { this.discount = discount; }

    // Discount Type
    public String getDiscountType() { return discountType; }
    public void setDiscountType(String discountType) { this.discountType = discountType; }

    // Amount / Total
    public double getAmount() { return amount; }
    public double getTotalAmount() { return amount; }
    public void setAmount(double amount) { this.amount = amount; }
    public void setTotalAmount(double totalAmount) { this.amount = totalAmount; }

    // Payment Option (Deposit / Full)
    public String getPaymentOption() { return paymentOption; }
    public void setPaymentOption(String paymentOption) { this.paymentOption = paymentOption; }

    // Amount Paid
    public double getAmountPaid() { return amountPaid; }
    public void setAmountPaid(double amountPaid) { this.amountPaid = amountPaid; }

    // Receipt File
    public String getReceiptFile() { return receiptFile; }
    public void setReceiptFile(String receiptFile) { this.receiptFile = receiptFile; }

    // Payment Method
    public String getPaymentMethod() { return paymentMethod; }
    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

    // Payment Date
    public Date getPaymentDate() { return paymentDate; }
    public void setPaymentDate(Date paymentDate) { this.paymentDate = paymentDate; }

    // Payment Status
    public String getPaymentStatus() { return paymentStatus; }
    public String getStatus() { return paymentStatus; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }
    public void setStatus(String status) { this.paymentStatus = status; }

    // Rejection Reason
    public String getRejectionReason() { return rejectionReason; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }
}

