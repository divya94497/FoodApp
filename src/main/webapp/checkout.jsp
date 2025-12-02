<%@ page import="java.util.*, java.sql.*, com.fooddelivery.CartItem, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null || cart.isEmpty()) {
        response.sendRedirect("cart.jsp");
        return;
    }

    // Get default address from users table (optional but nice)
    String defaultAddress = "";
    try (Connection conn = DBUtil.getConnection()) {
        String userSql = "SELECT address FROM users WHERE id = ?";
        try (PreparedStatement ups = conn.prepareStatement(userSql)) {
            ups.setInt(1, userId);
            try (ResultSet urs = ups.executeQuery()) {
                if (urs.next()) {
                    defaultAddress = urs.getString("address");
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    double total = 0;
    int restaurantId = cart.get(0).getRestaurantId();
    for (CartItem item : cart) {
        total += item.getPrice() * item.getQuantity();
    }

    String message = null;
    int orderId = -1;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String deliveryAddress = request.getParameter("deliveryAddress");
        String paymentMethod = request.getParameter("paymentMethod");

        // ✅ Decide payment status: online = PAID, COD = NOT PAID
        String paymentStatus = paymentMethod.equals("Cash on Delivery") ? "NOT PAID" : "PAID";

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false); // start transaction

            String orderSql = "INSERT INTO orders (user_id, restaurant_id, total_amount, delivery_address, payment_method, payment_status, status) VALUES (?, ?, ?, ?, ?, ?, ?)";
            try (PreparedStatement orderPs = conn.prepareStatement(orderSql, Statement.RETURN_GENERATED_KEYS)) {
                orderPs.setInt(1, userId);
                orderPs.setInt(2, restaurantId);
                orderPs.setDouble(3, total);
                orderPs.setString(4, deliveryAddress);
                orderPs.setString(5, paymentMethod);
                orderPs.setString(6, paymentStatus);
                orderPs.setString(7, "Order Placed");

                orderPs.executeUpdate();

                try (ResultSet rs = orderPs.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                    }
                }
            }

            String itemSql = "INSERT INTO order_items (order_id, menu_item_id, quantity, price) VALUES (?, ?, ?, ?)";
            try (PreparedStatement itemPs = conn.prepareStatement(itemSql)) {
                for (CartItem item : cart) {
                    itemPs.setInt(1, orderId);
                    itemPs.setInt(2, item.getMenuItemId());
                    itemPs.setInt(3, item.getQuantity());
                    itemPs.setDouble(4, item.getPrice());
                    itemPs.addBatch();
                }
                itemPs.executeBatch();
            }

            conn.commit();
            session.removeAttribute("cart");
            response.sendRedirect("orderSuccess.jsp?orderId=" + orderId);
            return;

        } catch (Exception e) {
            e.printStackTrace();
            message = "Error placing order: " + e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Checkout - Food Delivery</title>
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
    <h2>Checkout</h2>

    <p>Total Amount: <b>₹ <%= total %></b></p>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>Delivery Address</label>
        <textarea name="deliveryAddress" required><%= defaultAddress != null ? defaultAddress : "" %></textarea>

        <label>Payment Method</label>
        <select name="paymentMethod" required>
            <option value="UPI">UPI</option>
            <option value="Card">Card</option>
            <option value="Cash on Delivery">Cash on Delivery</option>
        </select>

        <button type="submit">Pay & Place Order</button>
    </form>
</div>
</body>
</html>
