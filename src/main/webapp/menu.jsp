<%@ page import="java.sql.*, java.util.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
/*
  menu.jsp - DB-driven menu page
  - Expects tables: restaurants, menu_items
  - Uses DBUtil.getConnection()
  - Add to cart form posts: menuItemId, restaurantId, name, price, quantity
*/

// Optional restaurant filter
String sRestFilter = request.getParameter("restaurantId");
int restFilter = 0;
try { if (sRestFilter != null && !sRestFilter.trim().isEmpty()) restFilter = Integer.parseInt(sRestFilter.trim()); } catch(Exception e) { restFilter = 0; }

List<Map<String, Object>> restaurants = new ArrayList<>();

try (Connection conn = DBUtil.getConnection()) {
    // Load restaurants
    String rSql = "SELECT id, name, location, cuisine_type, rating, delivery_time, image_url FROM restaurants";
    if (restFilter > 0) rSql += " WHERE id = ?";
    rSql += " ORDER BY id";
    try (PreparedStatement rps = conn.prepareStatement(rSql)) {
        if (restFilter > 0) rps.setInt(1, restFilter);
        try (ResultSet rs = rps.executeQuery()) {
            while (rs.next()) {
                Map<String,Object> r = new HashMap<>();
                int rid = rs.getInt("id");
                r.put("id", rid);
                r.put("name", rs.getString("name"));
                r.put("location", rs.getString("location"));
                r.put("cuisine", rs.getString("cuisine_type"));
                r.put("rating", rs.getObject("rating"));
                r.put("delivery_time", rs.getString("delivery_time"));
                r.put("image_url", rs.getString("image_url"));
                r.put("items", new ArrayList<Map<String,Object>>());
                restaurants.add(r);
            }
        }
    }

    // Load menu items for the restaurants
    if (!restaurants.isEmpty()) {
        StringJoiner sj = new StringJoiner(",", "(", ")");
        for (Map<String,Object> r : restaurants) sj.add(String.valueOf(r.get("id")));
        String inClause = sj.toString();

        // Read only safe columns (adjust names if your DB differs)
        String mSql = "SELECT id, restaurant_id, name, description, price, image_url FROM menu_items WHERE restaurant_id IN " + inClause + " ORDER BY restaurant_id, id";
        try (PreparedStatement mps = conn.prepareStatement(mSql)) {
            try (ResultSet mrs = mps.executeQuery()) {
                while (mrs.next()) {
                    Map<String,Object> mi = new HashMap<>();
                    int mid = mrs.getInt("id");
                    int rid = mrs.getInt("restaurant_id");
                    mi.put("id", mid);
                    mi.put("restaurant_id", rid);
                    mi.put("name", mrs.getString("name"));
                    mi.put("description", mrs.getString("description"));
                    mi.put("price", mrs.getDouble("price"));
                    mi.put("image_url", mrs.getString("image_url"));
                    for (Map<String,Object> r : restaurants) {
                        if (((Integer) r.get("id")).intValue() == rid) {
                            List<Map<String,Object>> items = (List<Map<String,Object>>) r.get("items");
                            items.add(mi);
                            break;
                        }
                    }
                }
            }
        }
    }
} catch (Exception e) {
    out.println("<div style='color:red;padding:10px;background:#fee;border:1px solid #f99;margin:8px;'>Error loading menu: " + e.getMessage() + "</div>");
    e.printStackTrace();
}
%>
<!DOCTYPE html>
<html>
<head>
    <title>Menu - Food Delivery App</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <style>
        .restaurant { margin: 18px 0; padding:12px; border-radius:8px; border:1px solid #eee; background:#fff; }
        .restaurant-head { display:flex; gap:12px; align-items:center; }
        .rest-img { width:100px; height:80px; object-fit:cover; border-radius:6px; border:1px solid #ddd; }
        .menu-grid { display:grid; grid-template-columns: repeat(auto-fit,minmax(220px,1fr)); gap:12px; margin-top:12px; }
        .menu-card { border:1px solid #f0f0f0; padding:8px; border-radius:8px; background:#fafafa; display:flex; flex-direction:column; gap:8px; }
        .menu-card img { width:100%; height:120px; object-fit:cover; border-radius:6px; }
        .muted { color:#666; font-size:13px; }
        .btn { background:#1f8efa; color:#fff; padding:8px 12px; border:none; border-radius:6px; cursor:pointer; text-decoration:none; display:inline-block; }
        .btn:hover { background:#1167d1; }
    </style>
</head>
<body>
<header class="site-header">
    <div class="container" style="display:flex;justify-content:space-between;align-items:center;">
        <h1 class="brand">Food Delivery App</h1>
        <nav>
            <a class="nav-link" href="index.jsp">Home</a>
            <a class="nav-link" href="cart.jsp">Cart</a>
        </nav>
    </div>
</header>

<main class="container" style="padding:16px 12px;">
    <h2>Restaurants & Menu</h2>

    <% if (restaurants.isEmpty()) { %>
        <div style="padding:12px;background:#fff;border:1px solid #eee;border-radius:6px;">
            <p>No restaurants found. Check your database tables <b>restaurants</b> and <b>menu_items</b>.</p>
        </div>
    <% } else {
           for (Map<String,Object> r : restaurants) {
               int rid = (Integer) r.get("id");
               String rname = (String) r.get("name");
               String rloc = (String) r.get("location");
               String rcuisine = (String) r.get("cuisine");
               Object rating = r.get("rating");
               String rimg = (String) r.get("image_url");
               List<Map<String,Object>> items = (List<Map<String,Object>>) r.get("items");
    %>

    <section class="restaurant">
        <div class="restaurant-head">
            <img class="rest-img" src="<%= (rimg == null || rimg.isEmpty()) ? "assets/images/placeholder.png" : rimg %>" alt="restaurant">
            <div>
                <h3 style="margin:0;"><%= rname %></h3>
                <div class="muted"><%= rcuisine %> • <%= rloc %> <% if (rating != null) { %> • ⭐ <%= rating %> <% } %></div>
                <div style="margin-top:6px;">
                    <a class="btn" href="menu.jsp?restaurantId=<%= rid %>">View only this restaurant</a>
                    <a class="btn" style="background:#6b7280;margin-left:8px;" href="menu.jsp">View all restaurants</a>
                </div>
            </div>
        </div>

        <div class="menu-grid">
            <% if (items == null || items.isEmpty()) { %>
                <div style="padding:10px;background:#fff;border:1px dashed #eee;border-radius:6px;">No menu items for this restaurant.</div>
            <% } else {
                   for (Map<String,Object> mi : items) {
                       int mid = (Integer) mi.get("id");
                       String mname = (String) mi.get("name");
                       String mdesc = (String) mi.get("description");
                       double mprice = (Double) mi.get("price");
                       String mimg = (String) mi.get("image_url");
            %>
            <div class="menu-card">
                <img src="<%= (mimg == null || mimg.isEmpty()) ? "assets/images/placeholder.png" : mimg %>" alt="menu image">
                <div style="flex:1;">
                    <h4 style="margin:4px 0;"><%= mname %></h4>
                    <p class="muted" style="margin:6px 0;"><%= mdesc == null ? "" : mdesc %></p>
                    <p style="margin:6px 0;"><b>₹ <%= String.format("%.2f", mprice) %></b></p>
                </div>

                <!-- Add to cart form (POST) - required fields: menuItemId, restaurantId, name, price, quantity -->
                <form method="post" action="addToCart.jsp" style="margin-top:auto;">
                    <input type="hidden" name="menuItemId" value="<%= mid %>">
                    <input type="hidden" name="restaurantId" value="<%= rid %>">
                    <input type="hidden" name="name" value="<%= mname %>">
                    <input type="hidden" name="price" value="<%= mprice %>">
                    <input type="hidden" name="quantity" value="1">
                    <button type="submit" class="btn">Add to Cart</button>
                </form>
            </div>
            <%   } // end items loop
               } // end items check
            %>
        </div>
    </section>

    <%   } // end restaurants loop
       } // end else
    %>
</main>

<footer class="site-footer" style="padding:12px 0;margin-top:20px;border-top:1px solid #eee;">
    <div class="container">
        <small>Food Delivery App — beginner friendly demo (DB driven)</small>
    </div>
</footer>
</body>
</html>
