<%@ page language="java" import="java.io.*,java.sql.*"%>
<%@ include file="jdbc.jsp" %>
<%
	String authenticatedUser = null;
	session = request.getSession(true);

	try
	{
		authenticatedUser = validateLogin(out,request,session);
	}
	catch(IOException e)
	{	System.err.println(e); }

	if(authenticatedUser != null)
		response.sendRedirect("index.jsp");		// Successful login
	else
		response.sendRedirect("login.jsp");		// Failed login - redirect back to login page with a message 
%>


<%!
	String validateLogin(JspWriter out,HttpServletRequest request, HttpSession session) throws IOException
	{
		String username = request.getParameter("username");
		String password = request.getParameter("password");
		String retStr = null;

		if(username == null || password == null)
				return null;
		if((username.length() == 0) || (password.length() == 0))
				return null;

		// I felt it would be easier to just do the same as the other files instead of making this pre-existing code work.
		// try 
		// {
		// 	getConnection();
			
		// 	// TODO: Check if userId and password match some customer account. If so, set retStr to be the username.
		// 	retStr = "";			
		// } 
		// catch (SQLException ex) {
		// 	out.println(ex);
		// }
		// finally
		// {
		// 	closeConnection();
		// }	

		try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            String sql = "SELECT userid, password FROM customer WHERE userid = ? AND password = ?";
            
            PreparedStatement pstmt = con.prepareStatement(sql);
            pstmt.setString(1, username);
			pstmt.setString(2, password);


            ResultSet rst = pstmt.executeQuery();
            if (rst.next()) {
                retStr = rst.getString("userid");
            }
        }

    } catch (Exception ex) {
            out.println("<h3 style='color:red;'>Error: " + ex.getMessage() + "</h3>");
            ex.printStackTrace();
    }
		
		if(retStr != null)
		{	session.removeAttribute("loginMessage");
			session.setAttribute("authenticatedUser",username);
		}
		else
			session.setAttribute("loginMessage","Could not connect to the system using that username/password.");

		return retStr;
	}
%>

