<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String message = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String mobile = request.getParameter("mobile");
        String password = request.getParameter("password");
        String address = request.getParameter("address");

        try (Connection conn = DBUtil.getConnection()) {
            String checkSql = "SELECT id FROM users WHERE email = ?";
            try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                ps.setString(1, email);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        message = "Email already registered. Please login.";
                    } else {
                        String insertSql = "INSERT INTO users (name, email, mobile, password, address) VALUES (?, ?, ?, ?, ?)";
                        try (PreparedStatement ps2 = conn.prepareStatement(insertSql)) {
                            ps2.setString(1, name);
                            ps2.setString(2, email);
                            ps2.setString(3, mobile);
                            ps2.setString(4, password); // plain text for simplicity
                            ps2.setString(5, address);
                            ps2.executeUpdate();
                            message = "Registration successful! Please login.";
                        }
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
    <title>Register - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <a href="index.jsp">Home</a>
        <a href="login.jsp">Login</a>
    </nav>
</header>

<div class="container">
    <h2>Create Account</h2>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>Name</label>
        <input type="text" name="name" required>

        <label>Email</label>
        <input type="email" name="email" required>

        <label>Mobile</label>
        <input type="text" name="mobile" required>

        <label>Password</label>
        <input type="password" name="password" required>

        <label>Address</label>
        <textarea name="address" required></textarea>

        <button type="submit">Register</button>
    </form>

    <p class="mt-1">Already registered? <a href="login.jsp">Login</a></p>
</div>
</body>
</html>
