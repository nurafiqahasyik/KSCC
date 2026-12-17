
<%@ page import="java.sql.*" %>
<%@ page import="com.kscc.util.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<% 
    request.setAttribute("pageTitle", "Packages");
%>
<%@ include file="../includes/header.jsp" %>
<%!
    public String h(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    String[] images = {
        "package1.jpg",
        "package2.jpg",
        "package3.webp"
    };

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>KSCC | Kuala Selangor Cabin Camp</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/assets/css/style.css">

    <style>
        /* ===== MAIN PAGE DESIGN ===== */

        .hero {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 50px 20px;
            flex-wrap: wrap;
            gap: 20px;
        }

        .tags {
            display: flex;
            gap: 10px;
            margin-bottom: 25px;
            flex-wrap: wrap;
        }

        .tags span {
            background: #cfd4db;
            padding: 8px 15px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: bold;
            color: #ffffff;
        }

        .hero h1 {
            font-size: 45px;
            font-weight: 900;
            margin-bottom: 20px;
            color: #000;
        }

        .hero p {
            max-width: 500px;
            line-height: 1.8;
            letter-spacing: 1px;
            color: #555;
            font-size: 13px;
        }

        .hero-text {
            flex: 1;
            min-width: 300px;
        }

        .hero-logo {
            flex: 0 0 auto;
            display: flex;
            justify-content: center;
        }

        .hero-logo img {
            width: 280px;
            max-width: 100%;
        }

        .packages-section {
            background: white;
            border-radius: 20px;
            padding: 35px;
        }

        .package-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            flex-wrap: wrap;
            gap: 12px;
        }

        .package-header h2 {
            letter-spacing: 2px;
            color: #000;
            font-size: 24px;
        }

        .explore-btn {
            background: #2f8cc9;
            color: white;
            border: none;
            padding: 12px 25px;
            border-radius: 20px;
            cursor: pointer;
            font-weight: bold;
        }

        .card-container {
            display: flex;
            gap: 25px;
            flex-wrap: wrap;
        }

        .pkg-card {
            flex: 1;
            min-width: 280px;
            max-width: 340px;
            background: #d7e9f3;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 10px rgba(0,0,0,0.2);
            text-decoration: none;
            color: inherit;
            display: block;
            transition: .2s;
        }

        .pkg-card:hover {
            background-color: #537cb4;
            color: white;
        }

        .pkg-card img {
            width: 100%;
            height: 180px;
            object-fit: cover;
            display: block;
        }

        .pkg-card p {
            padding: 18px;
            font-weight: bold;
            font-size: 13px;
            letter-spacing: 1px;
            text-align: center;
        }
    </style>
</head>

<body>

<main class="container">

    <!-- HERO SECTION -->

    <section class="hero">

        <div class="hero-text">

            <div class="tags">
                <span>CONSULTATION CAMP</span>
                <span>REUNION</span>
                <span>BARBECUE</span>
            </div>

            <h1>
                WELCOME TO <br>
                KUALA SELANGOR CABIN CAMP
            </h1>

            <p>
                EXPERIENCE A UNIQUE AND DIFFERENT GETAWAY WITH US
                AT KUALA SELANGOR CABIN CAMP (KSCC),
                WHERE YOU CAN ENJOY A HARMONIOUS, PEACEFUL,
                AND ECO-FRIENDLY ENVIRONMENT.
            </p>

        </div>

        <div class="hero-logo">
            <img src="<%= request.getContextPath() %>/assets/img/KSCC.png"
                 alt="KSCC">
        </div>

    </section>


    <!-- PACKAGE SECTION -->

    <section class="packages-section">

        <div class="package-header">

            <h2>DISCOVER OUR POPULAR PACKAGES</h2>

            <button class="explore-btn"
                    onclick="document.querySelector('.card-container').scrollIntoView({behavior:'smooth'});">
                EXPLORE MORE
            </button>

        </div>

        <div class="card-container">

            <%
                try {
                    conn = DBConnection.getConnection();

                    if (conn != null) {

                        String sql = "SELECT * FROM main_package ORDER BY mainID";

                        ps = conn.prepareStatement(sql);
                        rs = ps.executeQuery();

                        while (rs.next()) {

                            int mainID = rs.getInt("mainID");
                            String mainName = rs.getString("mainName");

                            String imageName = "package1.jpg";

                            if (mainID >= 1 && mainID <= 3) {
                                imageName = images[mainID - 1];
                            }
            %>

                <a class="pkg-card"
                   href="<%= request.getContextPath() %>/customer/package_details.jsp?main=<%= mainID %>">

                    <img src="<%= request.getContextPath() %>/assets/img/<%= imageName %>"
                         alt="<%= h(mainName) %>">

                    <p><%= h(mainName.toUpperCase()) %></p>

                </a>

            <%
                        }

                    } else {
            %>

                <p>Unable to connect to database.</p>

            <%
                    }

                } catch (SQLException e) {
                    e.printStackTrace();
            %>

                <p>Unable to load packages. Please try again later.</p>

            <%
                } finally {

                    try {
                        if (rs != null) rs.close();
                        if (ps != null) ps.close();
                        if (conn != null) conn.close();
                    } catch (SQLException e) {
                        e.printStackTrace();
                    }
                }
            %>

        </div>

    </section>

</main>

<footer class="footer">
    &copy; 2026 Kuala Selangor Cabin Camp — Booking Management System
</footer>

</body>
</html>
