<%@ page import="java.text.NumberFormat" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Administrator Page</title>
</head>
<body>

<%
// TODO: Include files auth.jsp and jdbc.jsp

//Checking User State
if (session.getAttribute("authenticatedUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<%

// TODO: Write SQL query that prints out total order amount by day

try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            String sql = "SELECT CAST(orderDate AS DATE) as orderDate, SUM(totalAmount) as totalOrderAmount FROM ordersummary GROUP BY CAST(orderDate AS DATE) ORDER BY CAST(orderDate AS DATE) ASC";

            PreparedStatement pstmt = con.prepareStatement(sql);

            ResultSet rst = pstmt.executeQuery();

            // Print Table and Header
            out.println("<h2>Administrator Sales Report By Day</h2>");
            out.println("<table border='1' cellpadding='5'>");
            out.println("<tr><th>Date</th><th>Total Amount</th></tr>");
            
            NumberFormat curr = NumberFormat.getCurrencyInstance();
            while (rst.next()) {
                String date = rst.getString("orderDate");
                double total = rst.getDouble("totalOrderAmount");

                out.println("<tr>");
                out.println("<td>" + date + "</td>");
                out.println("<td>" + curr.format(total) + "</td>");
                out.println("</tr>");
            }

            out.println("</table>");
        }

    } catch (Exception ex) {
            out.println("<h3 style='color:red;'>Error: " + ex.getMessage() + "</h3>");
            ex.printStackTrace();
    }


%>

</body>
</html>

