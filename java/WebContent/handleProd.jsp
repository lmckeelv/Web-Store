<%@ page language="java" import="java.io.*,java.sql.*"%>
<%@ include file="jdbc.jsp" %>

<%
    session = request.getSession(true);

    String mode = request.getParameter("mode");
    String resp = null;

    try {
        if ("edit".equalsIgnoreCase(mode)) {
            resp = editProduct(out, request, session);
        } else if ("delete".equalsIgnoreCase(mode)) {
            resp = deleteProduct(request);
        } else {  
            resp = addProduct(out, request, session);
        }
    } catch(IOException e) {
        System.err.println(e);
    }

    if(resp != null)
		response.sendRedirect("admin.jsp");
	else
		response.sendRedirect("addprod.jsp"); 
%>


<%!
	String addProduct(JspWriter out,HttpServletRequest request, HttpSession session) throws IOException {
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

    String editProduct(JspWriter out, HttpServletRequest request, HttpSession session) throws IOException {

        String id = request.getParameter("id");
        String name = request.getParameter("name");
        String categoryId = request.getParameter("categoryId");
        String productDesc = request.getParameter("productDesc");
        String productPrice = request.getParameter("productPrice");

        if (id == null || name == null || categoryId == null || productDesc == null || productPrice == null)
            return null;

        if (id.isEmpty() || name.isEmpty() || categoryId.isEmpty() || productDesc.isEmpty() || productPrice.isEmpty())
            return null;

        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String sql = "UPDATE product "+ 
                             "SET productName = ?, categoryId = ?, productDesc = ?, productPrice = ? " +
                             "WHERE productId = ?";

                PreparedStatement pstmt = con.prepareStatement(sql);
                pstmt.setString(1, name);
                pstmt.setInt(2, Integer.parseInt(categoryId));
                pstmt.setString(3, productDesc);
                pstmt.setFloat(4, Float.parseFloat(productPrice));
                pstmt.setInt(5, Integer.parseInt(id));

                int rows = pstmt.executeUpdate();

                if (rows > 0)
                    return "success";
                else
                    return null;
            }
        } catch (Exception ex) {
            ex.printStackTrace();
            return null;
        }
    }

    String deleteProduct(HttpServletRequest request) {
        String id = request.getParameter("id");

        if (id == null || id.isEmpty())
            return null;

        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
            String uid = "sa";
            String pw  = "304#sa#pw";

            try (Connection con = DriverManager.getConnection(url, uid, pw)) {

                String sql = "DELETE FROM product WHERE productId = ?";
                PreparedStatement pstmt = con.prepareStatement(sql);

                pstmt.setInt(1, Integer.parseInt(id));

                int rows = pstmt.executeUpdate();
                return (rows > 0) ? "success" : null;
            }

        } catch (Exception ex) {
            ex.printStackTrace();
            return null;
        }
    }
%>