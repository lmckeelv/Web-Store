<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<%
    String userName = (String) session.getAttribute("authenticatedUser");

    String name = request.getParameter("productName");
    String selectedCategory = request.getParameter("categoryId");

    try { 
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
    } 
    catch (ClassNotFoundException e) {
        out.println("ClassNotFoundException: " + e);
    }

    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Nathan & Laura's Grocery</title>

    <link rel="stylesheet" href="bootstrap.min.css">
    <link rel="stylesheet" href="css/styles.css">

    <style>
        .category-select {
            height: 38px;         
            padding: 6px 10px;
            font-size: 14px;
            border-radius: 6px;
            max-width: 220px;    
            margin-top: 10px;
        }
    </style>
</head>

<body class="home-body">

<%@ include file="navbar.jsp" %>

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
                   value="<%= name != null ? name : "" %>">

            <select name="categoryId" class="category-select form-control">
                <option value="">All categories</option>

                <%
                    try (Connection catCon = DriverManager.getConnection(url, uid, pw);
                         PreparedStatement catStmt = catCon.prepareStatement(
                             "SELECT categoryId, categoryName FROM category ORDER BY categoryName");
                         ResultSet catRs = catStmt.executeQuery()) {

                        while (catRs.next()) {
                            int cid = catRs.getInt("categoryId");
                            String cname = catRs.getString("categoryName");
                            String sel = (selectedCategory != null &&
                                          selectedCategory.equals(String.valueOf(cid)))
                                          ? "selected" : "";
                %>
                    <option value="<%= cid %>" <%= sel %>><%= cname %></option>
                <%
                        }
                    } catch (SQLException e) {
                        out.println(e.getMessage());
                    }
                %>
            </select>

            <button class="btn btn-main search-btn" type="submit">Submit</button>

            <button class="btn btn-outline-main search-btn" type="button"
                    onclick="window.location='listprod.jsp'">
                Reset
            </button>
        </form>

        <%
            NumberFormat currFormat = NumberFormat.getCurrencyInstance();

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String sql = "SELECT productId, productName, productPrice FROM product WHERE productName LIKE ? ";

                boolean filterByCategory = selectedCategory != null && !selectedCategory.trim().isEmpty();

                if (filterByCategory) {
                    sql += "AND categoryId = ? ";
                }

                sql += "ORDER BY productId";

                PreparedStatement pstmt = con.prepareStatement(sql);

                name = (name == null) ? "" : name.trim();
                pstmt.setString(1, "%" + name + "%");

                if (filterByCategory) {
                    pstmt.setInt(2, Integer.parseInt(selectedCategory));
                }

                ResultSet rst = pstmt.executeQuery();
        %>

        <!-- RESULTS TITLE -->
        <h2>
            <%
                if (filterByCategory) {
                    out.print("Products in selected category");
                } else if (name.isEmpty()) {
                    out.print("All Products");
                } else {
                    out.print("Products containing '" + name + "'");
                }
            %>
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

                        String cartLink = "addcart.jsp?id=" + id +
                                          "&name=" + URLEncoder.encode(prodName, "UTF-8") +
                                          "&price=" + price;

                        String prodLink = "product.jsp?id=" + id;
                %>

                <tr>
                    <!-- IMAGE COLUMN -->
                    <td style="width: 160px;">
                        <div class="image-panel">
                            <div class="image-row">

                                <% 
                                    // Try to get URL image if you store it in DB — adjust column name if needed
                                    String imgUrl = null;
                                    try {
                                        // Example query: SELECT imageUrl FROM product WHERE productId = ?
                                        PreparedStatement imgStmt = con.prepareStatement(
                                            "SELECT imageUrl FROM product WHERE productId = ?");
                                        imgStmt.setInt(1, id);
                                        ResultSet imgRs = imgStmt.executeQuery();
                                        if (imgRs.next()) {
                                            imgUrl = imgRs.getString("imageUrl");
                                        }
                                        imgRs.close();
                                        imgStmt.close();
                                    } catch (Exception e) {
                                        // ignore errors, fallback will handle it
                                    }
                                %>

                                <!-- URL IMAGE (shown if valid) -->
                                <% if (imgUrl != null && !imgUrl.trim().equals("")) { %>
                                    <img src="<%= imgUrl %>"
                                        class="product-img"
                                        onerror="this.style.display='none'">
                                <% } %>

                                <!-- DB IMAGE FALLBACK -->
                                <img src="displayImage.jsp?id=<%= id %>"
                                    class="product-img"
                                    onerror="this.style.display='none'">

                            </div>
                        </div>
                    </td>

                    <!-- PRODUCT NAME + ADD TO CART -->
                    <td>
                        <a href="<%= cartLink %>" style="color: var(--amber); font-weight: bold;">
                            Add to Cart
                        </a>
                        &nbsp;•&nbsp;
                        <a href="<%= prodLink %>" style="color: var(--light-text);">
                            <%= prodName %>
                        </a>
                    </td>

                    <!-- PRICE -->
                    <td><%= currFormat.format(price) %></td>
                </tr>


                <% } %>
                </tbody>
            </table>
        </div>

        <%
                rst.close();
                pstmt.close();
            } catch (SQLException ex) {
                out.println("<p>Error: " + ex + "</p>");
            }
        %>

    </div>
</div>

</body>
</html>
