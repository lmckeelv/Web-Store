<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<!DOCTYPE html>
<html>
<head>
<title>Your Shopping Cart</title>

<link rel="stylesheet" href="bootstrap.min.css">
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- NEW: ensures correct deep-blue background -->
<body class="home-body">

<%@ include file="header.jsp" %>

<%
    @SuppressWarnings({"unchecked"})
    HashMap<String, ArrayList<Object>> productList = 
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

    NumberFormat currFormat = NumberFormat.getCurrencyInstance();
%>

<div class="page-wrap">

<%
    if (productList == null || productList.isEmpty()) {
%>

    <h1>Your Shopping Cart</h1>
    <h2 style="color: var(--princeton);">Your cart is empty!</h2>
    <a href="listprod.jsp" class="btn-secondary">Continue Shopping</a>

<%
    } else {
        double total = 0;
%>

    <h1>Your Shopping Cart</h1>

    <!-- Correct table class -->
    <table class="table-branded">
        <tr>
            <th>Product Id</th>
            <th>Product Name</th>
            <th>Quantity</th>
            <th>Price</th>
            <th>Subtotal</th>
        </tr>

        <%
            Iterator<Map.Entry<String, ArrayList<Object>>> it = productList.entrySet().iterator();
            while (it.hasNext()) {
                Map.Entry<String, ArrayList<Object>> entry = it.next();
                ArrayList<Object> product = entry.getValue();

                String productId   = product.get(0).toString();
                String productName = product.get(1).toString();
                double price       = Double.parseDouble(product.get(2).toString());
                int qty            = Integer.parseInt(product.get(3).toString());
                double subtotal    = price * qty;

                total += subtotal;
        %>

        <tr>
            <td><%= productId %></td>
            <td><%= productName %></td>
            <td align="center"><%= qty %></td>
            <td align="right"><%= currFormat.format(price) %></td>
            <td align="right"><%= currFormat.format(subtotal) %></td>
        </tr>

        <% } %>

        <tr class="table-total-row">
            <td colspan="4" align="right"><strong>Order Total</strong></td>
            <td align="right"><%= currFormat.format(total) %></td>
        </tr>

    </table>

	<div class="mt-3">
		<a href="checkout.jsp" class="btn-primary">Check Out</a>
		<a href="listprod.jsp" class="btn-secondary">Continue Shopping</a>
	</div>


<%
    }
%>

</div>

</body>
</html>
