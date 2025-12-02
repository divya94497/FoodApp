<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String message = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try (Connection conn = DBUtil.getConnection()) {
            String sql = "SELECT id, name FROM users WHERE email = ? AND password = ?";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, email);
                ps.setString(2, password);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        int userId = rs.getInt("id");
                        String name = rs.getString("name");
                        session.setAttribute("userId", userId);
                        session.setAttribute("userName", name);
                        response.sendRedirect("restaurants.jsp");
                        return;
                    } else {
                        message = "Invalid email or password";
                    }
                }
            }
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Login - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <a href="index.jsp">Home</a>
        <a href="register.jsp">Register</a>
    </nav>
</header>

<div class="container">
    <h2>Login</h2>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>Email</label>
        <input type="email" name="email" required>

        <label>Password</label>
        <input type="password" name="password" required>

        <button type="submit">Login</button>
    </form>

    <p class="mt-1">
        Forgot your password?
        <a href="forgotPassword.jsp">Reset it here</a>
    </p>
</div>
</body>
</html>
