<%@ page language="java" import="java.io.*,java.sql.*"%>
<%@ include file="jdbc.jsp" %>

<%
    session = request.getSession(true);

    String resp = null;

	try {
		resp = addProduct(out,request,session);
	}  catch(IOException e) {
        System.err.println(e);
    }

    if(resp != null)
		response.sendRedirect("admin.jsp");
	else
		response.sendRedirect("addprod.jsp"); 
%>


<%!
	String addProduct(JspWriter out,HttpServletRequest request, HttpSession session) throws IOException
	{
		String name = request.getParameter("name");
		String categoryId = request.getParameter("categoryId");
        String productDesc = request.getParameter("productDesc");
        String productPrice = request.getParameter("productPrice");
	
        // Checking validity of data
        if(name == null || categoryId == null || productDesc == null || productPrice == null) { 
            return null;
        }

        if(name.length() == 0 || categoryId.length() == 0 || productDesc.length() == 0 || productPrice.length() == 0) { 
            return null;
        }

		try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String sql = "INSERT INTO product(productName, categoryId, productDesc, productPrice) VALUES (?,?,?,?)";
                
                PreparedStatement pstmt = con.prepareStatement(sql);
                pstmt.setString(1, name);
                pstmt.setInt(2, Integer.parseInt(categoryId));
                pstmt.setString(3, productDesc);
                pstmt.setFloat(4, Float.parseFloat(productPrice));

                int rows = pstmt.executeUpdate();
                
                if (rows > 0) {
                    return "success";
                } else {
                    return null;
                }
            }

        } catch (Exception ex) {
                ex.printStackTrace();
                return null;
        }

	}
%>