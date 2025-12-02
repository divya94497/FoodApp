<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String restaurantIdParam = request.getParameter("restaurantId");
    if (restaurantIdParam == null) {
        response.sendRedirect("restaurants.jsp");
        return;
    }
    int restaurantId = Integer.parseInt(restaurantIdParam);
%>
<!DOCTYPE html>
<html>
<head>
    <title>Menu - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <a href="restaurants.jsp">Restaurants</a>
        <a href="cart.jsp">Cart</a>
        <a href="logout.jsp">Logout</a>
    </nav>
</header>

<div class="container">
    <%
        String rName = "";
        String rDetails = "";
        try (Connection conn = DBUtil.getConnection()) {
            String rSql = "SELECT * FROM restaurants WHERE id = ?";
            try (PreparedStatement ps = conn.prepareStatement(rSql)) {
                ps.setInt(1, restaurantId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        rName = rs.getString("name");
                        rDetails = rs.getString("cuisine_type") + " • " +
                                   rs.getString("location") + " • ⭐ " +
                                   rs.getDouble("rating") + " • " +
                                   rs.getString("delivery_time");
                    }
                }
            }
    %>
    <h2><%= rName %></h2>
    <p><%= rDetails %></p>

    <div class="card-grid">
        <%
            String mSql = "SELECT * FROM menu_items WHERE restaurant_id = ?";
            try (PreparedStatement ps2 = conn.prepareStatement(mSql)) {
                ps2.setInt(1, restaurantId);
                try (ResultSet rs2 = ps2.executeQuery()) {
                    while (rs2.next()) {
                        int id = rs2.getInt("id");
                        String name = rs2.getString("name");
                        String desc = rs2.getString("description");
                        double price = rs2.getDouble("price");
                        boolean veg = rs2.getBoolean("veg");
                        String image = rs2.getString("image_url");
        %>
        <div class="card">
            <img src="<%= image != null ? image : "https://via.placeholder.com/300x140" %>" alt="<%= name %>">
            <div class="card-title"><%= name %></div>
            <div class="card-subtitle"><%= desc %></div>
            <div class="mt-1">
                <span class="badge">₹ <%= price %></span>
                <span class="badge"><%= veg ? "Veg" : "Non-Veg" %></span>
            </div>
            <div class="mt-1">
                <a class="btn"
                   href="cart.jsp?action=add&menuItemId=<%= id %>&name=<%= java.net.URLEncoder.encode(name, "UTF-8") %>&price=<%= price %>&restaurantId=<%= restaurantId %>">
                    Add to Cart
                </a>
            </div>
        </div>
        <%
                    }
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
