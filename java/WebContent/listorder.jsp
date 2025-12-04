<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Nathan and Laura's Grocery — Order List</title>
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

            <% 
                String userName = (String) session.getAttribute("authenticatedUser");
                if (userName == null) { 
            %>
                <a href="login.jsp">Login</a>
            <% } else { %>
                <a href="logout.jsp">Logout</a>
            <% } %>
        </div>

    </div>
</nav>


<!-- PAGE CONTENT -->
<div class="page-wrap card-blue">

<h1>Order List</h1>

<%
try { 
    Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver"); 
} catch (ClassNotFoundException e) { 
    out.println("ClassNotFoundException: " + e); 
}

NumberFormat currFormat = NumberFormat.getCurrencyInstance();

try (Connection con = DriverManager.getConnection(url, uid, pw);
     Statement stmt = con.createStatement()) {

    boolean isAdmin = "admin".equalsIgnoreCase(userName);

    String sql = 
        "SELECT os.orderId, os.orderDate, os.customerId, " +
        "(c.firstName + ' ' + c.lastName) AS customerName, os.totalAmount " +
        "FROM ordersummary os " +
        "JOIN customer c ON os.customerId = c.customerId ";

    if (!isAdmin) {
        sql += "WHERE c.userid = '" + userName + "' ";
    }

    sql += "ORDER BY os.orderId ASC";

    String sql2 = 
        "SELECT productId, quantity, price FROM orderproduct " +
        "WHERE orderId = ? ORDER BY productId";

    ResultSet rst = stmt.executeQuery(sql);
    PreparedStatement pstmt = con.prepareStatement(sql2);

    while (rst.next()) {
        int orderId = rst.getInt("orderId");
%>

<!-- ===============================
     ORDER CARD
     =============================== -->
<div class="order-card" style="
    background: #023147;
    padding:25px;
    border-radius:16px;
    margin-bottom:35px;
    box-shadow:0 5px 18px rgba(0,0,0,0.25);
">

    <!-- ORDER SUMMARY TABLE -->
    <table class="table-branded" style="margin-bottom:25px;">
        <tr>
            <th>Order Id</th>
            <th>Order Date</th>
            <th>Customer Id</th>
            <th>Customer Name</th>
            <th>Total Amount</th>
        </tr>

        <tr>
            <td><%= orderId %></td>
            <td><%= rst.getString("orderDate") %></td>
            <td><%= rst.getInt("customerId") %></td>
            <td><%= rst.getString("customerName") %></td>
            <td><%= currFormat.format(rst.getDouble("totalAmount")) %></td>
        </tr>
    </table>

    <!-- PRODUCT HEADER -->
    <div class="product-title" style="
        font-size:22px;
        font-weight:700;
        margin-bottom:12px;
    ">
        Products in Order #<%= orderId %>
    </div>

    <!-- PRODUCT TABLE -->
    <table class="table-branded">
        <tr>
            <th>Product Id</th>
            <th>Quantity</th>
            <th>Price</th>
        </tr>

        <%
            pstmt.setInt(1, orderId);
            ResultSet rst2 = pstmt.executeQuery();
            while (rst2.next()) {
        %>
        <tr>
            <td><%= rst2.getInt("productId") %></td>
            <td><%= rst2.getInt("quantity") %></td>
            <td><%= currFormat.format(rst2.getDouble("price")) %></td>
        </tr>
        <% } rst2.close(); %>

    </table>

</div> <!-- END ORDER CARD -->

<%
    } // end main loop
} catch (SQLException ex) {
%>

<div class="error-box">
    <h3 style="color:var(--princeton);">Error loading orders.</h3>
    <p><%= ex.getMessage() %></p>
</div>

<%
}
%>

</div> <!-- END PAGE WRAP -->

</body>
</html>
