<%@ page import="java.util.HashMap" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.sql.*" %>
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

<%
    String userName = (String) session.getAttribute("authenticatedUser");
%>

<!-- ===========================
     NAVBAR (full theme-aligned)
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

        addCartLink = "addcart.jsp?id=" + id +
                      "&name=" + URLEncoder.encode(productName, "UTF-8") +
                      "&price=" + price;
    }

} catch (Exception ex) {
%>
<div class="page-wrap">
    <h3 style="color: var(--princeton);">Error: <%= ex.getMessage() %></h3>
</div>
<%
}
%>

<!-- ===========================
     MAIN PAGE CONTENT
     =========================== -->
<div class="page-wrap card-blue">

    <div class="product-container">

        <!-- LEFT SIDE — IMAGES -->
        <div class="image-panel">
            <div class="image-row">

                <%-- URL IMAGE (shown if valid) --%>
                <% if (imgUrl != null && !imgUrl.trim().equals("")) { %>
                    <img src="<%= imgUrl %>"
                         class="product-img"
                         onerror="this.style.display='none'">
                <% } %>

                <%-- DB IMAGE FALLBACK --%>
                <img src="displayImage.jsp?id=<%= id %>"
                     class="product-img"
                     onerror="this.style.display='none'">

            </div>
        </div>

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

    <div class="review-section" style="margin-top: 40px;">

        <h2>Reviews</h2>

        <%
            try {
                Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
                String rurl = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
                String ruid = "sa";
                String rpw  = "304#sa#pw";

                try (Connection con2 = DriverManager.getConnection(rurl, ruid, rpw)) {
                    String reviewSql =
                        "SELECT r.reviewRating, r.reviewDate, r.reviewComment, " +
                        "       c.firstName, c.lastName " +
                        "FROM review r " +
                        "JOIN customer c ON r.customerId = c.customerId " +
                        "WHERE r.productId = ? " +
                        "ORDER BY r.reviewDate DESC";

                    try (PreparedStatement prs = con2.prepareStatement(reviewSql)) {
                        prs.setInt(1, Integer.parseInt(id));
                        try (ResultSet rrs = prs.executeQuery()) {

                            boolean hasReviews = false;
        %>

        <table class="table-branded">
            <tr>
                <th>Rating</th>
                <th>Reviewer</th>
                <th>Date</th>
                <th>Comment</th>
            </tr>

            <%
                            while (rrs.next()) {
                                hasReviews = true;
            %>
            <tr>
                <td><%= rrs.getInt("reviewRating") %> / 5</td>
                <td><%= rrs.getString("firstName") %> <%= rrs.getString("lastName") %></td>
                <td><%= rrs.getString("reviewDate") %></td>
                <td><%= rrs.getString("reviewComment") %></td>
            </tr>
            <%
                            }  

            %>
        </table>

        <%
                            if (!hasReviews) {
        %>
        <p>No reviews yet. Be the first to review this product.</p>
        <%
                            }

                        }
                    }
                }
            } catch (Exception e) {
        %>
        <p style="color: var(--princeton);">
            Error loading reviews: <%= e.getMessage() %>
        </p>
        <%
            }
        %>

        <hr style="margin: 25px 0;">

        <%
            if (userName == null) {
        %>
            <p>
                You must <a href="login.jsp">log in</a> to leave a review.
            </p>
        <%
            } else {
        %>
            <h3>Leave a Review</h3>

            <form method="post" action="addreview.jsp">
                <input type="hidden" name="productId" value="<%= id %>">

                <div class="form-group">
                    <label>Rating (1–5):</label>
                    <select name="rating">
                        <option value="5">5 - Excellent</option>
                        <option value="4">4 - Very Good</option>
                        <option value="3">3 - Good</option>
                        <option value="2">2 - Fair</option>
                        <option value="1">1 - Poor</option>
                    </select>
                </div>

                <div class="form-group" style="margin-top: 10px;">
                    <label>Comment:</label><br>
                    <textarea name="comment" rows="4" cols="60"></textarea>
                </div>

                <div style="margin-top: 15px;">
                    <button type="submit" class="btn-primary">
                        Submit Review
                    </button>
                </div>
            </form>
        <%
            }
        %>

    </div> 

</div> 

</body>
</html>
