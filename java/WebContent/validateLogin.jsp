<%@ page language="java" import="java.io.*,java.sql.*,java.util.*"%>
<%@ include file="jdbc.jsp" %>
<%
    String authenticatedUser = null;
    session = request.getSession(true);

    try
    {
        authenticatedUser = validateLogin(out,request,session);
    }
    catch(IOException e)
    {   System.err.println(e); }

    if(authenticatedUser != null)
        response.sendRedirect("index.jsp");        // Successful login
    else
        response.sendRedirect("login.jsp");        // Failed login - redirect back to login page with a message 
%>


<%!
    String validateLogin(JspWriter out,HttpServletRequest request, HttpSession session) throws IOException
    {
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String retStr = null;
        int isAdmin = 0;


        if(username == null || password == null)
                return null;
        if((username.length() == 0) || (password.length() == 0))
                return null;

        // I felt it would be easier to just do the same as the other files instead of making this pre-existing code work.
        // try 
        // {
        //  getConnection();
            
        //  // TODO: Check if userId and password match some customer account. If so, set retStr to be the username.
        //  retStr = "";          
        // } 
        // catch (SQLException ex) {
        //  out.println(ex);
        // }
        // finally
        // {
        //  closeConnection();
        // } 

        try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
        String uid = "sa";
        String pw  = "304#sa#pw";

        try (Connection con = DriverManager.getConnection(url, uid, pw)) {

            String sql = "SELECT userid, password, isAdmin FROM customer WHERE userid = ? AND password = ?";
            
            PreparedStatement pstmt = con.prepareStatement(sql);
            pstmt.setString(1, username);
            pstmt.setString(2, password);

            ResultSet rst = pstmt.executeQuery();
            if (rst.next()) {
                retStr = rst.getString("userid");
                isAdmin = rst.getInt("isAdmin");
                int customerId = -1;

                String custSql = "SELECT customerId FROM customer WHERE userid = ?";
                try (PreparedStatement custStmt = con.prepareStatement(custSql)) {
                    custStmt.setString(1, username);
                    try (ResultSet crs = custStmt.executeQuery()) {
                        if (crs.next()) {
                            customerId = crs.getInt("customerId");
                        }
                    }
                }

                if (customerId != -1) {
                    Integer cartOrderId = null;

                    String findCartSql =
                        "SELECT TOP 1 orderId " +
                        "FROM ordersummary " +
                        "WHERE customerId = ? AND totalAmount = 0 " +
                        "ORDER BY orderId DESC";

                    try (PreparedStatement cartStmt = con.prepareStatement(findCartSql)) {
                        cartStmt.setInt(1, customerId);
                        try (ResultSet ors = cartStmt.executeQuery()) {
                            if (ors.next()) {
                                cartOrderId = ors.getInt("orderId");
                            }
                        }
                    }

                    if (cartOrderId != null) {
                        session.setAttribute("cartOrderId", cartOrderId);

                        HashMap<String, ArrayList<Object>> productList = new HashMap<String, ArrayList<Object>>();

                        String incartSql =
                            "SELECT ic.productId, p.productName, ic.price, ic.quantity " +
                            "FROM incart ic " +
                            "JOIN product p ON ic.productId = p.productId " +
                            "WHERE ic.orderId = ?";

                        try (PreparedStatement cartItemsStmt = con.prepareStatement(incartSql)) {
                            cartItemsStmt.setInt(1, cartOrderId);
                            try (ResultSet irs = cartItemsStmt.executeQuery()) {
                                while (irs.next()) {
                                    String pid   = String.valueOf(irs.getInt("productId"));
                                    String pname = irs.getString("productName");
                                    double price = irs.getDouble("price");
                                    int qty      = irs.getInt("quantity");

                                    ArrayList<Object> prod = new ArrayList<Object>();
                                    prod.add(pid);
                                    prod.add(pname);
                                    prod.add(String.valueOf(price));
                                    prod.add(Integer.valueOf(qty));

                                    productList.put(pid, prod);
                                }
                            }
                        }

                        if (!productList.isEmpty()) {
                            session.setAttribute("productList", productList);
                        }
                    }
                }
            }
        }

    } catch (Exception ex) {
            out.println("<h3 style='color:red;'>Error: " + ex.getMessage() + "</h3>");
            ex.printStackTrace();
    }
        
        if(retStr != null)
        {   session.removeAttribute("loginMessage");
            session.setAttribute("authenticatedUser",username);
            session.setAttribute("isAdmin", isAdmin == 1);
        }
        else
            session.setAttribute("loginMessage","Could not connect to the system using that username/password.");

        return retStr;
    }
%>