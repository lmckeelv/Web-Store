<%@ page import="java.text.NumberFormat" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.util.stream.Collectors" %>
<%@ include file="jdbc.jsp" %>

<!DOCTYPE html>
<html>
<head>
<title>Administrator Sales Report</title>
<link rel="stylesheet" href="css/styles.css">
</head>

<!-- Deep blue background -->
<body class="home-body">

<%
    String userName = (String) session.getAttribute("authenticatedUser");

    // Authentication check
    if (session.getAttribute("authenticatedUser") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!-- ===========================
     NAVBAR
     =========================== -->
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
            <a href="customer.jsp">Customer Info</a>
            <a href="admin.jsp">Admin</a>

            <% if (userName == null) { %>
                <a href="login.jsp">Login</a>
            <% } else { %>
                <a href="logout.jsp">Logout</a>
            <% } %>
        </div>

    </div>
</nav>


<%

    List<String> dates = new ArrayList<>();
    List<Double> totals = new ArrayList<>();

    String url = "jdbc:sqlserver://cosc304_sqlserver:1433;DatabaseName=orders;TrustServerCertificate=True";
    String uid = "sa";
    String pw  = "304#sa#pw";

    try {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        Connection con = DriverManager.getConnection(url, uid, pw);

        String sql = "SELECT orderDate, SUM(totalAmount) AS total FROM ordersummary GROUP BY orderDate ORDER BY orderDate";
        PreparedStatement ps = con.prepareStatement(sql);
        ResultSet rs = ps.executeQuery();

        while (rs.next()) {
            dates.add(rs.getString("orderDate"));
            totals.add(rs.getDouble("total"));
            }
    } catch (Exception ex)  { 
        out.println("<p>Error: " + ex + "</p>");
    }

%>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

<script>
// Convert dates → JS array of strings
const labels = [
    <%= dates.stream()
            .map(d -> "\"" + d + "\"")
            .collect(Collectors.joining(",")) %>
];

// Convert totals → JS array of numbers
const data = [
    <%= totals.stream()
              .map(t -> t.toString())
              .collect(Collectors.joining(",")) %>
];

document.addEventListener("DOMContentLoaded", () => {
    const ctx = document.getElementById("salesChart").getContext("2d");

    new Chart(ctx, {
        type: "line",
        data: {
            labels,
            datasets: [{
                label: "Total Sales ($)",
                data,
                tension: 0.28,             
                borderWidth: 3,
                borderColor: "#fa8400",
                backgroundColor: "#ffb803",    
                pointRadius: 5,
                pointBackgroundColor: "#ffb803", 
                pointHoverRadius: 7,
                pointHoverBackgroundColor: "#fa8400"
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: {
                    labels: {
                        color: "#ffb803",
                        font: { size: 14 }
                    }
                },
                tooltip: {
                    backgroundColor: "#023147",
                    titleColor: "#ffb803",
                    bodyColor: "#ffffff",
                    borderColor: "#fa8400",
                    borderWidth: 1
                }
            },
            scales: {
                x: {
                    ticks: { color: "white" },
                    grid: { color: "rgba(255,255,255,0.1)" }
                },
                y: {
                    ticks: { color: "white" },
                    grid: { color: "rgba(255,255,255,0.1)" }
                }
            }
        }
    });
});
</script>



<!-- ===========================
     MAIN PAGE CONTENT
     =========================== -->

<div class="container hero-container">
    <div class="hero-card" style="max-width: 925px;">

        <div class="admin-layout">
            
            <!-- SIDEBAR -->
            <div class="sidebar">
                <h3 class="sidebar-title">Admin Panel</h3>

                <a href="admin.jsp" class="sidebar-link active">Dashboard</a>
                <a href="adminCustomers.jsp" class="sidebar-link">Customers</a>
                <a href="AdminSales.jsp" class="sidebar-link">Sales</a>
                <a href="adminproducts.jsp" class="sidebar-link">Products</a>
            </div>

            <!-- MAIN CONTENT -->
            <div class="main-content">
                <canvas id="salesChart" width="600" height="300"></canvas>
            </div>
        </div>
    </div>
</div>

</body>
</html>
