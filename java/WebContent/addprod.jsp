<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Add a product</title>
<link rel="stylesheet" href="bootstrap.min.css">
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>

<!-- ===========================
     NAVBAR
     =========================== -->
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

<%
    // Authentication check
    if (session.getAttribute("authenticatedUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<div class="container hero-container">
    <div class="hero-card" style="max-width: 450px;">
       <h1>Add Product</h1>
        <form method="post" action="handleAddProd.jsp">

            <div class="form-group">
                <label>Name:</label>
                <input type="text" name="name" class="form-control" required>
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Category Id:</label>
                <input type="number" name="categoryId" class="form-control" required>
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Product Description:</label>
                <input type="text" name="productDesc" class="form-control" required>
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Price:</label>
                <input type="number" step="0.01" name="productPrice" class="form-control" required>
            </div>

            <div style="margin-top: 25px;">
                <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">Add Product</button>
            </div>

        </form>
    </div>
</div>


</body>
</html>