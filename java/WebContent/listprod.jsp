<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Nathan & Laura's Grocery</title>

    <link rel="stylesheet" href="bootstrap.min.css">
    <link rel="stylesheet" href="css/styles2.css">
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

<!-- MAIN CONTENT -->
<div class="container hero-container">
    <div class="hero-card">

        <h1>Products</h1>
        <p class="lead">Search for the products you want to buy:</p>

        <!-- SEARCH BAR -->
        <form method="get" action="listprod.jsp" class="search-form">
    <input type="text"
           name="productName"
           class="form-control search-input"
           placeholder="Search by product name..."
           value="<%= request.getParameter("productName") != null ? request.getParameter("productName") : "" %>">

    <button class="btn btn-main search-btn" type="submit">Submit</button>

    <button class="btn btn-outline-main search-btn" type="button"
            onclick="window.location='listprod.jsp'">
        Reset
    </button>
</form>


        <%
            String name = request.getParameter("productName");

            try { Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver"); }
            catch (ClassNotFoundException e) { out.println("ClassNotFoundException: " + e); }

            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            NumberFormat currFormat = NumberFormat.getCurrencyInstance();

            try {
                Connection con = DriverManager.getConnection(url, uid, pw);

                String sql = "SELECT productId, productName, productPrice " +
                             "FROM product WHERE productName LIKE ? ORDER BY productId";

                PreparedStatement pstmt = con.prepareStatement(sql);

                name = (name == null) ? "" : name.trim();
                pstmt.setString(1, "%" + name + "%");

                ResultSet rst = pstmt.executeQuery();
        %>

        <!-- RESULTS TITLE -->
        <h2>
            <%= name.isEmpty() ? "All Products" : "Products containing '" + name + "'" %>
        </h2>

        <!-- PRODUCT TABLE -->
        <div class="scroll-box">
            <table class="table table-dark table-hover table-striped">
                <thead>
                <tr>
                    <th>Product</th>
                    <th>Price</th>
                </tr>
                </thead>

                <tbody>
                <%
                    while (rst.next()) {
                        int id = rst.getInt("productId");
                        String prodName = rst.getString("productName");
                        double price = rst.getDouble("productPrice");

                        String link = "addcart.jsp?id=" + id +
                                      "&name=" + URLEncoder.encode(prodName, "UTF-8") +
                                      "&price=" + price;

                        String prodLink = "product.jsp?id=" + id;
                %>

                <tr>
                    <td>
                        <a href="<%= link %>" style="color: var(--amber); font-weight: bold;">
                            Add to Cart
                        </a>
                        &nbsp;•&nbsp;
                        <a href="<%= prodLink %>" style="color: var(--light-text);">
                            <%= prodName %>
                        </a>
                    </td>

                    <td><%= currFormat.format(price) %></td>
                </tr>

                <% } %>
                </tbody>
            </table>
        </div>

        <%
                rst.close();
                pstmt.close();
                con.close();
            } catch (SQLException ex) {
                out.println("<p>Error: " + ex + "</p>");
            }
        %>

    </div>
</div>

</body>
</html>
