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
<title>Nathan and Laura's Grocery Order Processing</title>
</head>
<body>

<%
String custId = request.getParameter("customerId");
@SuppressWarnings({"unchecked"})
HashMap<String, ArrayList<Object>> productList = (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

// Determine if valid customer id was entered
// Determine if there are products in the shopping cart
// If either are not true, display an error message

// Make connection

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

if (custId == null || custId.trim().equals("")) {
    out.println("<h1> Your Customer Id is missing!</h1>");
} else if (productList == null || productList.isEmpty()){
	out.println("<h1> Your shopping cart is empty!</h1>");
} else {

    double total = 0.0;
    String customerName = "";
    String custAddress = "";
    String custCity = "";
    String custState = "";
    String custPostal = "";
    String custCountry = "";

    try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            // Fetch customer info
            PreparedStatement custStmt = con.prepareStatement(
                "SELECT firstName, lastName, address, city, state, postalCode, country FROM customer WHERE customerId=?"
            );
            custStmt.setInt(1, Integer.parseInt(custId));
            ResultSet custRs = custStmt.executeQuery();
            if (custRs.next()) {
                customerName = custRs.getString("firstName") + " " + custRs.getString("lastName");
                custAddress = custRs.getString("address");
                custCity = custRs.getString("city");
                custState = custRs.getString("state");
                custPostal = custRs.getString("postalCode");
                custCountry = custRs.getString("country");
            } else {
                out.println("<h3 style='color:red;'>Error: Customer not found.</h3>");
                return;
            }
            custRs.close();
            custStmt.close();

            // Insert new order
            String insertOrderSQL = "INSERT INTO ordersummary (customerId, orderDate, totalAmount, shiptoAddress, shiptoCity, shiptoState, shiptoPostalCode, shiptoCountry) " +
                                    "VALUES (?, GETDATE(), 0.0, ?, ?, ?, ?, ?)";
            PreparedStatement pstmt = con.prepareStatement(insertOrderSQL, Statement.RETURN_GENERATED_KEYS);
            pstmt.setInt(1, Integer.parseInt(custId));
            pstmt.setString(2, custAddress);
            pstmt.setString(3, custCity);
            pstmt.setString(4, custState);
            pstmt.setString(5, custPostal);
            pstmt.setString(6, custCountry);
            pstmt.executeUpdate();

            ResultSet keys = pstmt.getGeneratedKeys();
            keys.next();
            int orderId = keys.getInt(1);
            keys.close();
            pstmt.close();

            // Insert each item into orderproduct
            String insertItemSQL = "INSERT INTO orderproduct (orderId, productId, quantity, price) VALUES (?, ?, ?, ?)";
            PreparedStatement itemStmt = con.prepareStatement(insertItemSQL);

            Iterator<Map.Entry<String, ArrayList<Object>>> iterator = productList.entrySet().iterator();
            while (iterator.hasNext()) {
                Map.Entry<String, ArrayList<Object>> entry = iterator.next();
                ArrayList<Object> product = entry.getValue();

				int productId = Integer.parseInt(product.get(0).toString());
				String name = product.get(1).toString();
				int qty = (int) Double.parseDouble(product.get(2).toString());
				double price = Double.parseDouble(product.get(3).toString());
				double itemTotal = qty * price;
				total += itemTotal;

				// Insert into orderproduct table
				itemStmt.setInt(1, orderId);
				itemStmt.setInt(2, productId);
				itemStmt.setInt(3, qty);
				itemStmt.setDouble(4, price);
				itemStmt.executeUpdate();
            }
            itemStmt.close();

            // Update total amount
            String updateTotalSQL = "UPDATE ordersummary SET totalAmount=? WHERE orderId=?";
            PreparedStatement updateStmt = con.prepareStatement(updateTotalSQL);
            updateStmt.setDouble(1, total);
            updateStmt.setInt(2, orderId);
            updateStmt.executeUpdate();
            updateStmt.close();

            // Display summary
            NumberFormat curr = NumberFormat.getCurrencyInstance();
            out.println("<h1>Your Order Summary</h1>");
            out.println("<table><tbody>");
            out.println("<tr><th>Product Id</th><th>Product Name</th><th>Quantity</th><th>Price</th><th>Subtotal</th></tr>");

            iterator = productList.entrySet().iterator();
            while (iterator.hasNext()) {
                Map.Entry<String, ArrayList<Object>> entry = iterator.next();
                ArrayList<Object> product = entry.getValue();

              	int productId = Integer.parseInt(product.get(0).toString());
				String name = product.get(1).toString();
				int qty = (int) Double.parseDouble(product.get(2).toString());
				double price = Double.parseDouble(product.get(3).toString());
                double itemTotal = qty * price;

				out.println("<tr><td>" + productId + "</td><td>" + name + "</td><td align='center'>" + qty + "</td><td align='right'>" +
								curr.format(price) + "</td><td align='right'>" + curr.format(itemTotal) + "</td></tr>");
			}

            out.println("<tr><td colspan='4' align='right'><b>Order Total</b></td><td align='right'>" + curr.format(total) + "</td></tr>");
            out.println("</tbody></table>");

            out.println("<h1>Order completed. Will be shipped soon...</h1>");
            out.println("<h1>Your order reference number is: " + orderId + "</h1>");
            out.println("<h1>Shipping to customer: " + custId + " Name: " + customerName + "</h1>");

            // Clear cart
            session.removeAttribute("productList");
        }

    } catch (Exception ex) {
        out.println("<h3 style='color:red;'>Error: " + ex.getMessage() + "</h3>");
        ex.printStackTrace();
    }
}
%>
</body>
</html>
