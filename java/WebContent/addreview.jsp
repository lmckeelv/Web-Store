<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>

<%
    String userName = (String) session.getAttribute("authenticatedUser");

    String productIdStr = request.getParameter("productId");
    String ratingStr    = request.getParameter("rating");
    String comment      = request.getParameter("comment");

    String message = null;

    if (productIdStr == null || ratingStr == null || comment == null ||
        productIdStr.trim().isEmpty() || ratingStr.trim().isEmpty() ||
        comment.trim().isEmpty()) {

        message = "All fields are required.";

    } else {
        try {
            int productId = Integer.parseInt(productIdStr.trim());
            int rating    = Integer.parseInt(ratingStr.trim());

            if (rating < 1 || rating > 5) {
                message = "Rating must be between 1 and 5.";
            } else {

                getConnection();

                int customerId = -1;
                String findSql = "SELECT customerId FROM customer WHERE userid = ?";

                try (PreparedStatement find = con.prepareStatement(findSql)) {
                    find.setString(1, userName);
                    try (ResultSet rs = find.executeQuery()) {
                        if (rs.next()) {
                            customerId = rs.getInt("customerId");
                        }
                    }
                }

                if (customerId == -1) {
                    message = "Could not find your customer record.";
                } else {

                    String purchaseSql =
                        "SELECT COUNT(*) " +
                        "FROM ordersummary os " +
                        "JOIN orderproduct op ON os.orderId = op.orderId " +
                        "WHERE os.customerId = ? AND op.productId = ?";

                    boolean hasPurchased = false;
                    try (PreparedStatement ps = con.prepareStatement(purchaseSql)) {
                        ps.setInt(1, customerId);
                        ps.setInt(2, productId);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (rs.next() && rs.getInt(1) > 0) {
                                hasPurchased = true;
                            }
                        }
                    }

                    if (!hasPurchased) {
                        message = "You can only review products you have purchased.";
                    } else {

                        String checkSql =
                            "SELECT COUNT(*) FROM review " +
                            "WHERE customerId = ? AND productId = ?";

                        boolean alreadyReviewed = false;
                        try (PreparedStatement cs = con.prepareStatement(checkSql)) {
                            cs.setInt(1, customerId);
                            cs.setInt(2, productId);
                            try (ResultSet rs = cs.executeQuery()) {
                                if (rs.next() && rs.getInt(1) > 0) {
                                    alreadyReviewed = true;
                                }
                            }
                        }

                        if (alreadyReviewed) {
                            message = "You have already submitted a review for this product.";
                        } else {
                            String insertSql =
                                "INSERT INTO review (reviewRating, reviewDate, customerId, productId, reviewComment) " +
                                "VALUES (?, GETDATE(), ?, ?, ?)";

                            try (PreparedStatement ins = con.prepareStatement(insertSql)) {
                                ins.setInt(1, rating);
                                ins.setInt(2, customerId);
                                ins.setInt(3, productId);
                                ins.setString(4, comment);
                                ins.executeUpdate();
                            }

                            closeConnection();

                            response.sendRedirect("product.jsp?id=" + productId);
                            return;
                        }
                    }
                }

                closeConnection();
            }

        } catch (NumberFormatException e) {
            message = "Invalid number format for rating or product.";
        } catch (SQLException e) {
            message = "Database error: " + e.getMessage();
            closeConnection();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Submit Review</title>
    <link rel="stylesheet" href="css/styles.css">
</head>
<body class="home-body">
<div class="page-wrap card-blue">
    <h2>Review Submission</h2>

    <p style="color: var(--princeton); font-weight: bold;">
        <%= message %>
    </p>

    <p>
        <a href="javascript:history.back()">Go Back</a>
    </p>
</div>
</body>
</html>
