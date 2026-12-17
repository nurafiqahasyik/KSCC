<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dao.CustomerDA, dao.BookingDA, model.Customer" %>
<%
    CustomerDA dao = new CustomerDA();
    request.setAttribute("customers", dao.getAll());

    // View Bookings: ?viewCust=<custID> -> tunjuk semua booking customer tu
    String vc = request.getParameter("viewCust");
    if (vc != null) {
        try {
            int vcID = Integer.parseInt(vc.trim());
            Customer vcust = dao.getById(vcID);
            if (vcust != null) {
                request.setAttribute("viewCustomer", vcust);
                request.setAttribute("custBookings", new BookingDA().getByCustID(vcID));
            }
        } catch (NumberFormatException ignore) { }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Manage Customer Details</title>
<style>
    * { box-sizing: border-box; }
    body {
        margin: 0;
        font-family: 'Lato', 'Segoe UI', Arial, sans-serif;
        background: #d6e6f2;
        color: #333;
    }

    /* ===== Navbar ===== */
    .navbar {
        display: flex;
        align-items: center;
        justify-content: space-between;
        background: #d6e6f2;
        padding: 10px 28px;
        border-bottom: 2px solid #b9c9ee;
    }
    .navbar .brand { display: flex; align-items: center; gap: 14px; }
    .navbar .brand img { height: 38px; }
    .navbar .brand span { font-weight: 700; font-size: 13px; letter-spacing: .5px; color: #222; }
    .navbar .menu { display: flex; align-items: center; gap: 30px; }
    .navbar .menu a { text-decoration: none; color: #333; font-size: 12px; letter-spacing: .5px; }
    .navbar .menu a:hover { color: #1f6feb; }
    .navbar .menu a.logout {
        background: #ef4b4b; color: #fff; padding: 7px 14px; border-radius: 4px; font-weight: 700;
    }

    /* ===== Card ===== */
    .card {
        background: #fff;
        max-width: 1000px;
        margin: 40px auto;
        padding: 24px 24px 28px;
        border-radius: 12px;
        box-shadow: 0 2px 6px rgba(0,0,0,.08);
    }
    .card h2 { margin: 0 0 4px; font-size: 20px; color: #222; }
    .card p.sub { margin: 0 0 16px; font-size: 12px; color: #8a98a8; }

    /* ===== Table ===== */
    table { width: 100%; border-collapse: collapse; font-size: 12px; }
    thead th {
        background: #1e2a3a; color: #fff; text-align: left;
        padding: 12px 10px; font-weight: 600;
    }
    thead th:first-child { border-top-left-radius: 6px; }
    thead th:last-child  { border-top-right-radius: 6px; }
    tbody td { padding: 10px; vertical-align: middle; }
    tbody tr:nth-child(odd)  { background: #eef3f8; }
    tbody tr:nth-child(even) { background: #f9fbfd; }

    td input.edit-input {
        width: 100%;
        padding: 6px 8px;
        border: 1px solid #1f6feb;
        border-radius: 4px;
        font-size: 12px;
        font-family: inherit;
    }

    /* ===== Status badge ===== */
    .badge {
        display: inline-block; padding: 4px 10px; border-radius: 12px;
        font-size: 10px; font-weight: 700; color: #fff;
    }
    .badge.active    { background: #2f8de4; }   /* blue */
    .badge.notactive { background: #e03a3a; }   /* red  */
    .badge.pending   { background: #fbe88a; color: #6a5600; }
    .badge.approved  { background: #2f8de4; }
    .badge.rejected  { background: #e03a3a; }
    .badge.completed { background: #2e9e5b; }

    /* ===== View Bookings panel ===== */
    .card-head { display: flex; justify-content: space-between; align-items: flex-start; }
    .btn-close { text-decoration: none; display: inline-block; background: #5b6b7d; color: #fff;
                 font-size: 11px; font-weight: 600; padding: 7px 14px; border-radius: 4px; }
    .card h3 { margin: 26px 0 14px; font-size: 16px; color: #222; }
    td small { color: #777; }
    .btn-open { display: inline-block; text-decoration: none; background: #1e2a3a; color: #fff;
                font-size: 11px; font-weight: 600; padding: 8px 14px; border-radius: 4px; }
    .empty { text-align: center; color: #888; padding: 30px; }

    /* ===== Buttons ===== */
    .actions { white-space: nowrap; }
    .actions form { display: inline; }
    .btn {
        border: none; cursor: pointer; font-size: 11px; font-weight: 600;
        padding: 7px 11px; border-radius: 4px; color: #fff; font-family: inherit;
    }
    .btn-view   { background: #5b6b7d; }
    .btn-edit   { background: #1e2a3a; }
    .btn-save   { background: #2e9e5b; }
    .btn-cancel { background: #8a98a8; }
    .btn-deact  { background: #d63a2f; }
    .btn:hover:not(:disabled) { opacity: .85; }
    .btn:disabled { opacity: .45; cursor: not-allowed; }

    .hidden { display: none !important; }
</style>
</head>
<body>
<%@ include file="adminHeader.jspf" %>

<!-- ===== Content ===== -->
<c:choose>
<c:when test="${empty viewCustomer}">
<div class="card">
    <h2>Manage Customer Details</h2>
    <p class="sub">View and update customer information, or deactivate an account.</p>

    <table>
        <thead>
            <tr>
                <th>Name</th>
                <th>Email</th>
                <th>Phone</th>
                <th>Bookings</th>
                <th>Status</th>
                <th>Joined</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <c:if test="${param.msg == 'updated'}"><p style="color:green">Customer updated.</p></c:if>
            <c:if test="${param.msg == 'failed'}"><p style="color:red">Update failed. Check the details.</p></c:if>
            <c:forEach var="cust" items="${customers}">
                <tr id="row-${cust.custID}">

                    <!-- Name (boleh edit) -->
                    <td>
                        <span class="view-mode">${cust.custName}</span>
                        <input class="edit-input edit-mode hidden" type="text" name="custName"
                               form="form-${cust.custID}" value="${cust.custName}" required>
                    </td>

                    <!-- Email -->
                    <td>${cust.custEmail}</td>

                    <!-- Phone -->
                    <td>
                        <span class="view-mode">${cust.custPhoneNum}</span>
                        <input class="edit-input edit-mode hidden" type="text" name="custPhoneNum"
                               form="form-${cust.custID}" value="${cust.custPhoneNum}"
                               pattern="[0-9]{9,12}" title="Numbers only (9-12 digits)" required>
                    </td>

                    <td>${cust.bookingCount}</td>

                    <!-- Status -->
                    <td>
                        <c:choose>
                            <c:when test="${cust.custStatus == 'Active'}">
                                <span class="badge active">Active</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge notactive">Not Active</span>
                            </c:otherwise>
                        </c:choose>
                    </td>

                    <td>${cust.formattedJoinedDate}</td>

                    <!-- Actions -->
                    <td class="actions">
                        <!-- View Bookings -->
                        <button type="button" class="btn btn-view view-mode"
                                onclick="location.href='ManageCustomerDetailsForm.jsp?viewCust=${cust.custID}'">View Bookings</button>

                        <!-- Edit / Save / Cancel -->
                        <button type="button" class="btn btn-edit view-mode"
                                onclick="startEdit('${cust.custID}')">Edit</button>

                        <form id="form-${cust.custID}" method="post"
                              action="CustomerHandler"
                              class="edit-mode hidden">
                            <input type="hidden" name="action" value="update">
                            <input type="hidden" name="custID" value="${cust.custID}">
                            <button type="submit" class="btn btn-save">Save</button>
                            <button type="button" class="btn btn-cancel"
                                    onclick="cancelEdit('${cust.custID}')">Cancel</button>
                        </form>

                        <!-- Deactivate -->
                        <form method="post"
                              action="CustomerHandler"
                              onsubmit="return confirm('Deactivate the account?');"
                              class="view-mode">
                            <input type="hidden" name="action" value="deactivate">
                            <input type="hidden" name="custID" value="${cust.custID}">
                            <button type="submit" class="btn btn-deact"
                                    <c:if test="${cust.custStatus != 'Active'}">disabled</c:if>>
                                Deactivate
                            </button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>
</div>
</c:when>

<%-- ===== View Bookings: semua booking customer ni ===== --%>
<c:otherwise>
<div class="card">
    <div class="card-head">
        <div>
            <h2>Manage Customer Details</h2>
            <p class="sub">View and update customer information, or deactivate an account.</p>
        </div>
        <a class="btn-close" href="ManageCustomerDetailsForm.jsp">&#10005; Close</a>
    </div>

    <h3>Bookings by <c:out value="${viewCustomer.custName}"/> (<c:out value="${viewCustomer.custEmail}"/>)</h3>

    <table>
        <thead>
            <tr>
                <th>Booking ID</th>
                <th>Package(s)</th>
                <th>Dates</th>
                <th>Pax</th>
                <th>Total / Paid</th>
                <th>Status</th>
                <th></th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="b" items="${custBookings}">
                <tr>
                    <td><b><c:out value="${b.bookID}"/></b><br><small>${b.bookDateText}</small></td>
                    <td><c:out value="${b.packageName}"/></td>
                    <td>${b.eventDateText}</td>
                    <td>${b.numberOfPax}</td>
                    <td><b>${b.totAmountText}</b><br>
                        <small><c:out value="${b.paymentOption}"/> &mdash; ${b.amountPaidText}</small></td>
                    <td><span class="badge ${b.statusClass}">${b.statusLabel}</span></td>
                    <td><a class="btn-open" href="bookingDetailsForm.jsp?bookID=${b.bookID}">Open</a></td>
                </tr>
            </c:forEach>
            <c:if test="${empty custBookings}">
                <tr><td colspan="7" class="empty">This customer has no bookings yet.</td></tr>
            </c:if>
        </tbody>
    </table>
</div>
</c:otherwise>
</c:choose>

<script>
    function startEdit(id) { toggleEdit(id, true); }

    function cancelEdit(id) {
        var row = document.getElementById('row-' + id);
        row.querySelectorAll('input.edit-input').forEach(function (inp) {
            inp.value = inp.defaultValue;
        });
        toggleEdit(id, false);
    }

    function toggleEdit(id, editing) {
        var row = document.getElementById('row-' + id);
        row.querySelectorAll('.view-mode').forEach(function (el) {
            el.classList.toggle('hidden', editing);
        });
        row.querySelectorAll('.edit-mode').forEach(function (el) {
            el.classList.toggle('hidden', !editing);
        });
    }
</script>

</body>
</html>
