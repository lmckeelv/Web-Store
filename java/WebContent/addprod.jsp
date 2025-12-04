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

    String mode = "add";    // default
    String id   = request.getParameter("id");

    String name = "";
    String categoryId = "";
    String productDesc = "";
    String productPrice = "";

    if (id != null) {
        mode = "edit";

        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String sql = "SELECT productName, categoryId, productDesc, productPrice FROM product WHERE productId = ?";
                PreparedStatement pstmt = con.prepareStatement(sql);
                pstmt.setInt(1, Integer.parseInt(id));

                ResultSet rs = pstmt.executeQuery();

                if (rs.next()) {
                    name = rs.getString("productName");
                    categoryId = rs.getString("categoryId");
                    productDesc = rs.getString("productDesc");
                    productPrice = rs.getString("productPrice");
                }
            }
        } catch (Exception ex) {
            out.println("<h3 style='color:red;'>Error loading product: " + ex.getMessage() + "</h3>");
        }
    }
%>

<div class="container hero-container">
    <div class="hero-card" style="max-width: 450px;">

        <% if (mode.equals("edit")) { %>
            <h1>Edit Product</h1>
        <% } else { %>
            <h1>Add Product</h1>
        <% } %>
        <form method="post" action="handleProd.jsp?mode=<%= mode %><% if (mode.equals("edit")) { %>&id=<%= id %><% } %>">

            <div class="form-group">
                <label>Name:</label>
                <input type="text" name="name" class="form-control" required
                       value="<%= name %>">
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Category Id:</label>
                <input type="number" name="categoryId" class="form-control" required
                       value="<%= categoryId %>">
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Product Description:</label>
                <input type="text" name="productDesc" class="form-control" required
                       value="<%= productDesc %>">
            </div>

            <div class="form-group" style="margin-top: 15px;">
                <label>Price:</label>
                <input type="number" name="productPrice" step="0.01" class="form-control" required
                       value="<%= productPrice %>">
            </div>

           <div style="margin-top: 25px;">
                <% if (mode.equals("edit")) { %>
                    <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">Update Product</button>
                <% } else { %>
                    <button type="submit" class="btn btn-main btn-lg" style="width: 100%;">Add Product</button>
                <% } %>
            </div>

        </form>
    </div>
</div>


</body>
</html>