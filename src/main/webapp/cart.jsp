<%@ page import="java.util.*, com.fooddelivery.CartItem" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<>();
    }

    String action = request.getParameter("action");
    if ("add".equals(action)) {
        int menuItemId = Integer.parseInt(request.getParameter("menuItemId"));
        String name = java.net.URLDecoder.decode(request.getParameter("name"), "UTF-8");
        double price = Double.parseDouble(request.getParameter("price"));
        int restaurantId = Integer.parseInt(request.getParameter("restaurantId"));

        boolean found = false;
        for (CartItem item : cart) {
            if (item.getMenuItemId() == menuItemId) {
                item.setQuantity(item.getQuantity() + 1);
                found = true;
                break;
            }
        }
        if (!found) {
            cart.add(new CartItem(menuItemId, name, price, 1, restaurantId));
        }

        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    } else if ("inc".equals(action)) {
        int index = Integer.parseInt(request.getParameter("index"));
        if (index >= 0 && index < cart.size()) {
            CartItem item = cart.get(index);
            item.setQuantity(item.getQuantity() + 1);
        }
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    } else if ("dec".equals(action)) {
        int index = Integer.parseInt(request.getParameter("index"));
        if (index >= 0 && index < cart.size()) {
            CartItem item = cart.get(index);
            item.setQuantity(item.getQuantity() - 1);
            if (item.getQuantity() <= 0) {
                cart.remove(index);
            }
        }
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    } else if ("remove".equals(action)) {
        int index = Integer.parseInt(request.getParameter("index"));
        if (index >= 0 && index < cart.size()) {
            cart.remove(index);
        }
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    }

    session.setAttribute("cart", cart);
%>
<!DOCTYPE html>
<html>
<head>
    <title>Cart - Food Delivery</title>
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

<div class="container">
    <h2>Your Cart</h2>

    <%
        if (cart.isEmpty()) {
    %>
    <p>Your cart is empty.</p>
    <%
        } else {
            double total = 0;
    %>
    <table>
        <tr>
            <th>Item</th>
            <th>Qty</th>
            <th>Price</th>
            <th>Subtotal</th>
            <th>Action</th>
        </tr>
        <%
            for (int i = 0; i < cart.size(); i++) {
                CartItem item = cart.get(i);
                double subtotal = item.getPrice() * item.getQuantity();
                total += subtotal;
        %>
        <tr>
            <td><%= item.getName() %></td>
            <td>
                <a class="btn" href="cart.jsp?action=dec&index=<%= i %>">-</a>
                <%= item.getQuantity() %>
                <a class="btn" href="cart.jsp?action=inc&index=<%= i %>">+</a>
            </td>
            <td>₹ <%= item.getPrice() %></td>
            <td>₹ <%= subtotal %></td>
            <td>
                <a class="btn" href="cart.jsp?action=remove&index=<%= i %>">Remove</a>
            </td>
        </tr>
        <%
            }
        %>
        <tr class="total-row">
            <td colspan="3">Total</td>
            <td colspan="2">₹ <%= total %></td>
        </tr>
    </table>

    <div class="mt-2">
        <a class="btn" href="checkout.jsp">Proceed to Checkout</a>
    </div>
    <%
        }
    %>
</div>
</body>
</html>
