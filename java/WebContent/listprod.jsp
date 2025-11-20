<%@ page import="java.sql.*,java.net.URLEncoder" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<!DOCTYPE html>
<html>
<head>
<title>Nathan and Laura's Grocery</title>
</head>
<body>

<h1>Search for the products you want to buy:</h1>

<form method="get" action="listprod.jsp">
<input type="text" name="productName" size="50">
<input type="submit" value="Submit"><input type="reset" value="Reset"> (Leave blank for all products)
</form>

<% // Get product name to search for
String name = request.getParameter("productName");
		
//Note: Forces loading of SQL Server driver
try
{	// Load driver class
	Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
}
catch (java.lang.ClassNotFoundException e)
{
	out.println("ClassNotFoundException: " +e);
}

// Variable name now contains the search string the user entered
// Use it to build a query and print out the resultset.  Make sure to use PreparedStatement!

// Make the connection

String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
String uid = "sa";
String pw  = "304#sa#pw";

// Useful code for formatting currency values:
// NumberFormat currFormat = NumberFormat.getCurrencyInstance();

NumberFormat currFormat = NumberFormat.getCurrencyInstance();

try {
    Connection con = DriverManager.getConnection(url, uid, pw);

	String sql = "SELECT productId, productName, productPrice " +
	"FROM product WHERE productName LIKE ? ORDER BY productId";
    
	PreparedStatement pstmt = con.prepareStatement(sql);
	
	name = (name == null) ? "" : name.trim();
	pstmt.setString(1, "%" + name + "%");

    ResultSet rst = pstmt.executeQuery();

	if (!name.isEmpty())
        out.println("<h2>Products containing '" + name + "'</h2>");
    else
        out.println("<h2>All Products</h2>");

    out.println("<table border='0'>");
    out.println("<tr><th>Product Name</th><th>Price</th></tr>");

	// Print out the ResultSet
    while (rst.next()) {
        int id = rst.getInt("productId");
        String prodName = rst.getString("productName");
        double price = rst.getDouble("productPrice");

        String link = "addcart.jsp?id=" + id + "&name=" + URLEncoder.encode(prodName, "UTF-8") + "&price=" + price;
        String prodLink = "product.jsp?id=" + id;
					  
		// For each product create a link of the form
		// addcart.jsp?id=productId&name=productName&price=productPrice

        out.println("<tr>");
        out.println("<td><a href='" + link + "'>Add to Cart</a> " + "<a href='" + prodLink + "'>"+ prodName +"</a>" + "</td>");
        out.println("<td>" + currFormat.format(price) + "</td>"); 
		// out.println(currFormat.format(5.0);	
		// Prints $5.00

        out.println("</tr>");
    }
    out.println("</table>");

	// Close connection
    rst.close();
    pstmt.close();
    con.close();
}
catch (SQLException ex) {
    System.out.println(ex);
}
%>

</body>
</html>