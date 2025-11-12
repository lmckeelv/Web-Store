<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<!DOCTYPE html>
<html>
<head>
<title>Nathan Worth Grocery Order Processing</title>
</head>
<body>

<% 
// Get customer id
String custId = request.getParameter("customerId");
@SuppressWarnings({"unchecked"})
HashMap<String, ArrayList<Object>> productList = (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

// Determine if valid customer id was entered
// Determine if there are products in the shopping cart
// If either are not true, display an error message

if (custId == null || custId.trim().equals("") || productList == null || productList.isEmpty()) {
    out.println("<h3 style='color:red;'>Error: Missing customer ID or shopping cart is empty.</h3>");
    out.println("<a href='showcart.jsp'>Return to Cart</a>");
} else { 
	try 
	{	// Load driver class
		Class.forName("com.mysql.cj.jdbc.Driver");
	}
	catch (java.lang.ClassNotFoundException e) {
		System.err.println("ClassNotFoundException: " +e);	
	}

	// Connection Information
	String url = "jdbc:mysql://cosc304_mysql/workson";
	String uid = "testuser";
	String pw = "304testpw";

	// Get parameters from request
	String empName = request.getParameter("empname");
	String projName = request.getParameter("projname");
	
	// Make connection
	try (Connection con = DriverManager.getConnection(url, uid, pw);)
	{			
		String sql = "INSERT INTO Orders (CustomerId, OrderDate, TotalAmount) VALUES (?, NOW(), 0.0)";

		// Execute Insert statement
		PreparedStatement pstmt = con.prepareStatement(sql);

		Iterator<Map.Entry<String, ArrayList<Object>>> iterator = productList.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, ArrayList<Object>> entry = iterator.next();
            ArrayList<Object> product = entry.getValue();
            String productId = (String) product.get(0);
            String name = (String) product.get(1);
            int qty = (Integer) product.get(2);
            double price = (Double) product.get(3);

            double itemTotal = qty * price;
            total += itemTotal;

            pstmt.setInt(1, orderId);
            pstmt.setString(2, productId);
            pstmt.setInt(3, qty);
            pstmt.setDouble(4, price);
            pstmt.executeUpdate();
        }
		pstmt.executeUpdate();

		// --- Update order total ---
        String updateTotalSQL = "UPDATE Orders SET TotalAmount=? WHERE OrderId=?";
        pstmt = con.prepareStatement(updateTotalSQL);
        pstmt.setDouble(1, total);
        pstmt.setInt(2, orderId);
        pstmt.executeUpdate();

	} catch (SQLException ex) {
		out.println(ex);
	} 
}



// Save order information to database

	/*
	// Use retrieval of auto-generated keys.
	PreparedStatement pstmt = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);			
	ResultSet keys = pstmt.getGeneratedKeys();
	keys.next();
	int orderId = keys.getInt(1);
	*/

// Insert each item into OrderProduct table using OrderId from previous INSERT

// Update total amount for order record

// Here is the code to traverse through a HashMap
// Each entry in the HashMap is an ArrayList with item 0-id, 1-name, 2-quantity, 3-price

/*
	Iterator<Map.Entry<String, ArrayList<Object>>> iterator = productList.entrySet().iterator();
	while (iterator.hasNext())
	{ 
		Map.Entry<String, ArrayList<Object>> entry = iterator.next();
		ArrayList<Object> product = (ArrayList<Object>) entry.getValue();
		String productId = (String) product.get(0);
        String price = (String) product.get(2);
		double pr = Double.parseDouble(price);
		int qty = ( (Integer)product.get(3)).intValue();
            ...
	}
*/

// Print out order summary

// Clear cart if order placed successfully
%>
</BODY>
</HTML>

