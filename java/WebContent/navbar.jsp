<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>

<%
    String currUser = (String) session.getAttribute("authenticatedUser");
    Boolean isAdmin = (Boolean) session.getAttribute("isAdmin");
%>

<nav class="navbar navbar-inverse navbar-fixed-top navbar-custom">
    <div class="container">

        <div class="navbar-header">
            <a class="navbar-brand" href="index.jsp">
                Nathan & Laura's Grocery
            </a>
        </div>

        <div class="navbar-links">
            <a href="listprod.jsp">Shop</a>
            <a href="listorder.jsp">Orders</a>

            <% if (currUser == null) { %>
                <a href="customer.jsp">Customer Info</a>
            <% } else { %>
                <a href="customer.jsp"><%= currUser %>'s Info</a>
            <% } %>

            <% if (isAdmin != null && isAdmin) { %>
                <a href="admin.jsp">Admin</a>
            <% } %>

            <% if (currUser == null) { %>
                <a href="login.jsp">Login</a>
            <% } else { %>
                <a href="logout.jsp">Logout</a>
            <% } %>
        </div>
    </div>
</nav>
