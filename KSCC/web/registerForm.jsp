
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Register | KSCC</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/style.css">
</head>

<body>

<div class="auth-wrap">

    <div class="auth-box">

        <h1>Create Account</h1>

        <p class="sub">Register as a KSCC customer</p>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-error">
                <%= request.getAttribute("error") %>
            </div>
        <% } %>

        <% if (request.getAttribute("success") != null) { %>
            <div class="alert alert-success">
                <%= request.getAttribute("success") %>
                <a href="${pageContext.request.contextPath}/loginForm.jsp">
                    Login
                </a>
            </div>
        <% } %>

        <form method="POST"
              action="${pageContext.request.contextPath}/RegisterHandler">

            <div class="form-group">
                <label>Full Name</label>
                <input type="text"
                       name="custName"
                       required>
            </div>

            <div class="form-group">
                <label>Email</label>
                <input type="email"
                       name="custEmail"
                       required>
            </div>

            <div class="form-group">
                <label>Phone Number</label>
                <input type="tel"
                       name="custPhoneNum"
                       pattern="[0-9+\-\s]{9,15}"
                       required>
            </div>

            <div class="form-group">
                <label>Password (min 6 characters)</label>

                <div style="position:relative;">
                    <input type="password"
                           id="regPassword"
                           name="custPassword"
                           required
                           minlength="6"
                           style="padding-right:42px;">

                    <span title="Hover to show password"
                          onmouseover="document.getElementById('regPassword').type='text'"
                          onmouseout="document.getElementById('regPassword').type='password'"
                          style="position:absolute; right:12px; top:50%; transform:translateY(-50%); cursor:pointer; user-select:none;">
                        &#128065;
                    </span>
                </div>
            </div>

            <div class="form-group">
                <label>Confirm Password</label>

                <div style="position:relative;">
                    <input type="password"
                           id="regPassword2"
                           name="confirmPassword"
                           required
                           minlength="6"
                           style="padding-right:42px;">

                    <span title="Hover to show password"
                          onmouseover="document.getElementById('regPassword2').type='text'"
                          onmouseout="document.getElementById('regPassword2').type='password'"
                          style="position:absolute; right:12px; top:50%; transform:translateY(-50%); cursor:pointer; user-select:none;">
                        &#128065;
                    </span>
                </div>
            </div>

            <button type="submit" class="btn">
                Register
            </button>

        </form>

        <div class="auth-links">
            <a href="${pageContext.request.contextPath}/loginForm.jsp">
                Back to login
            </a>
        </div>

    </div>

</div>

</body>
</html>
