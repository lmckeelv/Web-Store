<!DOCTYPE html>
<html>
<head>
<title>Customer Page</title>
</head>
<body>

<%@ include file="auth.jsp"%>
<%@ page import="java.text.NumberFormat" %>
<%@ include file="jdbc.jsp" %>

<%
	String userName = (String) session.getAttribute("authenticatedUser");
%>

<%

try (Connection con = DriverManager.getConnection(url, uid, pw))
{
    String sql = "SELECT * FROM Customer WHERE userid = ?";
    PreparedStatement pstmt = con.prepareStatement(sql);
    pstmt.setString(1, userName);
    ResultSet rst = pstmt.executeQuery();

    if (rst.next())
            {
                out.println("<h2>Customer Profile</h2>");
                out.println("<table border=\"1\">");

                out.println("<tr><td><b>Id</b></td><td>" + rst.getInt(1) + "</td></tr>");
                out.println("<tr><td><b>First Name</b></td><td>" + rst.getString(2) + "</td></tr>");
                out.println("<tr><td><b>Last Name</b></td><td>" + rst.getString(3) + "</td></tr>");
                out.println("<tr><td><b>Email</b></td><td>" + rst.getString(4) + "</td></tr>");
                out.println("<tr><td><b>Phone</b></td><td>" + rst.getString(5) + "</td></tr>");
                out.println("<tr><td><b>Address</b></td><td>" + rst.getString(6) + "</td></tr>");
                out.println("<tr><td><b>City</b></td><td>" + rst.getString(7) + "</td></tr>");
                out.println("<tr><td><b>State</b></td><td>" + rst.getString(8) + "</td></tr>");
                out.println("<tr><td><b>Postal Code</b></td><td>" + rst.getString(9) + "</td></tr>");
                out.println("<tr><td><b>Country</b></td><td>" + rst.getString(10) + "</td></tr>");
                out.println("<tr><td><b>User id</b></td><td>" + rst.getString(11) + "</td></tr>");


                out.println("</table>");
            }
    else
            {
                out.println("<h2>No customer information found for user: " + userName + "</h2>");
            }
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

