<%@ page import="java.util.*, com.fooddelivery.CartItem" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
/*
  addToCart.jsp - robust add-to-cart handler
  - Accepts POST or GET
  - Accepts param names: menuItemId OR id
  - Adds new CartItem to session List<CartItem> "cart" or increases quantity if item already exists
*/

String sMenuItemId = request.getParameter("menuItemId");
if (sMenuItemId == null) sMenuItemId = request.getParameter("id");

String sRestaurantId = request.getParameter("restaurantId");
String name = request.getParameter("name");
if (name == null) name = request.getParameter("itemName");

String sPrice = request.getParameter("price");
if (sPrice == null) sPrice = request.getParameter("itemPrice");

String sQty = request.getParameter("quantity");
if (sQty == null) sQty = request.getParameter("qty");

// If critical params missing -> safe redirect to menu
if (sMenuItemId == null || sPrice == null) {
    response.sendRedirect("menu.jsp");
    return;
}

int menuItemId = 0;
int restaurantId = 0;
double price = 0.0;
int qty = 1;

try { menuItemId = Integer.parseInt(sMenuItemId.trim()); } catch (Exception e) { menuItemId = 0; }
try { if (sRestaurantId != null && !sRestaurantId.trim().isEmpty()) restaurantId = Integer.parseInt(sRestaurantId.trim()); } catch (Exception e) { restaurantId = 0; }
try { price = Double.parseDouble(sPrice.trim()); } catch (Exception e) { price = 0.0; }
try { if (sQty != null && !sQty.trim().isEmpty()) qty = Integer.parseInt(sQty.trim()); } catch (Exception e) { qty = 1; }
if (qty < 1) qty = 1;

// Update session cart safely
synchronized(session) {
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<>();
        session.setAttribute("cart", cart);
    }

    boolean found = false;
    for (CartItem ci : cart) {
        if (ci.getMenuItemId() == menuItemId) {
            // same item: increase quantity
            ci.setQuantity(ci.getQuantity() + qty);
            found = true;
            break;
        }
    }

    if (!found) {
        String safeName = (name == null || name.trim().isEmpty()) ? ("Item-" + menuItemId) : name;
        CartItem newItem = new CartItem(menuItemId, restaurantId, safeName, price, qty);
        cart.add(newItem);
    }
}

// Redirect to cart so user sees all items (including newly added)
response.sendRedirect("cart.jsp");
%>
