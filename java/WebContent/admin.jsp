<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Administrator Sales Report</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">
    
<%@ include file="navbar.jsp" %>

<!-- ===========================
     MAIN PAGE CONTENT
     =========================== -->
<div class="page-wrap card-blue">

<%
    // Authentication check
    if (session.getAttribute("authenticatedUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    NumberFormat curr = NumberFormat.getCurrencyInstance();

    try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            String sql = 
                "SELECT CAST(orderDate AS DATE) AS orderDate, " +
                "SUM(totalAmount) AS totalOrderAmount " +
                "FROM ordersummary " +
                "GROUP BY CAST(orderDate AS DATE) " +
                "ORDER BY CAST(orderDate AS DATE) ASC";

            PreparedStatement pstmt = con.prepareStatement(sql);
            ResultSet rst = pstmt.executeQuery();
%>

    <h1>Administrator Sales Report</h1>
    <p class="summary-heading">Total Sales Amount by Day</p>

    <!-- Branded table -->
    <table class="table-branded">
        <tr>
            <th>Date</th>
            <th>Total Amount</th>
        </tr>

        <%
            while (rst.next()) {
                String date = rst.getString("orderDate");
                double totalAmt = rst.getDouble("totalOrderAmount");
        %>

        <tr>
            <td><%= date %></td>
            <td><%= curr.format(totalAmt) %></td>
        </tr>

        <% } %>

    </table>

    <div class="button-row" style="margin-top: 25px;">
        <a href="index.jsp" class="btn-secondary">Back to Home</a>
    </div>

<%
        }
    } catch (Exception ex) {
%>

    <h3 style="color: var(--princeton);">Error: <%= ex.getMessage() %></h3>

<%
        ex.printStackTrace();
    }
%>

</div>

</body>
</html>
