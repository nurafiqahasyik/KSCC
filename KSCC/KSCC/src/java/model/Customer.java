package model;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

public class Customer {
    private int custID;
    private String custName;
    private String custEmail;
    private String custPhoneNum;
    private String custPassword;
    private String custImageProfile;
    private String custStatus;
    private LocalDate joinedDate;
    private Boolean isEligible;
         
    public static final String STATUS_ACTIVE = "Active";
    public static final String STATUS_NOT_ACTIVE = "Not Active";

    private int bookingCount;       // dikira dari table booking

    public Customer() {}
    public Customer(int custID, String custName, String custEmail, String custPhoneNum, String custPassword, String custImageProfile, String custStatus, LocalDate joinedDate, Boolean isEligible) {
        this.custID = custID;
        this.custName = custName;
        this.custEmail = custEmail;
        this.custPhoneNum = custPhoneNum;
        this.custPassword = custPassword;
        this.custImageProfile = custImageProfile;
        this.custStatus = custStatus;
        this.joinedDate = joinedDate;
        this.isEligible = isEligible;
    }

    public int getCustID() {
        return custID;
    }

    public void setCustID(int custID) {
        this.custID = custID;
    }

    public String getCustName() {
        return custName;
    }

    public void setCustName(String custName) {
        this.custName = custName;
    }

    public String getCustEmail() {
        return custEmail;
    }

    public void setCustEmail(String custEmail) {
        this.custEmail = custEmail;
    }

    public String getCustPhoneNum() {
        return custPhoneNum;
    }

    public void setCustPhoneNum(String custPhoneNum) {
        this.custPhoneNum = custPhoneNum;
    }

    public String getCustPassword() {
        return custPassword;
    }

    public void setCustPassword(String custPassword) {
        this.custPassword = custPassword;
    }

    public String getCustImageProfile() {
        return custImageProfile;
    }

    public void setCustImageProfile(String custImageProfile) {
        this.custImageProfile = custImageProfile;
    }

    public String getCustStatus() {
        return custStatus;
    }

    public void setCustStatus(String custStatus) {
        this.custStatus = custStatus;
    }

    public Boolean getIsEligible() {
        return isEligible;
    }

    public void setIsEligible(Boolean isEligible) {
        this.isEligible = true;
    }
    public LocalDate getJoinedDate() { return joinedDate; }
    public void setJoinedDate(LocalDate joinedDate) { this.joinedDate = joinedDate; }

    public int getBookingCount() { return bookingCount; }
    public void setBookingCount(int bookingCount) { this.bookingCount = bookingCount; }

    // ===== Helper methods (business logic) =====

    /** Akaun ni active ke tak. */
    public boolean isActive() {
        return STATUS_ACTIVE.equalsIgnoreCase(custStatus);
    }

    /** Tukar status jadi Not Active. */
    public void deactivate() {
        this.custStatus = STATUS_NOT_ACTIVE;
    }

    /** Tukar status jadi Active balik. */
    public void activate() {
        this.custStatus = STATUS_ACTIVE;
    }

    /** Pernah book dengan KSCC sekurang-kurangnya sekali. */
    public boolean hasBookedBefore() {
        return bookingCount > 0;
    }

    /** Layak dapat discount: akaun active DAN dah pernah book. */
    public boolean canGetDiscount() {
        return isActive() && isEligible;
    }

    /** Kemas kini isEligible berdasarkan bookingCount (panggil lepas booking berjaya). */
    public void refreshEligibility() {
        this.isEligible = hasBookedBefore();
    }

    /** Check format nombor telefon (9-12 digit). */
    public boolean hasValidPhone() {
        return custPhoneNum != null && custPhoneNum.matches("\\d{9,12}");
    }

    /** Check format email asas. */
    public boolean hasValidEmail() {
        return custEmail != null && custEmail.matches("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$");
    }

    /** Check semua maklumat wajib dah diisi. */
    public boolean isValid() {
        return custName != null && !custName.trim().isEmpty()
                && hasValidEmail() && hasValidPhone();
    }

    /** Joined date dalam format dd/MM/yyyy, contoh 17/07/2026. */
    public String getFormattedJoinedDate() {
        if (joinedDate == null) return "-";
        return joinedDate.format(DateTimeFormatter.ofPattern("dd/MM/yyyy"));
    }

    /** Email disorok, contoh ai****@gmail.com (untuk paparan public). */
    public String getMaskedEmail() {
        if (custEmail == null || !custEmail.contains("@")) return "";
        int at = custEmail.indexOf('@');
        String name = custEmail.substring(0, at);
        String visible = name.length() <= 2 ? name : name.substring(0, 2);
        return visible + "****" + custEmail.substring(at);
    }

    /** Kalau takde gambar profile, guna default. */
    public String getProfileImageOrDefault() {
        return (custImageProfile == null || custImageProfile.isEmpty())
                ? "images/default-profile.png" : custImageProfile;
    }

    @Override
    public String toString() {
        return "Customer{id=" + custID + ", name=" + custName + ", status=" + custStatus + "}";
    }
    
}

    

