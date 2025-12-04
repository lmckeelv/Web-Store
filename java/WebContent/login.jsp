<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
    String userName = (String) session.getAttribute("authenticatedUser");
    String loginMessage = (String) session.getAttribute("loginMessage");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login</title>

    <link rel="stylesheet" href="bootstrap.min.css">
    <link rel="stylesheet" href="css/styles.css">
</head>

<body class="home-body">

<!-- NAVBAR -->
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

<!-- LOGIN CARD -->
<div class="container hero-container">
    <div class="hero-card" style="max-width: 450px;">

        <h1>Login</h1>
        <p class="lead">Please enter your username and password.</p>

        <% if (loginMessage != null) { %>
            <p style="color: var(--princeton); font-weight: bold;">
                <%= loginMessage %>
            </p>
        <% } %>

        <p style="margin-top: 15px;">
        New customer?
        <a href="createAccount.jsp">Create an account</a>
        </p>

        <form method="post" action="validateLogin.jsp">

            <div class="form-group">
                <label>Username:</label>
                <input type="text"
                       name="username"
                       maxlength="10"
                       class="form-control"
                       required>
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Password:</label>
                <input type="password"
                       name="password"
                       maxlength="10"
                       class="form-control"
                       required>
            </div>

            <div style="margin-top: 25px;">
                <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">
                    Log In
                </button>
            </div>

        </form>
    </div>
</div>

</body>
</html>
