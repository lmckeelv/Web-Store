<%@ page import="java.util.HashMap" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Product Details</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<%@ include file="header.jsp" %>

<%
String id = request.getParameter("id");
String productName = "";
double price = 0.0;
String imgUrl = "";

String addCartLink = "";
String continueLink = "listprod.jsp";

try {
    Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";

    try (Connection con = DriverManager.getConnection(url, uid, pw)) {

        String sql = "SELECT productName, productPrice, productImageURL FROM product WHERE productId = ?";
        PreparedStatement pstmt = con.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(id));

        ResultSet rst = pstmt.executeQuery();
        if (rst.next()) {
            productName = rst.getString("productName");
            price       = rst.getDouble("productPrice");
            imgUrl      = rst.getString("productImageURL");
        } else {
%>
<div class="page-wrap">
    <h3 style="color: var(--amber);">Error: Product not found.</h3>
</div>
<%
            return;
        }

        addCartLink = "addcart.jsp?id=" + id + "&name=" +
                      URLEncoder.encode(productName, "UTF-8") + "&price=" + price;
    }

} catch (Exception ex) {
%>
<div class="page-wrap">
    <h3 style="color: var(--princeton);">Error: <%= ex.getMessage() %></h3>
</div>
<%
}
%>


<div class="page-wrap">

    <div class="product-container">

        <!-- LEFT: IMAGES (Side-by-side) -->
        <div class="image-panel">

            <div class="image-row">

                <%-- URL Image (shown if valid) --%>
                <% if (imgUrl != null && !imgUrl.trim().equals("")) { %>
                    <img src="<%= imgUrl %>"
                         class="product-img"
                         onerror="this.style.display='none'">
                <% } %>

                <%-- DB Image (shown unless broken) --%>
                <img src="displayImage.jsp?id=<%= id %>"
                     class="product-img"
                     onerror="this.style.display='none'">

            </div>

        </div>

        <!-- RIGHT: DETAILS -->
        <div class="details-panel">

            <div>
                <div class="product-title"><%= productName %></div>
                <div class="product-id">Product ID: <%= id %></div>

                <div class="price-tag">
                    <%= NumberFormat.getCurrencyInstance().format(price) %>
                </div>
            </div>

            <div class="mt-3">
                <a href="<%= addCartLink %>" class="btn-primary">Add to Cart</a>
                <a href="<%= continueLink %>" class="btn-secondary">Continue Shopping</a>
            </div>

        </div>

    </div>
</div>

</body>
</html>
