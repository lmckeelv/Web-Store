<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ include file="adminCheck.jsp" %>

<%
    String currUser = (String) session.getAttribute("authenticatedUser");
    boolean isAdmin = userIsAdmin(currUser);
%>

<nav class="navbar navbar-inverse navbar-fixed-top navbar-custom">
    <div class="container">

        <div class="navbar-header">
            <a class="navbar-brand" href="index.jsp">
                Nathan &amp; Laura's Grocery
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

            <% if (isAdmin) { %>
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