<%@ page import="java.util.*, com.fooddelivery.CartItem" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
/* cart.jsp - view and manage session cart stored under "cart" */

// Handle POST actions
if ("POST".equalsIgnoreCase(request.getMethod())) {
    String action = request.getParameter("action");
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) cart = new ArrayList<>();

    if ("update".equals(action)) {
        String[] ids = request.getParameterValues("menuItemId");
        String[] qtys = request.getParameterValues("quantity");
        if (ids != null && qtys != null && ids.length == qtys.length) {
            for (int i=0;i<ids.length;i++) {
                try {
                    int id = Integer.parseInt(ids[i]);
                    int q = Integer.parseInt(qtys[i]);
                    if (q < 1) q = 1;
                    for (CartItem ci : cart) {
                        if (ci.getMenuItemId() == id) {
                            ci.setQuantity(q);
                            break;
                        }
                    }
                } catch (Exception e) {}
            }
        }
    } else if ("remove".equals(action)) {
        String remId = request.getParameter("removeId");
        try {
            int rid = Integer.parseInt(remId);
            Iterator<CartItem> it = cart.iterator();
            while (it.hasNext()) {
                CartItem ci = it.next();
                if (ci.getMenuItemId() == rid) {
                    it.remove();
                    break;
                }
            }
        } catch (Exception e) {}
    } else if ("clear".equals(action)) {
        session.removeAttribute("cart");
        cart = new ArrayList<>();
    } else if ("placeOrder".equals(action)) {
        double total = 0.0;
        for (CartItem ci : cart) total += ci.getPrice() * ci.getQuantity();
        session.setAttribute("lastOrderTotal", total);
        session.removeAttribute("cart");
        response.sendRedirect("orderSuccess.jsp");
        return;
    }

    session.setAttribute("cart", cart);
}

// Show cart
List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
if (cart == null) cart = new ArrayList<>();
double total = 0.0;
for (CartItem ci : cart) total += ci.getPrice() * ci.getQuantity();
%>
<!DOCTYPE html>
<html>
<head>
    <title>Your Cart</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        .cart-table td, .cart-table th { padding:10px; vertical-align: middle; }
        .small-input { width:80px; }
    </style>
</head>
<body>
<header class="site-header" style="background:#222;color:#fff;padding:12px;">
    <div class="container" style="display:flex;justify-content:space-between;align-items:center;">
        <div><a href="menu.jsp" style="color:#fff;text-decoration:none;">← Back to Menu</a></div>
        <div><strong>Your Cart</strong></div>
        <div></div>
    </div>
</header>

<main class="container" style="padding:18px 12px;">
    <h2>Your Cart</h2>

    <% if (cart.isEmpty()) { %>
        <div style="padding:12px;background:#fff;border:1px solid #eee;border-radius:6px;">
            <p>Your cart is empty. <a href="menu.jsp">Go back to menu</a></p>
        </div>
    <% } else { %>
        <form method="post">
            <input type="hidden" name="action" value="update">
            <table class="cart-table" width="100%" style="background:#fff;border-radius:6px;border:1px solid #e6e6e6;">
                <thead>
                    <tr style="background:#fafafa;">
                        <th>Item</th>
                        <th>Price</th>
                        <th>Qty</th>
                        <th>Subtotal</th>
                        <th></th>
                    </tr>
                </thead>
                <tbody>
                    <% for (CartItem ci : cart) { %>
                        <tr>
                            <td><%= ci.getName() %></td>
                            <td>₹ <%= String.format("%.2f", ci.getPrice()) %></td>
                            <td>
                                <input type="hidden" name="menuItemId" value="<%= ci.getMenuItemId() %>">
                                <input class="small-input" type="number" name="quantity" min="1" value="<%= ci.getQuantity() %>">
                            </td>
                            <td>₹ <%= String.format("%.2f", ci.getPrice() * ci.getQuantity()) %></td>
                            <td>
                                <form method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="remove">
                                    <input type="hidden" name="removeId" value="<%= ci.getMenuItemId() %>">
                                    <button type="submit">Remove</button>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                </tbody>
                <tfoot>
                    <tr>
                        <td colspan="2" style="text-align:right;"><b>Total:</b></td>
                        <td colspan="3"><b>₹ <%= String.format("%.2f", total) %></b></td>
                    </tr>
                </tfoot>
            </table>

            <div style="margin-top:12px;">
                <button type="submit">Update Quantities</button>
            </div>
        </form>

        <div style="margin-top:12px;">
            <form method="post" style="display:inline;">
                <input type="hidden" name="action" value="clear">
                <button type="submit">Clear Cart</button>
            </form>

            <form method="post" style="display:inline; margin-left:10px;">
                <input type="hidden" name="action" value="placeOrder">
                <button type="submit" class="btn">Place Order</button>
            </form>
        </div>
    <% } %>
</main>
</body>
</html>
