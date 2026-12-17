<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="java.util.List"%>
<%@ page import="java.util.ArrayList"%>
<%@ page import="dao.paymentDA"%>
<%@ page import="model.payment"%>

<%
    paymentDA dao = new paymentDA();
    List<payment> paymentList = dao.getAllPayments();
    if (paymentList == null) {
        paymentList = new ArrayList<payment>();
    }
    
    String filterBookingID = request.getParameter("bookingID");
    payment selectedPayment = null;
    if (filterBookingID != null && !filterBookingID.trim().isEmpty()) {
        selectedPayment = dao.getPaymentByBookingID(filterBookingID.trim());
    }

    String approvedParam = request.getParameter("approved");
    boolean isApprovedState = "true".equalsIgnoreCase(approvedParam) || (selectedPayment != null && "Approved".equalsIgnoreCase(selectedPayment.getPaymentStatus()));
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kuala Selangor Cabin Camp - Manage Payment</title>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }
        body { background-color: #d8eaf6; color: #0f172a; min-height: 100vh; padding-bottom: 50px; }

        /* Navigation Header */
        .navbar { background-color: #d8eaf6; display: flex; justify-content: space-between; align-items: center; padding: 14px 40px; border-bottom: 1px solid #bde0fe; }
        .brand-container { display: flex; align-items: center; gap: 12px; }
        .brand-logo { height: 40px; width: auto; }
        .brand-title { font-weight: 800; font-size: 15px; color: #0f172a; letter-spacing: 0.5px; }
        .nav-menu { display: flex; align-items: center; gap: 28px; }
        .nav-menu a { text-decoration: none; color: #334155; font-size: 13px; font-weight: 700; text-transform: uppercase; }
        .nav-menu a.active { color: #0f172a; font-weight: 800; border-bottom: 2px solid #0f172a; padding-bottom: 2px; }
        .btn-logout { background-color: #e53e3e; color: white; border: none; padding: 8px 20px; border-radius: 4px; font-weight: 700; font-size: 12px; cursor: pointer; text-transform: uppercase; }

        /* Main Container Card */
        .main-card { max-width: 1150px; margin: 30px auto; background: #ffffff; border-radius: 20px; padding: 35px 40px; box-shadow: 0 8px 25px rgba(0, 0, 0, 0.04); }
        .page-title { font-size: 28px; font-weight: 800; color: #0f172a; margin-bottom: 6px; }
        .page-subtitle { font-size: 13px; color: #64748b; margin-bottom: 25px; }

        /* Filter Bar */
        .filter-bar { display: flex; gap: 15px; align-items: center; margin-bottom: 25px; flex-wrap: wrap; }
        .search-container { position: relative; flex: 1; min-width: 260px; }
        .search-input { width: 100%; padding: 10px 16px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; outline: none; transition: border-color 0.2s; }
        .search-input:focus { border-color: #0284c7; box-shadow: 0 0 0 3px rgba(2, 132, 199, 0.1); }
        
        .date-input { padding: 10px 14px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; background-color: #ffffff; outline: none; cursor: pointer; color: #0f172a; font-weight: 600; }
        .date-input:focus { border-color: #0284c7; }

        .filter-select { padding: 10px 14px; border: 1px solid #cbd5e1; border-radius: 8px; font-size: 13px; background-color: #ffffff; outline: none; cursor: pointer; font-weight: 600; color: #0f172a; }
        .filter-select:focus { border-color: #0284c7; }

        .btn-reset-filters { background-color: #f1f5f9; color: #475569; border: 1px solid #cbd5e1; padding: 10px 16px; border-radius: 8px; font-size: 12px; font-weight: 700; cursor: pointer; transition: all 0.2s; }
        .btn-reset-filters:hover { background-color: #e2e8f0; color: #0f172a; }

        /* Overview Table */
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th { text-align: left; padding: 14px 16px; background-color: #216088; color: #ffffff; font-size: 12px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; }
        td { padding: 16px; border-bottom: 1px solid #e2e8f0; font-size: 13px; vertical-align: middle; color: #334155; }
        .booking-id-text { font-weight: 800; color: #0f172a; }
        .cust-org { font-weight: 700; color: #0f172a; }
        .cust-sub { font-size: 12px; color: #64748b; }

        /* Status Badges */
        .badge { padding: 5px 14px; border-radius: 20px; font-weight: 800; font-size: 11px; display: inline-block; text-transform: uppercase; }
        .badge-pending { background-color: #fef08a; color: #854d0e; }
        .badge-approved { background-color: #38bdf8; color: #0369a1; }
        .badge-rejected { background-color: #f87171; color: #7f1d1d; }
        .badge-cancelled { background-color: #e2e8f0; color: #475569; }

        /* Buttons & Actions */
        .btn-action { color: #0f172a; font-weight: 700; text-decoration: none; font-size: 12px; padding: 6px 14px; border: 1px solid #cbd5e1; border-radius: 6px; background: white; transition: all 0.2s; display: inline-block; }
        .btn-action:hover { background-color: #f1f5f9; border-color: #94a3b8; }

        /* Detail Verification Screen (Panels 6 & 8) */
        .detail-header { display: flex; align-items: center; gap: 15px; margin-bottom: 25px; }
        .detail-title { font-size: 26px; font-weight: 800; color: #0f172a; }

        .item-table { width: 100%; margin-bottom: 30px; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; }
        .item-table th { background-color: #64748b; color: #ffffff; padding: 12px 16px; font-size: 12px; }
        .item-table td { padding: 16px; background-color: #ffffff; }

        .section-heading { font-size: 15px; font-weight: 800; color: #0f172a; text-transform: uppercase; margin-bottom: 12px; border-bottom: 2px solid #e2e8f0; padding-bottom: 6px; }

        .payment-info-grid { display: grid; grid-template-columns: 220px 1fr; gap: 8px 20px; font-size: 13px; margin-bottom: 30px; }
        .info-label { font-weight: 700; color: #475569; text-transform: uppercase; }
        .info-value { font-weight: 700; color: #0f172a; }
        .file-link { color: #0284c7; font-weight: 800; text-decoration: underline; cursor: pointer; }

        .actions-box { background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 20px; margin-top: 20px; }
        .actions-desc { font-size: 13px; color: #64748b; margin-bottom: 15px; }

        .btn-group { display: flex; gap: 12px; align-items: center; }
        .btn-approve { background-color: #38bdf8; color: white; border: none; padding: 10px 24px; border-radius: 8px; font-weight: 800; cursor: pointer; font-size: 13px; }
        .btn-reject { background-color: #f87171; color: white; border: none; padding: 10px 24px; border-radius: 8px; font-weight: 800; cursor: pointer; font-size: 13px; }
        .btn-back { background-color: #0f172a; color: white; border: none; padding: 10px 24px; border-radius: 8px; font-weight: 800; cursor: pointer; text-decoration: none; font-size: 13px; display: inline-block; }

        .approved-banner { background-color: #f1f5f9; color: #0f172a; padding: 14px 20px; border-radius: 8px; font-weight: 700; font-size: 14px; margin-bottom: 15px; border-left: 4px solid #38bdf8; }

        /* Modal Box (Panel 7) */
        .modal-overlay { display: none; position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.6); justify-content: center; align-items: center; z-index: 2000; }
        .modal-box { background: #000000; color: #ffffff; width: 340px; padding: 25px 30px; border-radius: 12px; text-align: center; box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
        .modal-header { font-size: 16px; font-weight: 800; margin-bottom: 15px; letter-spacing: 0.5px; }
        .modal-body { font-size: 14px; margin-bottom: 25px; color: #e2e8f0; }
        .modal-actions { display: flex; justify-content: center; gap: 12px; }
        .btn-ok { background: #000000; color: #ffffff; border: 1px solid #ffffff; padding: 8px 24px; border-radius: 6px; font-weight: 800; cursor: pointer; }
        .btn-cancel { background: #ffffff; color: #000000; border: none; padding: 8px 24px; border-radius: 6px; font-weight: 800; cursor: pointer; }
        
        .no-matches-row { display: none; }
    </style>
</head>
<body>
<%@ include file="adminHeader.jspf" %>

    <!-- Main Container -->
    <div class="main-card">

        <% if (filterBookingID == null || filterBookingID.trim().isEmpty()) { %>
        <!-- PANEL 5: MANAGE PAYMENT OVERVIEW TABLE -->
        <h1 class="page-title">Manage Payment</h1>
        <p class="page-subtitle">Verify payment (approve / reject) and update booking status. Bookings are listed in latest order.</p>

        <!-- Dynamic Filter Bar with Live Prompting & Calendar -->
        <div class="filter-bar">
            <div class="search-container">
                <input type="text" id="searchInput" class="search-input" oninput="filterPayments()" placeholder="Search Booking ID, Customer Name, or Organization...">
            </div>
            
            <!-- Calendar Date Picker -->
            <input type="date" id="dateInput" class="date-input" onchange="filterPayments()" title="Filter by Event Date">
            
            <!-- Status Dropdown Filter -->
            <select id="statusFilter" class="filter-select" onchange="filterPayments()">
                <option value="">Status(All)</option>
                <option value="Pending">Pending</option>
                <option value="Approved">Approved</option>
                <option value="Rejected">Rejected</option>
                <option value="Cancelled">Cancelled</option>
            </select>
            
            <!-- Package Category Dropdown Filter -->
            <select id="packageFilter" class="filter-select" onchange="filterPayments()">
                <option value="">PackageAll)</option>
                <option value="Courses & Workshops">Courses & Workshops</option>
                <option value="Camp & Hall Rental">Camp & Hall Rental</option>
                <option value="Family, Reunion & Alumni">Family, Reunion & Alumni</option>
            </select>

            <button type="button" class="btn-reset-filters" onclick="resetFilters()">Reset Filters</button>
        </div>

        <!-- Table -->
        <table id="paymentTable">
            <thead>
                <tr>
                    <th>Booking ID</th>
                    <th>Customer & Organization</th>
                    <th>Package Type</th>
                    <th>Event Date</th>
                    <th>Payment</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
                <% if (paymentList.isEmpty()) { %>
                <!-- Screenshot Panel 5 Seed Rows -->
                <tr class="payment-row" data-booking="OHR0004" data-customer="Nur Izzati" data-org="Individual" data-package="Camp & Hall Rental" data-status="Cancelled" data-checkin="2026-10-18">
                    <td><span class="booking-id-text">OHR0004</span></td>
                    <td><div class="cust-org">Nur Izzati</div><div class="cust-sub">Individual</div></td>
                    <td>Camp & Hall Rental</td>
                    <td>18 October 2026 - 20 October 2026</td>
                    <td>Deposit</td>
                    <td><span class="badge badge-cancelled">Cancelled</span></td>
                    <td><a href="managePaymentForm.jsp?bookingID=OHR0004" class="btn-action">View / Update</a></td>
                </tr>
                <tr class="payment-row" data-booking="OCW0003" data-customer="Daniel Hakim" data-org="EduSmart Resources Sdn. Bhd." data-package="Courses & Workshops" data-status="Pending" data-checkin="2026-10-13">
                    <td><span class="booking-id-text">OCW0003</span></td>
                    <td><div class="cust-org">Daniel Hakim</div><div class="cust-sub">EduSmart Resources Sdn. Bhd.</div></td>
                    <td>Courses & Workshops</td>
                    <td>13 October 2026 - 15 October 2026</td>
                    <td>Deposit</td>
                    <td><span class="badge badge-pending">Pending</span></td>
                    <td><a href="managePaymentForm.jsp?bookingID=OCW0003" class="btn-action">Verify Payment</a></td>
                </tr>
                <tr class="payment-row" data-booking="OCW0002" data-customer="Muhammad Amir" data-org="TechNova Solutions Sdn. Bhd." data-package="Courses & Workshops" data-status="Approved" data-checkin="2026-10-08">
                    <td><span class="booking-id-text">OCW0002</span></td>
                    <td><div class="cust-org">Muhammad Amir</div><div class="cust-sub">TechNova Solutions Sdn. Bhd.</div></td>
                    <td>Courses & Workshops</td>
                    <td>8 October 2026 - 10 October 2026</td>
                    <td>Full</td>
                    <td><span class="badge badge-approved">Approved</span></td>
                    <td><a href="managePaymentForm.jsp?bookingID=OCW0002" class="btn-action">View / Update</a></td>
                </tr>
                <tr class="payment-row" data-booking="IFA0001" data-customer="Aina Fariha" data-org="Individual" data-package="Family, Reunion & Alumni" data-status="Rejected" data-checkin="2026-09-23">
                    <td><span class="booking-id-text">IFA0001</span></td>
                    <td><div class="cust-org">Aina Fariha</div><div class="cust-sub">Individual</div></td>
                    <td>Family, Reunion & Alumni</td>
                    <td>23 September 2026 - 25 September 2026</td>
                    <td>Full</td>
                    <td><span class="badge badge-rejected">Rejected</span></td>
                    <td><a href="managePaymentForm.jsp?bookingID=IFA0001" class="btn-action">View / Update</a></td>
                </tr>
                <% } else {
                    for (payment p : paymentList) {
                        String st = p.getPaymentStatus() != null ? p.getPaymentStatus() : "Pending";
                        String badgeClass = "Approved".equalsIgnoreCase(st) ? "badge-approved" : ("Rejected".equalsIgnoreCase(st) ? "badge-rejected" : ("Cancelled".equalsIgnoreCase(st) ? "badge-cancelled" : "badge-pending"));
                        String bId = p.getBookingID() != null ? p.getBookingID() : "BK" + p.getPaymentID();
                        String org = p.getOrganization() != null ? p.getOrganization() : "Individual";
                        String pkgType = p.getPackageType() != null ? p.getPackageType() : "Courses & Workshops";
                        String opt = p.getPaymentOption() != null ? p.getPaymentOption() : "Deposit";
                        String dateIso = p.getCheckInDate() != null ? p.getCheckInDate().toString() : "2026-10-13";
                %>
                <tr class="payment-row" data-booking="<%= bId %>" data-customer="<%= p.getCustomerName() %>" data-org="<%= org %>" data-package="<%= pkgType %>" data-status="<%= st %>" data-checkin="<%= dateIso %>">
                    <td><span class="booking-id-text"><%= bId %></span></td>
                    <td><div class="cust-org"><%= p.getCustomerName() %></div><div class="cust-sub"><%= org %></div></td>
                    <td><%= pkgType %></td>
                    <td><%= p.getCheckInDate() != null ? p.getCheckInDate().toString() : "13 October 2026" %> - <%= p.getCheckOutDate() != null ? p.getCheckOutDate().toString() : "15 October 2026" %></td>
                    <td><%= opt %></td>
                    <td><span class="badge <%= badgeClass %>"><%= st %></span></td>
                    <td>
                        <a href="managePaymentForm.jsp?bookingID=<%= bId %>" class="btn-action">
                            <%= "Pending".equalsIgnoreCase(st) ? "Verify Payment" : "View / Update" %>
                        </a>
                    </td>
                </tr>
                <%  }
                } %>
                <tr id="noMatchesRow" style="display: none;">
                    <td colspan="7" style="text-align: center; padding: 30px; color: #64748b; font-weight: 600;">
                        No matching payment records found for the selected search/filter criteria.
                    </td>
                </tr>
            </tbody>
        </table>

        <% } else { 
            // PANELS 6, 7, 8: BOOKING VERIFICATION & DETAILS
            String bId = filterBookingID;
            String custName = (selectedPayment != null && selectedPayment.getCustomerName() != null) ? selectedPayment.getCustomerName() : "Daniel Hakim";
            String orgName = (selectedPayment != null && selectedPayment.getOrganization() != null) ? selectedPayment.getOrganization() : "EduSmart Resources Sdn. Bhd.";
            String pkgName = (selectedPayment != null && selectedPayment.getPackageName() != null) ? selectedPayment.getPackageName() : "Courses & Workshops - RM180.00/PAX";
            String checkInStr = (selectedPayment != null && selectedPayment.getCheckInDate() != null) ? selectedPayment.getCheckInDate().toString() : "13 October 2026";
            String checkOutStr = (selectedPayment != null && selectedPayment.getCheckOutDate() != null) ? selectedPayment.getCheckOutDate().toString() : "15 October 2026";
            int pax = (selectedPayment != null && selectedPayment.getPax() > 0) ? selectedPayment.getPax() : 75;
            String addOn = (selectedPayment != null && selectedPayment.getAddOn() != null) ? selectedPayment.getAddOn() : "-";
            String receiptFile = (selectedPayment != null && selectedPayment.getReceiptFile() != null) ? selectedPayment.getReceiptFile() : "receipt1.png";
            
            double subtotal = (selectedPayment != null && selectedPayment.getSubtotal() > 0) ? selectedPayment.getSubtotal() : 13500.00;
            double total = (selectedPayment != null && selectedPayment.getAmount() > 0) ? selectedPayment.getAmount() : 13500.00;
            String payOpt = (selectedPayment != null && selectedPayment.getPaymentOption() != null) ? selectedPayment.getPaymentOption() : "DEPOSIT";
            double amtPaid = (selectedPayment != null && selectedPayment.getAmountPaid() > 0) ? selectedPayment.getAmountPaid() : 6750.00;
            String discType = (selectedPayment != null && selectedPayment.getDiscountType() != null) ? selectedPayment.getDiscountType() : "REGULAR CUSTOMER DISCOUNT(5%)";

            String currentStatus = (selectedPayment != null && selectedPayment.getPaymentStatus() != null) ? selectedPayment.getPaymentStatus() : "Pending";
            if (isApprovedState) {
                currentStatus = "Approved";
            }
            String badgeClass = "Approved".equalsIgnoreCase(currentStatus) ? "badge-approved" : ("Rejected".equalsIgnoreCase(currentStatus) ? "badge-rejected" : "badge-pending");
        %>

        <!-- Detail Header -->
        <div class="detail-header">
            <h1 class="detail-title">Booking <%= bId %></h1>
            <span class="badge <%= badgeClass %>"><%= currentStatus.toUpperCase() %></span>
        </div>

        <!-- Itemized Package Table -->
        <table class="item-table">
            <thead>
                <tr>
                    <th>PACKAGE</th>
                    <th>DATES</th>
                    <th>PAX</th>
                    <th>ADD-ON</th>
                    <th>ITEM TOTAL</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <td><b>3 DAYS 2 NIGHTS</b><br><span style="color:#64748b; font-size:12px;"><%= pkgName %></span></td>
                    <td><%= checkInStr %> - <%= checkOutStr %></td>
                    <td><%= pax %></td>
                    <td><%= addOn %></td>
                    <td><b>RM <%= String.format("%,.2f", subtotal) %></b></td>
                </tr>
            </tbody>
        </table>

        <!-- Payment Info Section -->
        <div class="section-heading">PAYMENT</div>
        <div class="payment-info-grid">
            <div class="info-label">SUBTOTAL</div>
            <div class="info-value">RM <%= String.format("%,.2f", subtotal) %></div>

            <div class="info-label"><%= discType %></div>
            <div class="info-value">-</div>

            <div class="info-label">TOTAL</div>
            <div class="info-value">RM <%= String.format("%,.2f", total) %></div>

            <div class="info-label">PAYMENT OPTION</div>
            <div class="info-value"><%= payOpt.toUpperCase() %></div>

            <div class="info-label">AMOUNT PAID</div>
            <div class="info-value">RM <%= String.format("%,.2f", amtPaid) %></div>

            <div class="info-label">UPLOADED FILE</div>
            <div class="info-value">FILE 1 (<%= receiptFile %>) &nbsp; <a class="file-link" onclick="openReceiptModal('${pageContext.request.contextPath}/images/<%= receiptFile %>', '<%= receiptFile %>')">VIEW FILE</a></div>
        </div>

        <!-- Actions Section -->
        <div class="section-heading">ACTIONS</div>
        <div class="actions-box">
            <p class="actions-desc">Check the payment proof, then approve or reject this booking.</p>

            <% if ("Approved".equalsIgnoreCase(currentStatus) || isApprovedState) { %>
                <div class="approved-banner">Payment approved.</div>
                <a href="managePaymentForm.jsp" class="btn-back">Back to Manage Booking</a>
            <% } else { %>
                <div class="btn-group">
                    <button type="button" class="btn-approve" onclick="openModal('approve', '<%= bId %>')">Approve Payment</button>
                    <button type="button" class="btn-reject" onclick="openModal('reject', '<%= bId %>')">Reject Payment</button>
                    <a href="managePaymentForm.jsp" class="btn-back">Back to Manage Booking</a>
                </div>
            <% } %>
        </div>

        <% } %>

    </div>

    <!-- Modal Box Overlay (Approve/Reject Confirmation) -->
    <div class="modal-overlay" id="confirmModal">
        <div class="modal-box">
            <div class="modal-header">KSCC</div>
            <div class="modal-body" id="modalText">Approve this booking?</div>
            <form id="modalForm" action="managePaymentHandler" method="POST">
                <input type="hidden" name="action" id="modalAction" value="">
                <input type="hidden" name="bookingID" id="modalBookingID" value="">
                <div class="modal-actions">
                    <button type="submit" class="btn-ok">OK</button>
                    <button type="button" class="btn-cancel" onclick="closeModal()">CANCEL</button>
                </div>
            </form>
        </div>
    </div>

    <!-- Receipt Image Lightbox Modal -->
    <div class="modal-overlay" id="receiptModal" onclick="if(event.target===this) closeReceiptModal();">
        <div class="modal-box" style="width: 520px; max-width: 90%; background: #ffffff; color: #0f172a; padding: 25px;">
            <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 15px; border-bottom: 1px solid #e2e8f0; padding-bottom: 10px;">
                <h3 style="font-size: 16px; font-weight: 800; color: #0f172a;" id="receiptFileNameText">Payment Receipt</h3>
                <button type="button" onclick="closeReceiptModal()" style="background: none; border: none; font-size: 20px; font-weight: 800; cursor: pointer; color: #64748b;">✕</button>
            </div>
            <div style="text-align: center; background: #f8fafc; padding: 15px; border-radius: 8px; border: 1px solid #e2e8f0; margin-bottom: 15px;">
                <img id="receiptImage" src="" alt="Payment Receipt" style="max-width: 100%; max-height: 380px; object-fit: contain; border-radius: 6px; box-shadow: 0 4px 12px rgba(0,0,0,0.1);" onerror="this.src='${pageContext.request.contextPath}/receipt1.png'">
            </div>
            <div style="display: flex; justify-content: space-between; align-items: center;">
                <a id="receiptDirectLink" href="#" target="_blank" style="color: #0284c7; font-weight: 700; font-size: 13px; text-decoration: underline;">Open image in new tab ↗</a>
                <button type="button" onclick="closeReceiptModal()" class="btn-cancel" style="background: #0f172a; color: white;">Close</button>
            </div>
        </div>
    </div>

    <!-- Client-Side Filtering & Modal Script -->
    <script>
        function filterPayments() {
            var searchVal = document.getElementById('searchInput').value.toLowerCase().trim();
            var dateVal = document.getElementById('dateInput').value; // YYYY-MM-DD
            var statusVal = document.getElementById('statusFilter').value.toLowerCase();
            var packageVal = document.getElementById('packageFilter').value.toLowerCase();

            var rows = document.querySelectorAll('.payment-row');
            var visibleCount = 0;

            rows.forEach(function(row) {
                var booking = (row.getAttribute('data-booking') || '').toLowerCase();
                var customer = (row.getAttribute('data-customer') || '').toLowerCase();
                var org = (row.getAttribute('data-org') || '').toLowerCase();
                var pkg = (row.getAttribute('data-package') || '').toLowerCase();
                var status = (row.getAttribute('data-status') || '').toLowerCase();
                var checkin = row.getAttribute('data-checkin') || '';
                var fullText = row.innerText.toLowerCase();

                // 1. Search Query Match
                var matchesSearch = !searchVal || 
                                    booking.indexOf(searchVal) !== -1 || 
                                    customer.indexOf(searchVal) !== -1 || 
                                    org.indexOf(searchVal) !== -1 ||
                                    fullText.indexOf(searchVal) !== -1;

                // 2. Status Match
                var matchesStatus = !statusVal || status === statusVal || fullText.indexOf(statusVal) !== -1;

                // 3. Package Match
                var matchesPackage = !packageVal || pkg === packageVal || fullText.indexOf(packageVal) !== -1;

                // 4. Date Match
                var matchesDate = true;
                if (dateVal) {
                    matchesDate = checkin.indexOf(dateVal) !== -1 || fullText.indexOf(dateVal) !== -1;
                }

                if (matchesSearch && matchesStatus && matchesPackage && matchesDate) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            var noMatchesRow = document.getElementById('noMatchesRow');
            if (noMatchesRow) {
                noMatchesRow.style.display = (visibleCount === 0) ? '' : 'none';
            }
        }

        function resetFilters() {
            document.getElementById('searchInput').value = '';
            document.getElementById('dateInput').value = '';
            document.getElementById('statusFilter').value = '';
            document.getElementById('packageFilter').value = '';
            filterPayments();
        }

        function openModal(actionType, bookingID) {
            document.getElementById('modalAction').value = actionType;
            document.getElementById('modalBookingID').value = bookingID;
            document.getElementById('modalText').innerText = actionType === 'approve' ? 'Approve this booking?' : 'Reject this booking?';
            document.getElementById('confirmModal').style.display = 'flex';
        }
        function closeModal() {
            document.getElementById('confirmModal').style.display = 'none';
        }

        function openReceiptModal(imageSrc, fileName) {
            document.getElementById('receiptImage').src = imageSrc;
            document.getElementById('receiptFileNameText').innerText = 'Receipt: ' + fileName;
            document.getElementById('receiptDirectLink').href = imageSrc;
            document.getElementById('receiptModal').style.display = 'flex';
        }
        function closeReceiptModal() {
            document.getElementById('receiptModal').style.display = 'none';
        }
    </script>

</body>
</html>
