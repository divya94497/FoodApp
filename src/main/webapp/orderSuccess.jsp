<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Get orderId from URL
    String orderIdParam = request.getParameter("orderId");
    if (orderIdParam == null) {
        response.sendRedirect("restaurants.jsp");
        return;
    }

    int orderId = Integer.parseInt(orderIdParam);

    String paymentMethod = "";
    String paymentStatus = "";
    String status = "";
    double totalAmount = 0.0;

    // Fetch order details from DB
    try (Connection conn = DBUtil.getConnection()) {
        String sql = "SELECT total_amount, payment_method, payment_status, status FROM orders WHERE id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    totalAmount = rs.getDouble("total_amount");
                    paymentMethod = rs.getString("payment_method");
                    paymentStatus = rs.getString("payment_status"); // "PAID" or "NOT PAID"
                    status = rs.getString("status");
                }
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
    }

    boolean isPaid = "PAID".equalsIgnoreCase(paymentStatus);
%>
<!DOCTYPE html>
<html>
<head>
    <title>Order Success - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <a href="restaurants.jsp">Restaurants</a>
        <a href="logout.jsp">Logout</a>
    </nav>
</header>

<div class="container text-center">
    <% if (isPaid) { %>
        <!-- Online payment success -->
        <div class="success-icon">✓</div>
        <h2>Order Confirmed</h2>
        <p>Your payment was successful and your order is confirmed.</p>
    <% } else { %>
        <!-- Cash on Delivery -->
        <div class="success-icon pending">!</div>
        <h2>Order Placed</h2>
        <p>Your order is placed. Please pay in cash when your food is delivered.</p>
    <% } %>

    <p>Order ID: <b><%= orderId %></b></p>
    <p>Total Amount: <b>₹ <%= totalAmount %></b></p>
    <p>Payment Method: <b><%= paymentMethod %></b></p>

    <% if (isPaid) { %>
        <p>Payment Status: <b>Payment Successful</b></p>
    <% } %>

    <p>Order Status: <b><%= status %></b></p>

    <div class="mt-2">
        <a class="btn" href="restaurants.jsp">Order More Food</a>
    </div>
</div>

<!-- Popup overlay for interactive message -->
<div id="popupOverlay" class="popup-overlay hidden">
    <div class="popup-box">
        <h3 id="popupTitle" class="popup-title"></h3>
        <p id="popupMessage" class="popup-message"></p>
        <button id="popupOk" class="btn">OK</button>
    </div>
</div>

<script>
    window.addEventListener("load", function() {
        var paymentStatus = "<%= paymentStatus %>";   // "PAID" or "NOT PAID"
        var paymentMethod = "<%= paymentMethod %>";   // "UPI", "Card", "Cash on Delivery"

        var overlay = document.getElementById("popupOverlay");
        var titleEl = document.getElementById("popupTitle");
        var msgEl = document.getElementById("popupMessage");
        var okBtn = document.getElementById("popupOk");

        if (paymentStatus && paymentStatus.toUpperCase() === "PAID") {
            // Online paid (UPI / Card)
            titleEl.textContent = "Payment Successful";
            msgEl.textContent = "Your payment is completed and your order is confirmed!";
        } else {
            // Cash on Delivery (NOT PAID)
            titleEl.textContent = "Order Placed";
            msgEl.textContent = "Your order is placed. Please pay in cash when the delivery partner arrives.";
        }

        // Show popup
        overlay.classList.remove("hidden");

        okBtn.addEventListener("click", function() {
            overlay.classList.add("hidden");
        });
    });
</script>

</body>
</html>
