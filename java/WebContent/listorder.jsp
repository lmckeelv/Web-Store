<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<!DOCTYPE html>
<html>
<head>
<title>Nathan and Laura's Grocery Order List</title>
</head>
<body>

<h1>Order List</h1>

<%
//Note: Forces loading of SQL Server driver
try
{	// Load driver class
	Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
}
catch (java.lang.ClassNotFoundException e)
{
	out.println("ClassNotFoundException: " +e);
}

// Useful code for formatting currency values:
// NumberFormat currFormat = NumberFormat.getCurrencyInstance();
// out.println(currFormat.format(5.0);  // Prints $5.00

// Make connection

String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";		
		String uid = "sa";
		String pw = "304#sa#pw";
			
		try (Connection con = DriverManager.getConnection(url, uid, pw);
	          Statement stmt = con.createStatement();) 
	    {
			// Write query to retrieve all order summary records
			String sql = "SELECT os.orderId, os.orderDate, os.customerId," +
			" (c.firstName + ' ' + c.lastName) AS customerName, os.totalAmount" +
			" FROM ordersummary os JOIN customer c ON os.customerId = c.customerId" +
			" Order BY os.orderId ASC";

			String sql2 = "SELECT productId, quantity, price " +
			"FROM orderproduct " +
			"WHERE orderId = ? " +
			"ORDER BY productId";

			// For each order in the ResultSet
				// Print out the order summary information
				// Write a query to retrieve the products in the order
				//   - Use a PreparedStatement as will repeat this query many times
				// For each product in the order
				// Write out product information 

			ResultSet rst = stmt.executeQuery(sql);
         	PreparedStatement pstmt = con.prepareStatement(sql2);

			out.println("<table border='1'>");
			out.println("<tr><th>Order Id</th><th>Order Date</th><th>Customer Id</th><th>Customer Name</th><th>Total Amount</th></tr>");

			NumberFormat currFormat = NumberFormat.getCurrencyInstance();

			while (rst.next())
			{
				int orderId = rst.getInt("orderId");
				out.println("<tr>");
				out.println("<td>" + orderId + "</td>");
				out.println("<td>" + rst.getString("orderDate") + "</td>");
				out.println("<td>" + rst.getInt("customerId") + "</td>");
				out.println("<td>" + rst.getString("customerName") + "</td>");
				out.println("<td>" + currFormat.format(rst.getDouble("totalAmount")) + "</td>");
				out.println("</tr>");

				// Retrieve product items for that order
				pstmt.setInt(1, orderId);
				try (ResultSet rst2 = pstmt.executeQuery()) {
					out.println("<tr align='right'><td colspan='4'>");
					out.println("<table border='1'>");
					out.println("<tr><th>Product Id</th><th>Quantity</th><th>Price</th></tr>");

					while (rst2.next()) {
						out.println("<tr>");
						out.println("<td>" + rst2.getInt("productId") + "</td>");
						out.println("<td>" + rst2.getInt("quantity") + "</td>");
						out.println("<td>" + currFormat.format(rst2.getDouble("price")) + "</td>");
						out.println("</tr>");
					}

					out.println("</table>");
					out.println("</td></tr>");
				}
			}

			out.println("</table>");
		}
		catch (SQLException ex)
		{
			System.err.println("SQLException: " + ex);
		}

// Close connection
%>

</body>
</html>

