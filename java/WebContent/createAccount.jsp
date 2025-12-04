<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>

<%
    String userName = (String) session.getAttribute("authenticatedUser");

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
    String userid     = "";
    String password   = "";

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        firstName  = request.getParameter("firstName");
        lastName   = request.getParameter("lastName");
        email      = request.getParameter("email");
        phone      = request.getParameter("phonenum");
        address    = request.getParameter("address");
        city       = request.getParameter("city");
        state      = request.getParameter("state");
        postalCode = request.getParameter("postalCode");
        country    = request.getParameter("country");
        userid     = request.getParameter("userid");
        password   = request.getParameter("password");

        firstName  = (firstName  == null) ? "" : firstName.trim();
        lastName   = (lastName   == null) ? "" : lastName.trim();
        email      = (email      == null) ? "" : email.trim();
        address    = (address    == null) ? "" : address.trim();
        city       = (city       == null) ? "" : city.trim();
        country    = (country    == null) ? "" : country.trim();
        userid     = (userid     == null) ? "" : userid.trim();
        password   = (password   == null) ? "" : password.trim();
        phone      = (phone      == null) ? "" : phone.trim();
        state      = (state      == null) ? "" : state.trim();
        postalCode = (postalCode == null) ? "" : postalCode.trim();

        if (firstName.isEmpty() || lastName.isEmpty() || email.isEmpty() ||
            address.isEmpty() || city.isEmpty() || country.isEmpty() ||
            userid.isEmpty() || password.isEmpty()) {

            message = "Please fill in all required fields marked with *.";
        }

        // --- EMAIL FORMAT ---
        else if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
            message = "Please enter a valid email address.";
        }

        // --- USERID RULES ---
        else if (!userid.matches("^[A-Za-z0-9_]{4,20}$")) {
            message = "Username must be 4–20 characters and use letters, numbers, or _ only.";
        }

        // --- PASSWORD RULES ---
        else if (password.length() < 6 ||
                 !password.matches(".*[A-Za-z].*") ||
                 !password.matches(".*[0-9].*")) {

            message = "Password must be at least 6 characters and include both letters and numbers.";
        }

        else {
            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;databaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String checkSql = "SELECT COUNT(*) FROM customer WHERE userid = ?";
                try (PreparedStatement check = con.prepareStatement(checkSql)) {
                    check.setString(1, userid);
                    
                    try (ResultSet rs = check.executeQuery()) {
                        if (rs.next() && rs.getInt(1) > 0) {
                            message = "That username is already in use. Please choose another.";
                        } else {
                            // Otherwise, insert new customer

                            String insertSql =
                                "INSERT INTO customer " +
                                "(firstName, lastName, email, phonenum, address, city, state, postalCode, country, userid, password) " +
                                "VALUES (?,?,?,?,?,?,?,?,?,?,?)";

                            try (PreparedStatement ins = con.prepareStatement(insertSql)) {
                                ins.setString(1,  firstName);
                                ins.setString(2,  lastName);
                                ins.setString(3,  email);
                                ins.setString(4,  phone);
                                ins.setString(5,  address);
                                ins.setString(6,  city);
                                ins.setString(7,  state);
                                ins.setString(8,  postalCode);
                                ins.setString(9,  country);
                                ins.setString(10, userid);
                                ins.setString(11, password);

                                int rows = ins.executeUpdate();
                                if (rows == 1) {
                                    session.setAttribute("authenticatedUser", userid);
                                    session.removeAttribute("loginMessage");

                                    response.sendRedirect("index.jsp");
                                    return;
                                } else {
                                    message = "Could not create account. Please try again.";
                                }
                            }
                        }
                    }
                }

            } catch (SQLException e) {
                message = e.getMessage();
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Create Account</title>

    <link rel="stylesheet" href="bootstrap.min.css">
    <link rel="stylesheet" href="css/styles.css">
</head>

<body class="home-body">

<!-- NAVBAR (same as login.jsp) -->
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

        <h1>Create Account</h1>
        <p class="lead">Enter your information to create a new customer account.</p>

        <% if (message != null) { %>
            <p style="color: red; font-weight: bold;">
                <%= message %>
            </p>
        <% } %>

        <form method="post" action="createAccount.jsp">
            <!-- Basic customer info -->
            <div class="form-group">
                <label>First Name*:</label>
                <input type="text" name="firstName" class="form-control"
                       value="<%= request.getParameter("firstName") == null ? "" : request.getParameter("firstName") %>">
            </div>

            <div class="form-group">
                <label>Last Name*:</label>
                <input type="text" name="lastName" class="form-control"
                       value="<%= request.getParameter("lastName") == null ? "" : request.getParameter("lastName") %>">
            </div>

            <div class="form-group">
                <label>Email*:</label>
                <input type="email" name="email" class="form-control"
                       value="<%= request.getParameter("email") == null ? "" : request.getParameter("email") %>">
            </div>

            <div class="form-group">
                <label>Phone:</label>
                <input type="text" name="phonenum" class="form-control"
                       value="<%= request.getParameter("phonenum") == null ? "" : request.getParameter("phonenum") %>">
            </div>

            <div class="form-group">
                <label>Address*:</label>
                <input type="text" name="address" class="form-control"
                       value="<%= request.getParameter("address") == null ? "" : request.getParameter("address") %>">
            </div>

            <div class="form-group">
                <label>City*:</label>
                <input type="text" name="city" class="form-control"
                       value="<%= request.getParameter("city") == null ? "" : request.getParameter("city") %>">
            </div>

            <div class="form-group">
                <label>State/Province:</label>
                <input type="text" name="state" class="form-control"
                       value="<%= request.getParameter("state") == null ? "" : request.getParameter("state") %>">
            </div>

            <div class="form-group">
                <label>Postal Code:</label>
                <input type="text" name="postalCode" class="form-control"
                       value="<%= request.getParameter("postalCode") == null ? "" : request.getParameter("postalCode") %>">
            </div>

            <div class="form-group">
                <label>Country*:</label>
                <input type="text" name="country" class="form-control"
                       value="<%= request.getParameter("country") == null ? "" : request.getParameter("country") %>">
            </div>

            <hr>

            <!-- Login credentials -->
            <div class="form-group">
                <label>Username*:</label>
                <input type="text" name="userid" maxlength="20" class="form-control"
                       value="<%= request.getParameter("userid") == null ? "" : request.getParameter("userid") %>">
            </div>

            <div class="form-group">
                <label>Password*:</label>
                <input type="password" name="password" maxlength="30" class="form-control">
            </div>

            <div style="margin-top: 25px;">
                <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">Create Account</button>
            </div>
        </form>
    </div>
</div>

</body>
</html>
