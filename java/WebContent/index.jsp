<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.lang.String" %>
<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Nathan & Laura's Grocery</title>

    <!-- Bootstrap -->
    <link rel="stylesheet" href="bootstrap.min.css">
    <!-- Custom theme -->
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
    <div class="hero-card">
        <h1>Welcome to Nathan And Laura's Grocery</h1>
        <p class="lead">
            Your online shop for fresh groceries and everyday essentials.
        </p>

        <div class="hero-buttons">
            <a class="btn btn-main btn-lg" href="listprod.jsp">
                Begin Shopping
            </a>

            <% if (userName == null) { %>
                <a class="btn btn-outline-main btn-lg" href="login.jsp">
                    Login
                </a>
            <% } else { %>
                <span class="signed-in-text">
                    Signed in as <strong><%= userName %></strong>
                </span>
            <% } %>
        </div>

        <div class="hero-links">

            <% if (userName != null) { %>

                <a href="listorder.jsp">List All Orders</a>
                <span>&middot;</span>

                <a href="editAccount.jsp">Edit Account</a>
                <span>&middot;</span>

                <a href="customer.jsp">Customer Info</a>

                <% if ("admin".equalsIgnoreCase(userName)) { %>
                    <span>&middot;</span>
                    <a href="admin.jsp">Administrators</a>
                <% } %>

            <% }  %>

        </div>

        <hr>

        <p class="debug-title">Shipment test links (for debugging):</p>
        <p class="debug-links">
            <a href="ship.jsp?orderId=1">Test Ship orderId = 1</a><br>
            <a href="ship.jsp?orderId=3">Test Ship orderId = 3</a>
        </p>
    </div>
</div>

</body>
</html>
