
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Login | KSCC</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/style.css">
</head>

<body>

<div class="auth-wrap">

    <div class="auth-box">

        <h1>🏕️ KSCC Booking</h1>

        <p class="sub">
            Kuala Selangor Cabin Camp — please log in
        </p>

        <% if (request.getAttribute("error") != null) { %>

            <div class="alert alert-error">
                <%= request.getAttribute("error") %>
            </div>

        <% } %>

        <form method="POST"
              action="${pageContext.request.contextPath}/LoginHandler">

            <div class="form-group">

                <label for="custEmail">Email</label>

                <input type="email"
                       id="email"
                       name="custEmail"
                       required>

            </div>

            <div class="form-group">

                <label for="custPassword">Password</label>

                <input type="password"
                       id="password"
                       name="custPassword"
                       required>

            </div>

            <button type="submit" class="btn">
                Login
            </button>

        </form>

        <div class="auth-links">
            New customer?
            <a href="${pageContext.request.contextPath}/registerForm.jsp">
                Register here
            </a>
        </div>

    </div>

</div>

</body>
</html>
