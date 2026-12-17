
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String base = request.getContextPath();
    String pageTitle = (String) request.getAttribute("pageTitle");

    if (pageTitle == null) {
        pageTitle = "KSCC Booking System";
    }

    String userType = (String) session.getAttribute("user_type");

    java.util.Map cart =
        (java.util.Map) session.getAttribute("cart");

    int cartCount = (cart == null) ? 0 : cart.size();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title><%= pageTitle %> | KSCC</title>

    <link rel="stylesheet"
          href="<%= base %>/assets/css/style.css">
</head>

<body>

<header class="topbar">

    <div class="brand">
        <img src="<%= base %>/assets/img/KSCC.png"
             alt="KSCC Logo">

        <span>KUALA SELANGOR CABIN CAMP</span>
    </div>

    <nav>

        <% if ("customer".equals(userType) || userType == null) { %>

            <a href="<%= base %>/customer/packages.jsp">
                Home
            </a>

            <a href="<%= base %>/customer/cart.jsp">
                Cart
                <% if (cartCount > 0) { %>
                    <span class="cart-count"><%= cartCount %></span>
                <% } %>
            </a>

            <div class="nav-dropdown">
                <a href="#" onclick="return false;">
                    My Bookings &#9662;
                </a>

                <div class="nav-dropdown-content">
                    <a href="<%= base %>/customer/my_bookings.jsp">
                        Active Bookings
                    </a>

                    <a href="<%= base %>/customer/booking_history.jsp">
                        Booking History
                    </a>
                </div>
            </div>

            <a href="<%= base %>/customer/profile.jsp">
                Profile
            </a>

            <% if ("customer".equals(userType)) { %>

                <a class="btn-logout"
                   href="<%= base %>/LogoutServlet"
                   onclick="return showLogoutConfirm(this.href);">
                    Log Out
                </a>

            <% } else { %>

                <a class="btn-logout"
                   style="background:#2f8cc9;"
                   href="<%= base %>/login.jsp">
                    Log In
                </a>

            <% } %>

        <% } else if ("admin".equals(userType)) { %>

            <a href="<%= base %>/admin/dashboard.jsp">
                Dashboard
            </a>

            <div class="nav-dropdown">
                <a href="#" onclick="return false;">
                    Manage &#9662;
                </a>

                <div class="nav-dropdown-content">
                    <a href="<%= base %>/admin/manage_task.jsp">Manage Task</a>
                    <a href="<%= base %>/admin/manage_booking.jsp">Manage Booking</a>
                    <a href="<%= base %>/admin/manage_payment.jsp">Manage Payment</a>
                    <a href="<%= base %>/admin/manage_review.jsp">Manage Review</a>
                    <a href="<%= base %>/admin/manage_packages.jsp">Manage Package</a>
                    <a href="<%= base %>/admin/manage_availability.jsp">Manage Availability</a>
                    <a href="<%= base %>/admin/manage_staff.jsp">Manage Staff</a>
                </div>
            </div>

            <a href="<%= base %>/admin/generate_report.jsp">
                Generate Report
            </a>

            <a href="<%= base %>/admin/profile.jsp">
                Profile
            </a>

            <a class="btn-logout"
               href="<%= base %>/LogoutServlet"
               onclick="return showLogoutConfirm(this.href);">
                Log Out
            </a>

        <% } else if ("staff".equals(userType)) { %>

            <a href="<%= base %>/staff/dashboard.jsp">
                Dashboard
            </a>

            <div class="nav-dropdown">
                <a href="#" onclick="return false;">
                    Manage &#9662;
                </a>

                <div class="nav-dropdown-content">
                    <a href="<%= base %>/staff/manage_booking.jsp">Manage Booking</a>
                    <a href="<%= base %>/staff/manage_payment.jsp">Manage Payment</a>
                    <a href="<%= base %>/staff/manage_customers.jsp">Manage Customers</a>
                    <a href="<%= base %>/staff/manage_review.jsp">Manage Review</a>
                </div>
            </div>

            <a href="<%= base %>/staff/profile.jsp">
                Profile
            </a>

            <a class="btn-logout"
               href="<%= base %>/LogoutServlet"
               onclick="return showLogoutConfirm(this.href);">
                Log Out
            </a>

        <% } %>

    </nav>

</header>

<% if (userType != null) { %>

<div id="logoutModal"
     style="display:none; position:fixed; inset:0;
     background:rgba(28,43,57,.55); z-index:999;
     align-items:center; justify-content:center;">

    <div style="background:#fff; border-radius:12px;
         padding:26px 30px; max-width:340px; width:90%;
         text-align:center; box-shadow:0 10px 30px rgba(0,0,0,.25);">

        <h3 style="color:#1c2b39; margin-bottom:10px;">
            Log Out
        </h3>

        <p style="color:#5f7382; margin-bottom:20px;">
            Are you sure you want to log out?
        </p>

        <button type="button"
                class="btn btn-secondary"
                onclick="hideLogoutConfirm()">
            Cancel
        </button>

        <a id="logoutYes"
           class="btn btn-danger"
           href="#"
           style="margin-left:8px;">
            Yes, Log Out
        </a>

    </div>
</div>

<script>
function showLogoutConfirm(url) {
    document.getElementById('logoutYes').href = url;
    document.getElementById('logoutModal').style.display = 'flex';
    return false;
}

function hideLogoutConfirm() {
    document.getElementById('logoutModal').style.display = 'none';
}
</script>

<% } %>

<main class="container">
