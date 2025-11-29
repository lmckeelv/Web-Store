<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<!DOCTYPE html>
<html>
<head>
<title>Nathan and Laura's Grocery — Order List</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<%@ include file="header.jsp" %>
<!-- Use your deep-blue background -->
<body class="home-body">

<div class="page-wrap">

<h1>Order List</h1>

<%
try { 
    Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver"); 
} catch (ClassNotFoundException e) { 
    out.println("ClassNotFoundException: " + e); 
}

String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
String uid = "sa";
String pw  = "304#sa#pw";

NumberFormat currFormat = NumberFormat.getCurrencyInstance();

Connection con = null;
Statement stmt = null;
PreparedStatement pstmt = null;

try {
    con = DriverManager.getConnection(url, uid, pw);
    stmt = con.createStatement();

    String sql = "SELECT os.orderId, os.orderDate, os.customerId, " +
                 " (c.firstName + ' ' + c.lastName) AS customerName, os.totalAmount " +
                 "FROM ordersummary os JOIN customer c ON os.customerId = c.customerId " +
                 "ORDER BY os.orderId ASC";

    String sql2 = "SELECT productId, quantity, price FROM orderproduct WHERE orderId = ? ORDER BY productId";

    ResultSet rst = stmt.executeQuery(sql);
    pstmt = con.prepareStatement(sql2);

    while (rst.next()) {
        int orderId = rst.getInt("orderId");
%>

<!-- ===============================
     ORDER CARD
     =============================== -->
<div class="order-card" style="
    background:white;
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
        color:var(--deep-blue);
        margin-bottom:10px;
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

</div> <!-- End Order Card -->

<%
    } // End result loop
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
