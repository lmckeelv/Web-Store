<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<%@ include file="auth.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Order Confirmation</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<%@ include file="navbar.jsp" %>

<%
String userName = (String) session.getAttribute("authenticatedUser");
@SuppressWarnings("unchecked")
HashMap<String, ArrayList<Object>> productList = 
    (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");
%>

<div class="page-wrap card-blue">

<%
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
int customerId = -1;
int orderId = -1;

try {
    Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";

    try (Connection con = DriverManager.getConnection(url, uid, pw)) {

        // ===============================
        // FETCH CUSTOMER INFO BY userid
        // ===============================
        PreparedStatement custStmt = con.prepareStatement(
            "SELECT customerId, firstName, lastName, address, city, state, postalCode, country " +
            "FROM customer WHERE userid=?"
        );
        custStmt.setString(1, userName);
        ResultSet crs = custStmt.executeQuery();

        if (!crs.next()) {
%>
            <h1 style="color: var(--princeton);">Customer Not Found</h1>
<%
            return;
        }

        customerId = crs.getInt("customerId");
        customerName = crs.getString("firstName") + " " + crs.getString("lastName");
        custAddress = crs.getString("address");
        custCity    = crs.getString("city");
        custState   = crs.getString("state");
        custPostal  = crs.getString("postalCode");
        custCountry = crs.getString("country");

        crs.close();
        custStmt.close();

        // ===============================
        // REUSE EXISTING CART ORDER OR CREATE NEW
        // ===============================
        Integer cartOrderId = (Integer) session.getAttribute("cartOrderId");

        if (cartOrderId != null) {
            orderId = cartOrderId.intValue();
        } else {
            String insertOrderSQL =
                "INSERT INTO ordersummary (customerId, orderDate, totalAmount, " +
                "shiptoAddress, shiptoCity, shiptoState, shiptoPostalCode, shiptoCountry) " +
                "VALUES (?, GETDATE(), 0.0, ?, ?, ?, ?, ?)";

            PreparedStatement orderStmt = con.prepareStatement(insertOrderSQL, Statement.RETURN_GENERATED_KEYS);

            orderStmt.setInt(1, customerId);
            orderStmt.setString(2, custAddress);
            orderStmt.setString(3, custCity);
            orderStmt.setString(4, custState);
            orderStmt.setString(5, custPostal);
            orderStmt.setString(6, custCountry);
            orderStmt.executeUpdate();

            ResultSet keys = orderStmt.getGeneratedKeys();
            keys.next();
            orderId = keys.getInt(1);

            keys.close();
            orderStmt.close();
        }

        // ===============================
        // INSERT ORDER PRODUCTS
        // ===============================
        String insertItemSQL =
            "INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
        PreparedStatement itemStmt = con.prepareStatement(insertItemSQL);

        Iterator<Map.Entry<String, ArrayList<Object>>> iter = productList.entrySet().iterator();
        while (iter.hasNext()) {
            ArrayList<Object> product = iter.next().getValue();

            int productId   = Integer.parseInt(product.get(0).toString());
            String name     = product.get(1).toString();
            double priceItem    = Double.parseDouble(product.get(2).toString());
            int qty         = Integer.parseInt(product.get(3).toString());

            double itemTotal = priceItem * qty;
            total += itemTotal;

            itemStmt.setInt(1, orderId);
            itemStmt.setInt(2, productId);
            itemStmt.setInt(3, qty);
            itemStmt.setDouble(4, priceItem);
            itemStmt.executeUpdate();
        }

        itemStmt.close();

        // ===============================
        // UPDATE TOTAL
        // ===============================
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
        double priceItem    = Double.parseDouble(product.get(2).toString());
        int qty         = Integer.parseInt(product.get(3).toString());
        double itemTotal = qty * priceItem;
%>

    <tr>
        <td><%= productId %></td>
        <td><%= name %></td>
        <td align="center"><%= qty %></td>
        <td align="right"><%= curr.format(priceItem) %></td>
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
        try (PreparedStatement clearCart = con.prepareStatement(
                 "DELETE FROM incart WHERE orderId = ?")) {
            clearCart.setInt(1, orderId);
            clearCart.executeUpdate();
        }

        session.removeAttribute("productList");
        session.removeAttribute("cartOrderId");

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
