<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="sql" uri="http://java.sun.com/jsp/jstl/sql" %>

<%-- 1. Only logged-in customers (your login must do session.setAttribute("custEmail", email))
<c:if test="${empty sessionScope.custEmail}">
  <c:redirect url="login.jsp"/>
</c:if> --%>

<%-- 2. DATABASE CONNECTION (XAMPP: user root, empty password. Change the port if yours is 3307) --%>
<sql:setDataSource var="db"
    driver="com.mysql.cj.jdbc.Driver"
    url="jdbc:mysql://localhost:3307/kscc?useSSL=false&serverTimezone=Asia/Kuala_Lumpur"
    user="root" password=""/>

<%-- 3. Filters from the URL (empty = no filter) --%>
<c:set var="fStatus" value="${empty param.status ? '' : param.status}"/>
<c:set var="fPkg"    value="${empty param.pkg ? '' : param.pkg}"/>
<c:set var="fDay"    value="${empty param.day ? 0 : param.day}"/>
<c:set var="fMonth"  value="${empty param.month ? 0 : param.month}"/>
<c:set var="fYear"   value="${empty param.year ? 0 : param.year}"/>

<%-- 4. Query: active + pending bookings of this customer --%>
<sql:query var="rs" dataSource="${db}">
  SELECT b.bookID AS book_id,
         CONCAT('BK', LPAD(b.bookID, 6, '0')) AS booking_id,
         b.bookStatus AS status,
         MIN(m.mainName) AS package_type,
         b.orgName AS booking_name,
         MIN(i.checkIn) AS start_date,
         MAX(i.checkOut) AS end_date,
         MAX(i.pax) AS pax,
         b.total AS total_payment,
         DATEDIFF(MIN(i.checkIn), CURDATE()) AS days_left
  FROM booking b
  JOIN booking_item i ON i.bookID = b.bookID
  JOIN sub_package sp ON sp.subID = i.subID
  JOIN main_package m ON m.mainID = sp.mainID
  WHERE b.custEmail = ?
    AND b.bookStatus IN ('Pending Verification', 'Approved')
    AND (? = '' OR b.bookStatus = ?)
  GROUP BY b.bookID, b.bookStatus, b.orgName, b.total
  HAVING (? = '' OR package_type = ?)
     AND (? = 0 OR DAY(start_date) = ?)
     AND (? = 0 OR MONTH(start_date) = ?)
     AND (? = 0 OR YEAR(start_date) = ?)
  ORDER BY start_date
  <sql:param value="${sessionScope.custEmail}"/>
  <sql:param value="${fStatus}"/><sql:param value="${fStatus}"/>
  <sql:param value="${fPkg}"/><sql:param value="${fPkg}"/>
  <sql:param value="${fDay}"/><sql:param value="${fDay}"/>
  <sql:param value="${fMonth}"/><sql:param value="${fMonth}"/>
  <sql:param value="${fYear}"/><sql:param value="${fYear}"/>
</sql:query>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>My Bookings</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500&family=Poppins:wght@400;500;600&display=swap" rel="stylesheet">
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body { height: 100%; }
  body { background: #d6e8f2; font-family: "Poppins", sans-serif; color: #111; }

  /* full screen */
  .page { min-height: 100vh; width: 100%; background: #d6e8f2; display: flex; flex-direction: column; }

  /* Navbar */
  .navbar { height: 44px; border: 1px solid #000; background: #d6e8f2; display: flex; align-items: center; justify-content: space-between; padding: 0 28px 0 4px; }
  .logo { width: 52px; height: 52px; margin-top: 12px; border-radius: 50%; border: 4px solid #3f9c4a; border-bottom-color: #d8342c; background: #fff; overflow: hidden; }
  .logo img { width: 100%; height: 100%; object-fit: cover; }
  .nav-links { display: flex; align-items: center; gap: 24px; list-style: none; }
  .nav-links a { font-size: 12px; letter-spacing: 1px; color: #111; text-decoration: none; text-transform: uppercase; }
  .nav-links .logout { background: #ff5252; padding: 5px 9px; border-radius: 3px; margin-left: 6px; }
  .nav-links li { position: relative; }
  .dropdown { padding: 13px 0; }
  .caret { font-size: 9px; margin-left: 2px; }
  .dropdown-menu { display: none; position: absolute; top: 100%; left: 50%; transform: translateX(-50%); min-width: 160px; background: #d6e8f2; border: 1px solid #000; list-style: none; padding: 4px 0; z-index: 10; }
  .dropdown:hover .dropdown-menu, .dropdown:focus-within .dropdown-menu { display: block; }
  dropdown-menu a { display: block; padding: 8px 14px; white-space: nowrap; }
  .dropdown-menu a:hover { background: #fff; }
  /* Heading */
  .heading { padding: 28px 0 0 60px; }
  .heading h1 { font-family: "DM Sans", sans-serif; font-weight: 400; font-size: 30px; line-height: 1.1; color: #000; }
  .heading p { font-family: "DM Sans", sans-serif; font-size: 14px; color: #a9a9a9; margin: 2px 0 0 3px; }
  .heading p a { color: #c25bd6; text-decoration: underline; }

  /* Main panel (fills the rest of the screen) */
  .panel { flex: 1; background: #fff; border-radius: 40px; margin: 4px 22px 22px; padding: 18px 36px 36px; display: grid; grid-template-columns: 340px 1fr; column-gap: 40px; align-items: start; }

  /* Filters */
  .filters { padding-top: 7px; }
  .filters-head { display: flex; align-items: center; justify-content: space-between; width: 292px; font-weight: 600; font-size: 13px; letter-spacing: 1.2px; text-transform: uppercase; }
  .reset { display: flex; align-items: center; gap: 22px; color: #111; text-decoration: none; }
  .reset-box { width: 15px; height: 15px; border: 2px solid #111; background: #fff; font-size: 11px; line-height: 11px; font-weight: 700; display: flex; align-items: center; justify-content: center; }
  .filter-label { font-weight: 600; font-size: 11px; letter-spacing: 1.4px; text-transform: uppercase; margin: 30px 0 8px; }
  .chips { display: flex; flex-wrap: wrap; gap: 8px 10px; }
  .chip { border: 0; background: #ececec; border-radius: 20px; padding: 7px 14px; font-family: inherit; font-size: 11px; letter-spacing: 1.2px; text-transform: uppercase; color: #222; cursor: pointer; }
  .chip.active { background: #d6e8f2; padding: 7px 24px; }
  .pkg-list { display: flex; flex-direction: column; gap: 10px; margin-top: 12px; }
  .pkg { display: flex; align-items: center; gap: 8px; width: 249px; background: #d6e8f2; border-radius: 18px; padding: 7px 14px 7px 10px; font-size: 9.5px; letter-spacing: 1.3px; text-transform: uppercase; line-height: 1.25; cursor: pointer; }
  .pkg input { appearance: none; -webkit-appearance: none; flex: none; width: 11px; height: 11px; border: 1.5px solid #111; border-radius: 50%; background: transparent; margin: 0; }
  .pkg input:checked { background: radial-gradient(#111 45%, transparent 50%); }
  .date-row { display: flex; gap: 22px; margin-top: 14px; }
  .date-row select { appearance: none; -webkit-appearance: none; height: 42px; background-color: #000; color: #fff; border: 0; border-radius: 0; font-family: inherit; font-size: 11px; text-transform: uppercase; padding: 0 38px 0 8px; cursor: pointer;
    background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='20' height='20' viewBox='0 0 20 20'%3E%3Ccircle cx='10' cy='10' r='10' fill='white'/%3E%3Cpath d='M5.5 8l4.5 4.5L14.5 8' stroke='black' stroke-width='2.4' fill='none'/%3E%3C/svg%3E");
    background-repeat: no-repeat; background-position: right 8px center; background-size: 18px; }
  .date-row select:nth-child(1) { width: 74px; }
  .date-row select:nth-child(2) { width: 88px; }
  .date-row select:nth-child(3) { width: 78px; }

  /* Booking cards */
  .bookings { display: flex; flex-direction: column; gap: 19px; margin-left: -2px; }
  .card { background: #d6e8f2; border-radius: 8px; padding: 10px 14px 16px 16px; position: relative; }
  .status { display: inline-block; color: #fff; font-size: 11.5px; letter-spacing: 1.3px; text-transform: uppercase; border-radius: 14px; padding: 3px 20px; margin-left: -2px; }
  .status.pending { background: #f5b50a; padding: 4px 20px; }
  .status.approved { background: #4caf50; padding: 3px 11px; }
  .card dl { display: flex; align-items: baseline; margin-top: 8px; }
  .card dt { font-weight: 600; font-size: 11px; letter-spacing: 1.2px; text-transform: uppercase; margin-right: 8px; }
  .card dd { font-size: 11px; letter-spacing: 1.2px; text-transform: uppercase; }
  .card .id dd { margin-left: 12px; }
  .card .type { margin-top: 6px; }
  .card .type dd { margin-left: 4px; }
  .org { font-size: 11px; letter-spacing: 1px; margin-top: 2px; }
  .details { display: flex; margin-top: 8px; padding-right: 120px; }
  .details div { display: flex; flex-direction: column; gap: 5px; }
  .details div:nth-child(1) { width: 190px; }
  .details div:nth-child(2) { width: 124px; }
  .details strong { font-weight: 600; font-size: 11px; letter-spacing: 1.2px; text-transform: uppercase; }
  .details span { font-size: 11px; letter-spacing: 1.2px; }
  .details div:nth-child(3) span { margin-left: 6px; }
  .actions { position: absolute; right: 14px; bottom: 14px; width: 70px; display: flex; flex-direction: column; align-items: center; gap: 6px; }
  .actions form { width: 70px; }
  .btn { display: block; width: 70px; border: 0; border-radius: 7px; color: #fff; text-align: center; text-decoration: none; font-family: inherit; font-weight: 600; font-size: 7px; letter-spacing: 0.8px; text-transform: uppercase; padding: 4px 0 5px; cursor: pointer; }
  .btn.view { background: #3a86b0; border-bottom: 2px solid #12384f; }
  .btn.cancel { background: #c9382b; border-bottom: 2px solid #5b130d; padding: 6px 0 7px; border-radius: 10px; }
  .no-cancel { font-size: 5.5px; letter-spacing: 0.5px; line-height: 1.3; text-align: center; text-transform: uppercase; white-space: nowrap; }
  .empty { font-size: 13px; color: #777; padding: 20px 0; }

  @media (max-width: 900px) {
    .panel { grid-template-columns: 1fr; padding: 20px; border-radius: 28px; }
    .filters-head { width: 100%; }
    .heading { padding-left: 24px; }
    .navbar { padding-right: 12px; }
    .nav-links { gap: 12px; }
    .nav-links a { font-size: 10px; }
  }
  @media (max-width: 560px) {
    .details { flex-wrap: wrap; gap: 10px 20px; padding-right: 0; margin-bottom: 70px; }
    .details div:nth-child(n) { width: auto; }
  }
</style>
</head>
<body>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>

<div class="page">

  <nav class="navbar">
    <div class="logo"><img src="${ctx}/images/KSCC.png" alt="Logo" onerror="this.style.display='none'"></div>
    <ul class="nav-links">
      <li><a href="${ctx}/home.jsp">Home</a></li>
      <li><a href="${ctx}/MyCart.jsp">Cart</a></li>
      <li class="dropdown">
        <a href="${ctx}/MyBooking.jsp">My Bookings <span class="caret">&#9662;</span></a>
        <ul class="dropdown-menu">
            <li><a href="${ctx}/MyBooking.jsp">My Bookings</a></li>
            <li><a href="${ctx}/bookingHistory.jsp">Booking History</a></li>
        </ul>
      </li>
      <li><a href="${ctx}/profile.jsp">Profile</a></li>
      <li><a href="${ctx}/logout" class="logout">Log Out</a></li>
    </ul>
  </nav>

  <header class="heading">
    <h1>My Bookings</h1>
    <p>Your active and pending bookings. Past bookings are in <a href="${ctx}/bookingHistory.jsp">Booking History</a>.</p>
  </header>

  <main class="panel">

    <%-- Filters: a GET form, so the page reloads with ?status=...&pkg=... --%>
    <form class="filters" method="get" action="myBookings.jsp">
      <input type="hidden" name="status" id="status" value="${fStatus}">

      <div class="filters-head">
        <span>Filter by:</span>
        <a class="reset" href="myBookings.jsp">Reset all <span class="reset-box">✕</span></a>
      </div>

      <div class="filter-label">Status</div>
      <div class="chips">
        <button type="button" class="chip ${fStatus == '' ? 'active' : ''}" onclick="setStatus('')">All</button>
        <button type="button" class="chip ${fStatus == 'Pending Verification' ? 'active' : ''}" onclick="setStatus('Pending Verification')">Pending Verification</button>
        <button type="button" class="chip ${fStatus == 'Approved' ? 'active' : ''}" onclick="setStatus('Approved')">Approved</button>
      </div>

      <div class="filter-label" style="margin-top:34px">Package Type</div>
      <div class="pkg-list">
        <label class="pkg"><input type="radio" name="pkg" value="Camp &amp; Hall Rental" ${fPkg == 'Camp & Hall Rental' ? 'checked' : ''} onchange="this.form.submit()"> Camp &amp; Hall Rental</label>
        <label class="pkg"><input type="radio" name="pkg" value="Courses / Workshops / Retreats &amp; More" ${fPkg == 'Courses / Workshops / Retreats & More' ? 'checked' : ''} onchange="this.form.submit()"> Courses / Workshops / Retreats &amp; More</label>
        <label class="pkg"><input type="radio" name="pkg" value="Family / Reunion / Alumni" ${fPkg == 'Family / Reunion / Alumni' ? 'checked' : ''} onchange="this.form.submit()"> Family/Reunion/Alumni</label>
      </div>

      <div class="filter-label" style="margin-top:26px">Date</div>
      <div class="date-row">
        <select name="day" aria-label="Date" onchange="this.form.submit()">
          <option value="0">Date</option>
          <c:forEach begin="1" end="31" var="d"><option value="${d}" ${fDay == d ? 'selected' : ''}>${d}</option></c:forEach>
        </select>
        <select name="month" aria-label="Month" onchange="this.form.submit()">
          <option value="0">Month</option>
          <c:forEach var="m" items="Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec" varStatus="s">
            <option value="${s.count}" ${fMonth == s.count ? 'selected' : ''}>${m}</option>
          </c:forEach>
        </select>
        <select name="year" aria-label="Year" onchange="this.form.submit()">
          <option value="0">Year</option>
          <c:forEach begin="2025" end="2030" var="y"><option value="${y}" ${fYear == y ? 'selected' : ''}>${y}</option></c:forEach>
        </select>
      </div>
    </form>

    <%-- Bookings: one card per database row --%>
    <section class="bookings">
      <c:forEach var="b" items="${rs.rows}">
        <c:set var="isApproved" value="${b.status == 'Approved'}"/>
        <article class="card">
          <span class="status ${isApproved ? 'approved' : 'pending'}"><c:out value="${b.status}"/></span>
          <dl class="id"><dt>Booking ID:</dt><dd><c:out value="${b.booking_id}"/></dd></dl>
          <dl class="type"><dt>Package Type:</dt><dd><c:out value="${b.package_type}"/></dd></dl>
          <p class="org"><c:out value="${b.booking_name}"/></p>
          <div class="details">
            <div><strong>Date</strong>
              <span><fmt:formatDate value="${b.start_date}" pattern="dd MMM"/> - <fmt:formatDate value="${b.end_date}" pattern="dd MMM yyyy"/></span></div>
            <div><strong>Num. of Pax</strong><span><c:out value="${b.pax}"/></span></div>
            <div><strong>Total Payment</strong>
              <span>RM <fmt:formatNumber value="${b.total_payment}" pattern="0.00"/></span></div>
          </div>
          <div class="actions">
            <a class="btn view" href="${ctx}/bookingDetails.jsp?id=${b.book_id}">View Details</a>
            <c:choose>
              <c:when test="${b.days_left < 7}">
                <div class="no-cancel">Cannot cancel<br>(starts &lt; 1 week)</div>
              </c:when>
              <c:otherwise>
                <form action="${ctx}/cancelBooking" method="post" onsubmit="return confirm('Cancel this booking?');">
                  <input type="hidden" name="bookingId" value="${b.book_id}">
                  <button type="submit" class="btn cancel">Cancel</button>
                </form>
              </c:otherwise>
            </c:choose>
          </div>
        </article>
      </c:forEach>

      <c:if test="${rs.rowCount == 0}">
        <p class="empty">No bookings found.</p>
      </c:if>
    </section>
  </main>
</div>

<script>
  function setStatus(v) {
    document.getElementById('status').value = v;
    document.querySelector('.filters').submit();
  }
</script>
</body>
</html>
