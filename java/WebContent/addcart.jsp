<%@ page import="java.util.HashMap" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF8"%>

<%@ include file="auth.jsp" %>
<%@ include file="jdbc.jsp" %>

<%

    @SuppressWarnings({"unchecked"})
    HashMap<String, ArrayList<Object>> productList =
        (HashMap<String, ArrayList<Object>>) session.getAttribute("productList");

    if (productList == null) {
        productList = new HashMap<String, ArrayList<Object>>();
    }

    String idParam    = request.getParameter("id");
    String name       = request.getParameter("name");
    String priceParam = request.getParameter("price");
    Integer quantity  = Integer.valueOf(1);

    ArrayList<Object> product = new ArrayList<Object>();
    product.add(idParam);
    product.add(name);
    product.add(priceParam);
    product.add(quantity);

    if (productList.containsKey(idParam)) {
        product = productList.get(idParam);
        int curAmount = ((Integer) product.get(3)).intValue();
        product.set(3, Integer.valueOf(curAmount + 1));
    } else {
        productList.put(idParam, product);
    }

    session.setAttribute("productList", productList);

    String userName = (String) session.getAttribute("authenticatedUser");

    try {
        getConnection();

        int customerId = -1;
        String findCustomerSql = "SELECT customerId FROM customer WHERE userid = ?";

        try (PreparedStatement findCust = con.prepareStatement(findCustomerSql)) {
            findCust.setString(1, userName);
            try (ResultSet rs = findCust.executeQuery()) {
                if (rs.next()) {
                    customerId = rs.getInt("customerId");
                }
            }
        }

        if (customerId != -1) {

            Integer cartOrderId = (Integer) session.getAttribute("cartOrderId");

            if (cartOrderId == null) {
                String findCartSql =
                    "SELECT TOP 1 orderId " +
                    "FROM ordersummary " +
                    "WHERE customerId = ? AND totalAmount = 0 " +
                    "ORDER BY orderId DESC";

                try (PreparedStatement findCart = con.prepareStatement(findCartSql)) {
                    findCart.setInt(1, customerId);
                    try (ResultSet rsCart = findCart.executeQuery()) {
                        if (rsCart.next()) {
                            cartOrderId = rsCart.getInt("orderId");
                        }
                    }
                }

                if (cartOrderId == null) {
                    String insertCartSql =
                        "INSERT INTO ordersummary " +
                        "(customerId, orderDate, totalAmount, shiptoAddress, shiptoCity, shiptoState, shiptoPostalCode, shiptoCountry) " +
                        "VALUES (?, GETDATE(), 0.0, NULL, NULL, NULL, NULL, NULL)";

                    try (PreparedStatement newCart = con.prepareStatement(insertCartSql, Statement.RETURN_GENERATED_KEYS)) {
                        newCart.setInt(1, customerId);
                        newCart.executeUpdate();

                        try (ResultSet keys = newCart.getGeneratedKeys()) {
                            if (keys.next()) {
                                cartOrderId = keys.getInt(1);
                            }
                        }
                    }
                }

                session.setAttribute("cartOrderId", cartOrderId);

            }

            if (cartOrderId != null) {
                int productId = Integer.parseInt(idParam);
                double price  = Double.parseDouble(priceParam);

                String updateSql =
                    "UPDATE incart " +
                    "SET quantity = quantity + 1 " +
                    "WHERE orderId = ? AND productId = ?";

                int rowsUpdated = 0;
                try (PreparedStatement upd = con.prepareStatement(updateSql)) {
                    upd.setInt(1, cartOrderId);
                    upd.setInt(2, productId);
                    rowsUpdated = upd.executeUpdate();
                }

                if (rowsUpdated == 0) {
                    String insertSql =
                        "INSERT INTO incart (orderId, productId, quantity, price) " +
                        "VALUES (?, ?, ?, ?)";

                    try (PreparedStatement ins = con.prepareStatement(insertSql)) {
                        ins.setInt(1, cartOrderId);
                        ins.setInt(2, productId);
                        ins.setInt(3, 1);
                        ins.setDouble(4, price);
                        ins.executeUpdate();
                    }
                }
            }
        }

        closeConnection();

    } catch (Exception e) {
        closeConnection();
    }
%>

<jsp:forward page="showcart.jsp" />
