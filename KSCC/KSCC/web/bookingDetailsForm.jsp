<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="dao.BookingDA, model.Booking" %>
<%
    String id = request.getParameter("bookID");
    Booking booking = (id == null) ? null : new BookingDA().getById(id);
    if (booking == null) {
        response.sendRedirect("ManageBookingForm.jsp");
        return;
    }
    request.setAttribute("b", booking);
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Booking ${b.bookID}</title>
<style>
    .title { display: flex; align-items: center; gap: 16px; margin-bottom: 16px; }
    .title h1 { margin: 0; font-size: 36px; font-weight: 500; }
    .title .badge { padding: 9px 22px; font-size: 12px; }

    .box { background: #ececec; border-radius: 12px; padding: 16px 20px; margin-bottom: 14px; }
    .box h3 { margin: 0 0 10px; font-size: 15px; letter-spacing: 1px; }
    .row { display: flex; justify-content: space-between; padding: 5px 0; font-size: 12px; letter-spacing: .5px; }
    .row.total { border-top: 2px solid #333; margin-top: 6px; padding-top: 8px; font-weight: 700; }
    .row.disc span:first-child { color: #2a4bb5; }

    table.items { width: 100%; border-collapse: collapse; margin-bottom: 14px; font-size: 12px; }
    .items th { background: #555; color: #fff; padding: 12px; font-size: 11px; }
    .items td { background: #dbeaf5; padding: 14px; text-align: center; border: 2px solid #fff; }

    .actions p { font-size: 13px; margin: 0 0 12px; }
    .actions form { display: inline-block; margin-right: 8px; }
    .btn { display: inline-block; border: none; cursor: pointer; padding: 11px 26px; border-radius: 22px;
           font-size: 12px; font-weight: 700; letter-spacing: 1px; text-decoration: none; font-family: inherit; }
    .btn-approve  { background: #2f8de4; color: #fff; }
    .btn-reject   { background: #e03a3a; color: #fff; }
    .btn-complete { background: #2e9e5b; color: #fff; }
    .btn-back     { background: #bbb; color: #222; margin-top: 10px; }
    .btn:hover { opacity: .85; }
</style>
</head>
<body>
<%@ include file="adminHeader.jspf" %>

<div class="wrap">
    <div class="title">
        <h1>Booking ${b.bookID}</h1>
        <span class="badge ${b.statusClass}">${b.statusLabel}</span>
    </div>

    <c:if test="${param.msg == 'failed'}">
        <div class="msg-fail">Action failed. The booking status may have already changed.</div>
    </c:if>

    <div class="box">
        <h3>BOOKING INFORMATION</h3>
        <div class="row"><span>CUSTOMER NAME</span><span><c:out value="${b.customerName}"/></span></div>
        <div class="row"><span>ORGANIZATION</span><span><c:out value="${b.organizationName}"/></span></div>
        <div class="row"><span>COORDINATOR</span><span><c:out value="${b.coordinatorName}"/></span></div>
    </div>

    <table class="items">
        <thead>
            <tr><th>PACKAGE</th><th>DATES</th><th>PAX</th><th>ADD-ON</th><th>ITEM TOTAL</th></tr>
        </thead>
        <tbody>
            <tr>
                <td><c:out value="${b.packageName}"/><br>${b.packageRateText}</td>
                <td>${b.eventDateText}</td>
                <td>${b.numberOfPax}</td>
                <td><c:out value="${b.addOnsText}"/></td>
                <td>${b.subtotalText}</td>
            </tr>
        </tbody>
    </table>

    <div class="box">
        <h3>PAYMENT</h3>
        <div class="row"><span>SUBTOTAL</span><span>${b.subtotalText}</span></div>
        <div class="row disc"><span><c:out value="${b.discountLabel}"/></span><span>${b.discountText}</span></div>
        <div class="row total"><span>TOTAL</span><span>${b.totAmountText}</span></div>
        <div class="row"><b>PAYMENT OPTION</b><span><c:out value="${b.paymentOption}"/></span></div>
        <div class="row"><b>AMOUNT PAID</b><span>${b.amountPaidText}</span></div>
    </div>

    <div class="box actions">
        <h3>ACTIONS</h3>
        <c:choose>

            <%-- Pending: approve / reject --%>
            <c:when test="${b.bookingStatus == 'Pending Verification'}">
                <p>Check the payment proof above, then approve or reject this booking</p>
                <form method="post" action="manageBookingHandler"
                      onsubmit="return confirm('Approve this booking?');">
                    <input type="hidden" name="action" value="approve">
                    <input type="hidden" name="bookID" value="${b.bookID}">
                    <button type="submit" class="btn btn-approve">&#10003; APPROVE BOOKING</button>
                </form>
                <form method="post" action="manageBookingHandler" onsubmit="return askReason(this);">
                    <input type="hidden" name="action" value="reject">
                    <input type="hidden" name="bookID" value="${b.bookID}">
                    <input type="hidden" name="reason" value="">
                    <button type="submit" class="btn btn-reject">&#10005; REJECT BOOKING</button>
                </form>
            </c:when>

            <%-- Approved: baru keluar Mark as Completed --%>
            <c:when test="${b.bookingStatus == 'Approved'}">
                <p>This booking has been approved. Mark it as completed once the event is over.</p>
                <form method="post" action="manageBookingHandler"
                      onsubmit="return confirm('Mark this booking as completed?');">
                    <input type="hidden" name="action" value="complete">
                    <input type="hidden" name="bookID" value="${b.bookID}">
                    <button type="submit" class="btn btn-complete">&#10003; MARK AS COMPLETED</button>
                </form>
            </c:when>

            <c:otherwise>
                <p>This booking is <b>${b.statusLabel}</b>. No further action needed.</p>
            </c:otherwise>
        </c:choose>
        <br>
        <a class="btn btn-back" href="ManageBookingForm.jsp">&larr; BACK TO MANAGE BOOKING</a>
    </div>
</div>

<script>
    function askReason(f) {
        var r = prompt('Reason for rejection:', 'Payment proof invalid');
        if (r === null) return false;      // user cancel
        f.reason.value = r.trim();
        return true;
    }
</script>
</body>
</html>
