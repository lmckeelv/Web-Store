<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Customer Profile</title>
<link rel="stylesheet" href="css/styles.css">

<style>

/* Amber section headers */
.profile-header-bar {
    background: var(--amber) !important;
    color: var(--deep-blue) !important;
    padding: 14px 20px;
    border-radius: 6px 6px 0 0;
    font-weight: 700;
    font-size: 1.25rem;
    margin-bottom: 0;
}

/* Remove top rounding so headers attach cleanly */
.profile-card-wrapper .table-branded {
    border-top-left-radius: 0 !important;
    border-top-right-radius: 0 !important;
    border-bottom-left-radius: 12px !important;
    border-bottom-right-radius: 12px !important;
}

/* Deep blue rows (match global table style) */
.profile-table th,
.profile-table td {
    background: var(--deep-blue) !important;
    color: var(--light-text) !important;
    padding: 12px 16px !important;
    border-bottom: 1px solid rgba(255,255,255,0.15) !important;
}

/* Amber label divider */
.profile-table th {
    border-right: 1px solid rgba(255,255,255,0.15) !important;
}

/* First row stays correct color (deep blue) */
.profile-table tr:first-child th {
    background: var(--deep-blue) !important;
    color: var(--light-text) !important;
}

</style>

</head>

<body class="home-body">

<!-- ===========================
     NAVBAR
     =========================== -->
<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>

<nav class="navbar navbar-inverse navbar-fixed-top navbar-custom">
    <div class="container">

        <div class="navbar-header">
            <a class="navbar-brand" href="index.jsp">
                Nathan &amp; Laura's Grocery
            </a>
        </div>

        <div class="navbar-links">
            <a href="listprod.jsp">Shop</a>
            <a href="listorder.jsp">Orders</a>
            <a href="customer.jsp">Customer Info</a>
            <a href="admin.jsp">Admin</a>

            <% if (userName == null) { %>
                <a href="login.jsp">Login</a>
            <% } else { %>
                <a href="logout.jsp">Logout</a>
            <% } %>
        </div>

    </div>
</nav>

<!-- ===========================
     PAGE CONTENT
     =========================== -->

<%
    if (userName == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int custId = -1;
    String firstName = "", lastName = "", email = "",
           phone = "", address = "", city = "",
           state = "", postal = "", country = "";
%>

<div class="page-wrap card-blue">

<%
    try (Connection con = DriverManager.getConnection(url, uid, pw)) {

        String sql = "SELECT * FROM Customer WHERE userid = ?";
        PreparedStatement pstmt = con.prepareStatement(sql);
        pstmt.setString(1, userName);

        ResultSet rst = pstmt.executeQuery();

        if (rst.next()) {

            custId    = rst.getInt(1);
            firstName = rst.getString(2);
            lastName  = rst.getString(3);
            email     = rst.getString(4);
            phone     = rst.getString(5);
            address   = rst.getString(6);
            city      = rst.getString(7);
            state     = rst.getString(8);
            postal    = rst.getString(9);
            country   = rst.getString(10);
%>

    <!-- Title -->
    <h1>Customer Profile</h1>
    <p class="summary-heading">Account Details for <strong><%= firstName %> <%= lastName %></strong></p>

    <!-- Personal Info -->
    <div class="profile-header-bar">Personal Information</div>
    <div class="profile-card-wrapper">
        <table class="table-branded profile-table">
            <tr><th>Customer ID</th><td><%= custId %></td></tr>
            <tr><th>First Name</th><td><%= firstName %></td></tr>
            <tr><th>Last Name</th><td><%= lastName %></td></tr>
            <tr><th>Email</th><td><%= email %></td></tr>
            <tr><th>Phone</th><td><%= phone %></td></tr>
        </table>
    </div>

    <!-- Address Info -->
    <div class="profile-header-bar" style="margin-top:25px;">Address Details</div>
    <div class="profile-card-wrapper">
        <table class="table-branded profile-table">
            <tr><th>Address</th><td><%= address %></td></tr>
            <tr><th>City</th><td><%= city %></td></tr>
            <tr><th>State</th><td><%= state %></td></tr>
            <tr><th>Postal Code</th><td><%= postal %></td></tr>
            <tr><th>Country</th><td><%= country %></td></tr>
        </table>
    </div>

    <!-- Metadata -->
    <div class="profile-header-bar" style="margin-top:25px;">Account Metadata</div>
    <div class="profile-card-wrapper">
        <table class="table-branded profile-table">
            <tr><th>User ID</th><td><%= userName %></td></tr>
        </table>
    </div>

    <div class="mt-20">
        <a href="index.jsp" class="btn-secondary">Return Home</a>
    </div>

<%
        } else {
%>

    <h1 style="color: var(--princeton);">Customer Not Found</h1>
    <a href="index.jsp" class="btn-secondary">Return Home</a>

<%
        }

        rst.close();
        pstmt.close();

    } catch (SQLException ex) {
%>

    <h1 style="color: var(--princeton);">Database Error</h1>
    <p><%= ex.getMessage() %></p>
    <a href="index.jsp" class="btn-secondary">Return Home</a>

<%
    }
%>

</div>

</body>
</html>
