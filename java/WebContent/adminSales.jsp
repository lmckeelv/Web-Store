<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Administrator Sales Report</title>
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

<!-- ===========================
     MAIN PAGE CONTENT
     =========================== -->
<div class="container hero-container">
    <div class="hero-card" style="max-width: 925px;">

        <div class="admin-layout">
            
            <!-- SIDEBAR -->
            <div class="sidebar">
                <h3 class="sidebar-title">Admin Panel</h3>

                <a href="admin.jsp" class="sidebar-link">Dashboard</a>
                <a href="adminCustomers.jsp" class="sidebar-link">Customers</a>
                <a href="AdminSales.jsp" class="sidebar-link active">Sales</a>
                <a href="adminproducts.jsp" class="sidebar-link">Products</a>
            </div>

            <!-- MAIN CONTENT -->
            <div class="main-content">
<%
    // Authentication check
    if (session.getAttribute("authenticatedUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    NumberFormat curr = NumberFormat.getCurrencyInstance();

    try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            String sql = 
                "SELECT CAST(orderDate AS DATE) AS orderDate, COUNT(*) AS numOrders, " +
                "SUM(totalAmount) AS totalOrderAmount " +
                "FROM ordersummary " +
                "GROUP BY CAST(orderDate AS DATE) " +
                "ORDER BY CAST(orderDate AS DATE) ASC";

            PreparedStatement pstmt = con.prepareStatement(sql);
            ResultSet rst = pstmt.executeQuery();
%>

    <h1>Administrator Sales Report</h1>
    <p class="summary-heading">Total Sales Amount by Day</p>

    <!-- Branded table -->
    <table class="table-branded">
        <tr>
            <th>Date</th>
            <th>Total Amount</th>
            <th>Total Orders</th>
        </tr>

        <%
            while (rst.next()) {
                String date = rst.getString("orderDate");
                double totalAmt = rst.getDouble("totalOrderAmount");
                int totalorder = rst.getInt("numOrders");
        %>

        <tr>
            <td><%= date %></td>
            <td><%= curr.format(totalAmt) %></td>
            <td><%= totalorder %></td>
        </tr>

        <% } %>

    </table>
    <%
    String sql2 = "SELECT * FROM ordersummary ORDER BY orderId";
    PreparedStatement pstmt2 = con.prepareStatement(sql2);
    ResultSet rst2 = pstmt2.executeQuery();
    %>

    <!-- Order TABLE -->
    <div class="scroll-box mt-20">
        <table class="table table-dark table-hover table-striped">
            <thead>
            <tr>
                <th>Order ID</th>
                <th>Order Date</th>
                <th>Total Amount</th>
                <th>Ship To</th>
                <th>City</th>
                <th>Country</th>
                <th>Customer ID</th>
            </tr>
            </thead>

            <tbody>
            <%
                while (rst2.next()) {
                    int orderId = rst2.getInt("orderId");
                    java.sql.Timestamp orderDate = rst2.getTimestamp("orderDate");
                    double totalAmount = rst2.getDouble("totalAmount");

                    String addr = rst2.getString("shiptoAddress");
                    String city = rst2.getString("shiptoCity");
                    String country = rst2.getString("shiptoCountry");
                    int customerId = rst2.getInt("customerId");
            %>

            <tr>
                <td><%= orderId %></td>
                <td><%= orderDate %></td>
                <td><%= curr.format(totalAmount) %></td>
                <td><%= addr %></td>
                <td><%= city %></td>
                <td><%= country %></td>
                <td><%= customerId %></td>
            </tr>

            <% } %>
            </tbody>
        </table>
    </div>

<%
        }
    } catch (Exception ex) {
%>

    <h3 style="color: var(--princeton);">Error: <%= ex.getMessage() %></h3>

<%
        ex.printStackTrace();
    }
%>
                </div>
            </div>
        </div>
    </div>
</div>

</body>
</html>
