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
    <title>Admin — List Customers</title>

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
                <a href="adminCustomers.jsp" class="sidebar-link active">Customers</a>
                <a href="adminSales.jsp" class="sidebar-link">Sales</a>
                <a href="adminProducts.jsp" class="sidebar-link active">Products</a>
            </div>

            <!-- MAIN CONTENT -->
            <div class="main-content">

                <h1>List Customers</h1>

                <%
                    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
                    String uid = "sa";
                    String pw  = "304#sa#pw";
                    NumberFormat curr = NumberFormat.getCurrencyInstance();

                    try {
                        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                        Connection con = DriverManager.getConnection(url, uid, pw);

                        String sql = "SELECT * FROM customer ORDER BY customerId";
                        PreparedStatement pstmt = con.prepareStatement(sql);
                        ResultSet rst = pstmt.executeQuery();
                %>

                <!-- Customer TABLE -->
                <div class="scroll-box">
                    <table class="table table-dark table-hover table-striped">
                        <thead>
                        <tr>
                            <th>ID</th>
                            <th>First</th>
                            <th>Last</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>City</th>
                            <th>Country</th>
                        </tr>
                        </thead>

                        <tbody>
                        <%
                            while (rst.next()) {
                                int id = rst.getInt("customerId");
                                String first = rst.getString("firstName");
                                String last = rst.getString("lastName");
                                String email = rst.getString("email");
                                String phone = rst.getString("phonenum");
                                String city = rst.getString("city");
                                String country = rst.getString("country");

                                // These pages can be renamed to whatever you want
                                String editLink = "adminCustomersEdit.jsp?id=" + id;
                                String deleteLink = "handleCustomer.jsp?mode=delete&id=" + id;
                        %>

                        <tr>
                            <td><%= id %></td>
                            <td><%= first %></td>
                            <td><%= last %></td>
                            <td><%= email %></td>
                            <td><%= phone %></td>
                            <td><%= city %></td>
                            <td><%= country %></td>

                        </tr>

                        <% } %>
                        </tbody>
                    </table>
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
