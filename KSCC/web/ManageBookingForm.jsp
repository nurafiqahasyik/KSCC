<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dao.BookingDA" %>
<%
    BookingDA dao = new BookingDA();
    request.setAttribute("bookings", dao.getAll());
    request.setAttribute("stats", dao.getStats());   // [total, pending, active, completed today]
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Manage Booking</title>
<style>
    .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 16px; margin-bottom: 20px; }
    .stat { background: #fff; border-radius: 10px; padding: 22px 10px; text-align: center; }
    .stat b { display: block; font-size: 44px; }
    .stat span { font-size: 11px; font-weight: 700; letter-spacing: 1px; }

    .filters { display: flex; gap: 12px; margin-bottom: 14px; flex-wrap: wrap; }
    .filters input, .filters select { padding: 9px 12px; border: none; border-radius: 6px; background: #eef3f8; font-size: 12px; }

    .panel { background: #fff; border-radius: 10px; padding: 14px 18px; overflow-x: auto; min-height: 260px; }
    table.list { width: 100%; border-collapse: collapse; font-size: 12px; }
    .list th { padding: 10px; font-weight: 600; text-align: left; }
    .list td { padding: 12px 10px; border-top: 1px solid #eee; vertical-align: middle; }
    .cname { color: #2a4bb5; font-weight: 700; }
    small { color: #777; }
    .unassigned { color: #e03a3a; }
    .btn-open { display: inline-block; padding: 9px 22px; background: #cfe0ee; border-radius: 6px; text-decoration: none; color: #333; font-size: 12px; }
    .btn-open:hover { background: #b9d2e6; }
    .empty { text-align: center; color: #888; padding: 30px; }
</style>
</head>
<body>
<%@ include file="adminHeader.jspf" %>

<div class="wrap">
    <h1>Manage Booking</h1>
    <p class="sub">Verify payment (approve / reject) and update booking status. Bookings are listed in latest order.</p>

    <div class="stats">
        <div class="stat"><b>${stats[0]}</b><span>TOTAL BOOKING</span></div>
        <div class="stat"><b>${stats[1]}</b><span>PENDING VERIFICATION</span></div>
        <div class="stat"><b>${stats[2]}</b><span>ACTIVE / ONGOING</span></div>
        <div class="stat"><b>${stats[3]}</b><span>COMPLETED TODAY</span></div>
    </div>

    <div class="filters">
        <input type="text" id="fSearch" placeholder="Search Booking ID or Organization" oninput="applyFilter()">
        <input type="date" id="fDate" onchange="applyFilter()">
        <select id="fStatus" onchange="applyFilter()">
            <option value="">Status</option>
            <option>Pending Verification</option>
            <option>Approved</option>
            <option>Rejected</option>
            <option>Completed</option>
        </select>
        <select id="fPackage" onchange="applyFilter()"><option value="">Package</option></select>
    </div>

    <div class="panel">
        <table class="list" id="tbl">
            <thead>
                <tr>
                    <th>ID</th><th>Customer</th><th>Total/Paid</th><th>Event Date</th>
                    <th>Status</th><th>Staff</th><th>Action</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="b" items="${bookings}">
                    <tr data-search="<c:out value='${b.bookID} ${b.organizationName}'/>"
                        data-status="${b.bookingStatus}"
                        data-package="<c:out value='${b.packageName}'/>"
                        data-in="${b.checkInDate}" data-out="${b.checkOutDate}">
                        <td><b>${b.bookID}</b></td>
                        <td><span class="cname"><c:out value="${b.customerName}"/></span><br>
                            <small><c:out value="${b.customerEmail}"/></small></td>
                        <td><b>${b.totAmountText}</b><br><small>Paid: ${b.amountPaidText}</small></td>
                        <td><b>${b.eventDateText}</b></td>
                        <td><span class="badge ${b.statusClass}">${b.statusLabel}</span></td>
                        <td>
                            <c:choose>
                                <c:when test="${empty b.staffName}"><span class="unassigned">Not assigned</span></c:when>
                                <c:otherwise><c:out value="${b.staffName}"/></c:otherwise>
                            </c:choose>
                        </td>
                        <td><a class="btn-open" href="bookingDetailsForm.jsp?bookID=${b.bookID}">Open</a></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty bookings}">
                    <tr><td colspan="7" class="empty">No bookings yet.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</div>

<script>
    var rows = document.querySelectorAll('#tbl tbody tr[data-status]');

    // isi dropdown Package ikut package yang ada dalam senarai
    (function () {
        var seen = {}, sel = document.getElementById('fPackage');
        rows.forEach(function (r) {
            var p = r.dataset.package;
            if (p && !seen[p]) {
                seen[p] = true;
                var o = document.createElement('option');
                o.textContent = p;
                sel.appendChild(o);
            }
        });
    })();

    function applyFilter() {
        var q  = document.getElementById('fSearch').value.toLowerCase();
        var d  = document.getElementById('fDate').value;       // yyyy-mm-dd
        var st = document.getElementById('fStatus').value;
        var pk = document.getElementById('fPackage').value;

        rows.forEach(function (r) {
            var ok = r.dataset.search.toLowerCase().indexOf(q) !== -1
                  && (!st || r.dataset.status === st)
                  && (!pk || r.dataset.package === pk)
                  && (!d  || (r.dataset.in <= d && d <= r.dataset.out));
            r.style.display = ok ? '' : 'none';
        });
    }
</script>
</body>
</html>
