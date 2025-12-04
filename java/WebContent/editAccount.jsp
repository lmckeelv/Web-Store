<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    String userName = (String) session.getAttribute("authenticatedUser");
    if (userName == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String message = null;

    String firstName  = "";
    String lastName   = "";
    String email      = "";
    String phone      = "";
    String address    = "";
    String city       = "";
    String state      = "";
    String postalCode = "";
    String country    = "";

    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;databaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";

    try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            if ("POST".equalsIgnoreCase(request.getMethod())) {
                String newPhone      = request.getParameter("phonenum");
                String newAddress    = request.getParameter("address");
                String newCity       = request.getParameter("city");
                String newState      = request.getParameter("state");
                String newPostalCode = request.getParameter("postalCode");
                String newCountry    = request.getParameter("country");
                String newPassword   = request.getParameter("password");

                if (newPhone != null)      newPhone = newPhone.trim();
                if (newAddress != null)    newAddress = newAddress.trim();
                if (newCity != null)       newCity = newCity.trim();
                if (newState != null)      newState = newState.trim();
                if (newPostalCode != null) newPostalCode = newPostalCode.trim();
                if (newCountry != null)    newCountry = newCountry.trim();
                if (newPassword != null)   newPassword = newPassword.trim();

                if (newAddress == null || newAddress.isEmpty()
                 || newCity == null || newCity.isEmpty()
                 || newCountry == null || newCountry.isEmpty()) {
                    message = "Address, city, and country cannot be empty.";
                }
                else if (newPassword != null && !newPassword.isEmpty()) {
                    if (newPassword.length() < 6
                        || !newPassword.matches(".*[A-Za-z].*")
                        || !newPassword.matches(".*[0-9].*")) {
                        message = "Password must be at least 6 characters and include letters and numbers.";
                    } else {
                        String updateSql =
                            "UPDATE customer SET phonenum = ?, address = ?, city = ?, state = ?, " +
                            "postalCode = ?, country = ?, password = ? WHERE userid = ?";

                        try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                            ps.setString(1, newPhone);
                            ps.setString(2, newAddress);
                            ps.setString(3, newCity);
                            ps.setString(4, newState);
                            ps.setString(5, newPostalCode);
                            ps.setString(6, newCountry);
                            ps.setString(7, newPassword);
                            ps.setString(8, userName);

                            int rows = ps.executeUpdate();
                            if (rows == 1) {
                                message = "Account information and password updated successfully.";
                            } else {
                                message = "Could not update account. Please try again.";
                            }
                        }
                    }
                } else {
                    String updateSql =
                        "UPDATE customer SET phonenum = ?, address = ?, city = ?, state = ?, " +
                        "postalCode = ?, country = ? WHERE userid = ?";

                    try (PreparedStatement ps = con.prepareStatement(updateSql)) {
                        ps.setString(1, newPhone);
                        ps.setString(2, newAddress);
                        ps.setString(3, newCity);
                        ps.setString(4, newState);
                        ps.setString(5, newPostalCode);
                        ps.setString(6, newCountry);
                        ps.setString(7, userName);

                        int rows = ps.executeUpdate();
                        if (rows == 1) {
                            message = "Account information updated successfully.";
                        } else {
                            message = "Could not update account. Please try again.";
                        }
                    }
                }
            }

            String selectSql =
                "SELECT firstName, lastName, email, phonenum, address, city, state, " +
                "postalCode, country FROM customer WHERE userid = ?";

            try (PreparedStatement ps = con.prepareStatement(selectSql)) {
                ps.setString(1, userName);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        firstName  = rs.getString("firstName");
                        lastName   = rs.getString("lastName");
                        email      = rs.getString("email");
                        phone      = rs.getString("phonenum");
                        address    = rs.getString("address");
                        city       = rs.getString("city");
                        state      = rs.getString("state");
                        postalCode = rs.getString("postalCode");
                        country    = rs.getString("country");

                        if (phone == null)      phone = "";
                        if (address == null)    address = "";
                        if (city == null)       city = "";
                        if (state == null)      state = "";
                        if (postalCode == null) postalCode = "";
                        if (country == null)    country = "";
                    } else {
                        message = "Could not find your account in the database.";
                    }
                }
            }

        }
    } catch (Exception e) {
        message = "Database error: " + e.getMessage();
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Account</title>

    <link rel="stylesheet" href="bootstrap.min.css">
    <link rel="stylesheet" href="css/styles.css">
</head>

<body class="home-body">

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

<div class="container hero-container">
    <div class="hero-card" style="max-width: 600px;">

        <h1>Edit Account</h1>
        <p class="lead">Update your address information and optionally change your password.</p>

        <% if (message != null) { %>
            <p style="color: var(--princeton); font-weight: bold;">
                <%= message %>
            </p>
        <% } %>

        <form method="post" action="editAccount.jsp">

            <div class="form-group">
                <label>First Name:</label>
                <input type="text" class="form-control" value="<%= firstName %>" readonly>
            </div>

            <div class="form-group">
                <label>Last Name:</label>
                <input type="text" class="form-control" value="<%= lastName %>" readonly>
            </div>

            <div class="form-group">
                <label>Email:</label>
                <input type="email" class="form-control" value="<%= email %>" readonly>
            </div>

            <hr>

            <div class="form-group">
                <label>Phone:</label>
                <input type="text" name="phonenum" class="form-control" value="<%= phone %>">
            </div>

            <div class="form-group">
                <label>Address*:</label>
                <input type="text" name="address" class="form-control" value="<%= address %>">
            </div>

            <div class="form-group">
                <label>City*:</label>
                <input type="text" name="city" class="form-control" value="<%= city %>">
            </div>

            <div class="form-group">
                <label>State/Province:</label>
                <input type="text" name="state" class="form-control" value="<%= state %>">
            </div>

            <div class="form-group">
                <label>Postal Code:</label>
                <input type="text" name="postalCode" class="form-control" value="<%= postalCode %>">
            </div>

            <div class="form-group">
                <label>Country*:</label>
                <input type="text" name="country" class="form-control" value="<%= country %>">
            </div>

            <hr>

            <div class="form-group">
                <label>New Password (leave blank to keep current):</label>
                <input type="password" name="password" class="form-control">
            </div>

            <div style="margin-top: 25px;">
                <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">
                    Save Changes
                </button>
            </div>
        </form>
    </div>
</div>

</body>
</html>
