<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<%
    String userName = (String) session.getAttribute("authenticatedUser");

    // Require admin login
    if (userName == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin — Manage Products</title>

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

<div class="container hero-container">
    <div class="hero-card" style="max-width: 925px;">

        <div class="admin-layout">
            
            <!-- SIDEBAR -->
            <div class="sidebar">
                <h3 class="sidebar-title">Admin Panel</h3>

                <a href="admin.jsp" class="sidebar-link">Dashboard</a>
                <a href="adminCustomers.jsp" class="sidebar-link">Customers</a>
                <a href="AdminSales.jsp" class="sidebar-link">Sales</a>
                <a href="adminproducts.jsp" class="sidebar-link active">Products</a>
            </div>

            <!-- MAIN CONTENT -->
            <div class="main-content">

                <h1>Manage Products</h1>

                <%
                    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
                    String uid = "sa";
                    String pw  = "304#sa#pw";
                    NumberFormat curr = NumberFormat.getCurrencyInstance();

                    try {
                        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                        Connection con = DriverManager.getConnection(url, uid, pw);

                        String sql = "SELECT productId, productName, productPrice FROM product ORDER BY productId";
                        PreparedStatement pstmt = con.prepareStatement(sql);
                        ResultSet rst = pstmt.executeQuery();
                %>

                <!-- PRODUCT TABLE -->
                <div class="scroll-box">
                    <table class="table table-dark table-hover table-striped">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>Product</th>
                            <th>Price</th>
                            <th style="width: 170px;">Actions</th>
                        </tr>
                        </thead>

                        <tbody>
                        <%
                            while (rst.next()) {
                                int id = rst.getInt("productId");
                                String prodName = rst.getString("productName");
                                double price = rst.getDouble("productPrice");

                                String editLink = "addprod.jsp?id=" + id;
                                String deleteLink = "handleProd.jsp?mode=delete&id=" + id;
                        %>

                        <tr>
                            <td><%= id %></td>
                            <td><%= prodName %></td>
                            <td><%= curr.format(price) %></td>

                            <td>
                                <a href="<%= editLink %>" class="btn btn-warning btn-sm">Edit</a>

                                <a href="<%= deleteLink %>"
                                class="btn btn-danger btn-sm"
                                onclick="return confirm('Are you sure you want to delete this product?');">
                                Delete
                                </a>
                            </td>
                        </tr>

                        <% } %>
                        </tbody>
                    </table>
                </div>
    
                <div align="right" class="button-row" style="margin-top: 25px;">
                    <a href="addprod.jsp" class="btn-secondary">Add Product</a>
                </div>

                <%
                        rst.close();
                        pstmt.close();
                        con.close();
                    } catch (Exception ex) {
                        out.println("<p>Error: " + ex + "</p>");
                    }
                %>

            </div>
        </div> 


    </div>
</div>

</body>
</html>
