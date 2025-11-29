<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<!DOCTYPE html>
<html>
<head>
<title>Order Confirmation</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>

<!-- ===========================
     NAVBAR (full themed header)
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
String custId = request.getParameter("customerId");
@SuppressWarnings("unchecked")
HashMap<String, ArrayList<Object>> productList = 
    (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");
%>

<div class="page-wrap card-blue">

<%
if (custId == null || custId.trim().equals("")) {
%>
    <h1 style="color: var(--princeton);">Customer ID Missing</h1>
    <p>Please go back and enter a valid customer ID.</p>
    <a href="checkout.jsp" class="btn-secondary">Return to Checkout</a>
<%
    return;
}

if (productList == null || productList.isEmpty()) {
%>
    <h1 style="color: var(--princeton);">Your Cart Is Empty</h1>
    <a href="listprod.jsp" class="btn-secondary">Continue Shopping</a>
<%
    return;
}

double total = 0.0;
String customerName = "";
String custAddress = "";
String custCity = "";
String custState = "";
String custPostal = "";
String custCountry = "";

try {
    Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";

    try (Connection con = DriverManager.getConnection(url, uid, pw)) {

        /* ===============================
           FETCH CUSTOMER INFO
           =============================== */
        PreparedStatement custStmt = con.prepareStatement(
            "SELECT firstName, lastName, address, city, state, postalCode, country FROM customer WHERE customerId=?"
        );
        custStmt.setInt(1, Integer.parseInt(custId));
        ResultSet crs = custStmt.executeQuery();

        if (!crs.next()) {
%>
            <h1 style="color: var(--princeton);">Customer Not Found</h1>
<%
            return;
        }

        customerName = crs.getString("firstName") + " " + crs.getString("lastName");
        custAddress = crs.getString("address");
        custCity    = crs.getString("city");
        custState   = crs.getString("state");
        custPostal  = crs.getString("postalCode");
        custCountry = crs.getString("country");

        crs.close();
        custStmt.close();

        /* ===============================
           INSERT ORDER SUMMARY
           =============================== */
        String insertOrderSQL =
            "INSERT INTO ordersummary (customerId, orderDate, totalAmount, shiptoAddress, shiptoCity, shiptoState, shiptoPostalCode, shiptoCountry) " +
            "VALUES (?, GETDATE(), 0.0, ?, ?, ?, ?, ?)";

        PreparedStatement orderStmt = con.prepareStatement(insertOrderSQL, Statement.RETURN_GENERATED_KEYS);

        orderStmt.setInt(1, Integer.parseInt(custId));
        orderStmt.setString(2, custAddress);
        orderStmt.setString(3, custCity);
        orderStmt.setString(4, custState);
        orderStmt.setString(5, custPostal);
        orderStmt.setString(6, custCountry);
        orderStmt.executeUpdate();

        ResultSet keys = orderStmt.getGeneratedKeys();
        keys.next();
        int orderId = keys.getInt(1);

        keys.close();
        orderStmt.close();

        /* ===============================
           INSERT ORDER PRODUCTS
           =============================== */
        String insertItemSQL =
            "INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
        PreparedStatement itemStmt = con.prepareStatement(insertItemSQL);

        Iterator<Map.Entry<String, ArrayList<Object>>> iter = productList.entrySet().iterator();
        while (iter.hasNext()) {
            ArrayList<Object> product = iter.next().getValue();

            int productId   = Integer.parseInt(product.get(0).toString());
            String name     = product.get(1).toString();
            double price    = Double.parseDouble(product.get(2).toString());
            int qty         = Integer.parseInt(product.get(3).toString());

            double itemTotal = price * qty;
            total += itemTotal;

            itemStmt.setInt(1, orderId);
            itemStmt.setInt(2, productId);
            itemStmt.setInt(3, qty);
            itemStmt.setDouble(4, price);
            itemStmt.executeUpdate();
        }

        itemStmt.close();

        /* ===============================
           UPDATE TOTAL
           =============================== */
        PreparedStatement totalStmt = con.prepareStatement(
            "UPDATE ordersummary SET totalAmount=? WHERE orderId=?"
        );
        totalStmt.setDouble(1, total);
        totalStmt.setInt(2, orderId);
        totalStmt.executeUpdate();
        totalStmt.close();
%>

<!-- =============================================
     CONFIRMATION UI
     ============================================= -->

<h1>Order Confirmation</h1>
<p class="summary-heading">Thank you for your order!</p>

<div class="reference-box">
    Order Reference #: <%= orderId %>
</div>

<h2>Order Items</h2>

<table class="table-branded">
    <tr>
        <th>Product Id</th>
        <th>Product Name</th>
        <th>Qty</th>
        <th>Price</th>
        <th>Subtotal</th>
    </tr>

<%
    NumberFormat curr = NumberFormat.getCurrencyInstance();
    iter = productList.entrySet().iterator();

    while (iter.hasNext()) {
        ArrayList<Object> product = iter.next().getValue();

        int productId   = Integer.parseInt(product.get(0).toString());
        String name     = product.get(1).toString();
        double price    = Double.parseDouble(product.get(2).toString());
        int qty         = Integer.parseInt(product.get(3).toString());
        double itemTotal = qty * price;
%>

    <tr>
        <td><%= productId %></td>
        <td><%= name %></td>
        <td align="center"><%= qty %></td>
        <td align="right"><%= curr.format(price) %></td>
        <td align="right"><%= curr.format(itemTotal) %></td>
    </tr>

<% } %>

    <tr class="table-total-row">
        <td colspan="4" align="right"><strong>Order Total</strong></td>
        <td align="right"><%= curr.format(total) %></td>
    </tr>
</table>

<h2>Shipping To</h2>
<div class="customer-box">
    <strong><%= customerName %></strong><br>
    <%= custAddress %><br>
    <%= custCity %>, <%= custState %> <%= custPostal %><br>
    <%= custCountry %>
</div>

<a href="listprod.jsp" class="btn-secondary">Continue Shopping</a>

<%
        session.removeAttribute("productList");

    }
} catch (Exception ex) {
%>

<h1 style="color: var(--princeton);">Error Processing Order</h1>
<p><%= ex.getMessage() %></p>

<%
}
%>

</div>
</body>
</html>
