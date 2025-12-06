<%@ page import="java.sql.*" %>
<%@ include file="jdbc.jsp" %>

<%!
    boolean userIsAdmin(String userName) {
        if (userName == null) return false;

        boolean isAdmin = false;

        try {
            getConnection();

            String sql =
                "SELECT 1 " +
                "FROM admin a " +
                "JOIN customer c ON a.customerId = c.customerId " +
                "WHERE c.userid = ?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, userName);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                isAdmin = true;
            }

            rs.close();
            ps.close();
        } catch (SQLException e) {
            // ignore for now or log if you want
        } finally {
            closeConnection();
        }

        return isAdmin;
    }
%>
