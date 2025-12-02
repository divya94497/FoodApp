<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Restaurants - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <span>Hi, <%= userName %></span>
        <a href="cart.jsp">Cart</a>
        <a href="logout.jsp">Logout</a>
    </nav>
</header>

<div class="container">
    <h2>Available Restaurants</h2>
    <div class="card-grid">
        <%
            try (Connection conn = DBUtil.getConnection()) {
                String sql = "SELECT * FROM restaurants";
                try (PreparedStatement ps = conn.prepareStatement(sql);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        int id = rs.getInt("id");
                        String name = rs.getString("name");
                        String location = rs.getString("location");
                        String cuisine = rs.getString("cuisine_type");
                        double rating = rs.getDouble("rating");
                        String time = rs.getString("delivery_time");
                        String image = rs.getString("image_url");
        %>
        <div class="card">
            <img src="<%= image != null ? image : "https://via.placeholder.com/300x140" %>" alt="<%= name %>">
            <div class="card-title"><%= name %></div>
            <div class="card-subtitle"><%= cuisine %> • <%= location %></div>
            <div class="mt-1">
                <span class="badge">⭐ <%= rating %></span>
                <span class="badge"><%= time %></span>
            </div>
            <div class="mt-1">
                <a class="btn" href="menu.jsp?restaurantId=<%= id %>">View Menu</a>
            </div>
        </div>
        <%
                    }
                }
            } catch (Exception e) {
        %>
        <p>Error: <%= e.getMessage() %></p>
        <%
            }
        %>
    </div>
</div>
</body>
</html>
