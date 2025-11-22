<%@ page import="java.util.HashMap" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>
<%@ include file="jdbc.jsp" %>

<html>
<head>
<title>Nathan And Laura's Grocery - Product Information</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
</head>
<body>

<%@ include file="header.jsp" %>

<%
// Get product name to search for
// TODO: Retrieve and display info for the product
// String productId = request.getParameter("id");

// Get product information
String id = request.getParameter("id");
String productName = "";
Double price = 0.0;
String imgUrl = "";

String addCartLink = "";
String continueLink = "listprod.jsp";

// TODO: If there is a productImageURL, display using IMG tag
		
// TODO: Retrieve any image stored directly in database. Note: Call displayImage.jsp with product id as parameter.
		
// TODO: Add links to Add to Cart and Continue Shopping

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
                price = rst.getDouble("productPrice");
                imgUrl = rst.getString("productImageURL");
            } else {
                out.println("<h3 style='color:red;'>Error: Product not found.</h3>");
                return;
            }

            addCartLink = "addcart.jsp?id=" + id + "&name=" + URLEncoder.encode(productName, "UTF-8") + "&price=" + price;
        }

    } catch (Exception ex) {
            out.println("<h3 style='color:red;'>Error: " + ex.getMessage() + "</h3>");
            ex.printStackTrace();
    }

    // Print product Name 
    out.println("<h2>"+ productName + "</h2>");

    // Print image from URL
    if(imgUrl != null && !imgUrl.equals("")) { 
        out.println("<img src='"+ imgUrl +"' style='max-width:300px;'>");
    }

    //Images grabbed from DB using Id
    out.println("<img src='displayImage.jsp?id=" + id + "' style='max-width:300px;'>");

    NumberFormat curr = NumberFormat.getCurrencyInstance();
    //Table for Id and Price
    out.println("<table>");
    out.println("<tr><th>Id</th><td>" + id + "</td></tr>");
    out.println("<tr><th>Price</th><td>" + curr.format(price) + "</td></tr>");
    out.println("</table>");

    // Links
    out.println("<h3><td><a href='" + addCartLink + "'>Add to Cart</a><h3>");
    out.println("<h3><td><a href='" + continueLink + "'>Continue Shopping</a><h3>");

%>

</body>
</html>

