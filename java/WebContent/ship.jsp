<%@ page import="java.sql.*" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.Iterator" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Date" %>
<%@ include file="jdbc.jsp" %>

<html>
<head>
<title>Nathan and Laura's Grocery Shipment Processing</title>
</head>
<body>
        
<%@ include file="header.jsp" %>

<%

PreparedStatement pstmt = null;
ResultSet rst = null;

try(Connection con = DriverManager.getConnection(url, uid, pw))
    {

		// TODO: Get order id
		String orderIdStr = request.getParameter("orderId");

        if (orderIdStr == null)
        {
            out.println("<h2>No order id specified.</h2>");
        }
        else
        {
            int orderId = Integer.parseInt(orderIdStr);
			
			// TODO: Check if valid order id in database
			pstmt = con.prepareStatement("SELECT COUNT(*) FROM orderproduct WHERE orderId = ?");
			pstmt.setInt(1, orderId);
			rst = pstmt.executeQuery();
            
			rst.next();
            int count = rst.getInt(1);
            rst.close();
            pstmt.close();

			if (count == 0)
            {
                out.println("<h2>Invalid order id: " + orderId + "</h2>");
            }
            else
            {
				// TODO: Start a transaction (turn-off auto-commit)
				con.setAutoCommit(false);
				
				// TODO: Retrieve all items in order with given id
				ArrayList<Integer> prodIds = new ArrayList<Integer>();
                ArrayList<Integer> quantities = new ArrayList<Integer>();
			
				pstmt = con.prepareStatement("SELECT productId, quantity FROM orderproduct WHERE orderId = ?");
                pstmt.setInt(1, orderId);
                rst = pstmt.executeQuery();

                while (rst.next())
                {
                    prodIds.add(rst.getInt("productId"));
                    quantities.add(rst.getInt("quantity"));
                }

                rst.close();
                pstmt.close();
				
				// TODO: Create a new shipment record.
				pstmt = con.prepareStatement("INSERT INTO shipment (shipmentDate, shipmentDesc, warehouseId) VALUES (GETDATE(), ?, 1)");
                pstmt.setString(1, "Order " + orderId);
                pstmt.executeUpdate();
                
				pstmt.close();
				
				// TODO: For each item verify sufficient quantity available in warehouse 1.
				boolean sufficient = true;
                int badProductId = -1;

                for (int i = 0; i < prodIds.size(); i++)
                {
                    int pid = prodIds.get(i);
                    int qty = quantities.get(i);

                    pstmt = con.prepareStatement("SELECT quantity FROM productinventory WHERE productId = ? AND warehouseId = 1");
                    pstmt.setInt(1, pid);
                    rst = pstmt.executeQuery();

                    int currentQty = 0;
                    if (rst.next())
					{
						currentQty = rst.getInt("quantity");
					}
                    rst.close();
                    pstmt.close();

                    int newQty = currentQty - qty;

					// TODO: If any item does not have sufficient inventory, cancel transaction and rollback.
                    if (newQty < 0)
                    {
                        sufficient = false;
                        badProductId = pid;
                        break;
                    }

                    out.println("<p><b>Ordered product: " + pid + " Qty: " + qty + " Previous inventory: " + currentQty + " New inventory: " + newQty + "</b></p><br>");

                    pstmt = con.prepareStatement("UPDATE productinventory SET quantity = ? WHERE productId = ? AND warehouseId = 1");
                    pstmt.setInt(1, newQty);
                    pstmt.setInt(2, pid);
                   
					pstmt.executeUpdate();
                    pstmt.close();
                }

                if (sufficient)
                {
                    con.commit();
                    out.println("<h2>Shipment successfully processed.</h2>");
                }
                else
                {
                    con.rollback();
                    out.println("<h2>Shipment not done. Insufficient inventory for product id: "+ badProductId + "</h2>");
				}
			
                // TODO: Auto-commit should be turned back on
                con.setAutoCommit(true);
            }
        }
    }
    catch (SQLException ex)
    {
        try 
		{
			if (con != null) 
			{
				con.rollback();
			}
        } catch (SQLException ex2) 
		{ 
			out.println("SQLException during rollback: " + ex2);
		}
        out.println("<p>Error: " + ex.getMessage() + "</p>");
    }
    finally
    {
        try { if (rst != null) rst.close(); } catch (SQLException e) {}
        try { if (pstmt != null) pstmt.close(); } catch (SQLException e) {}
        try { if (con != null) con.close(); } catch (SQLException e) {}
    }
%>                       				

<h3><a href="shop.html">Back to Main Page</a></h3>

</body>
</html>
