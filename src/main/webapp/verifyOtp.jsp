<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String message = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String email = request.getParameter("email");
        String otp = request.getParameter("otp");

        if (email == null || email.trim().isEmpty() || otp == null || otp.trim().isEmpty()) {
            message = "Please provide email and OTP.";
        } else {
            try (Connection conn = DBUtil.getConnection()) {
                String sql = "SELECT id, expires_at, used FROM password_reset_otps WHERE email = ? AND otp = ? ORDER BY created_at DESC LIMIT 1";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setString(1, email);
                    ps.setString(2, otp);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            int id = rs.getInt("id");
                            java.sql.Timestamp expiresAt = rs.getTimestamp("expires_at");
                            boolean used = rs.getInt("used") == 1;

                            java.sql.Timestamp now = new java.sql.Timestamp(System.currentTimeMillis());
                            if (used) {
                                message = "This OTP was already used. Please request a new OTP.";
                            } else if (expiresAt.before(now)) {
                                message = "OTP expired. Please request a new OTP.";
                            } else {
                                // mark OTP as used
                                String upd = "UPDATE password_reset_otps SET used = 1 WHERE id = ?";
                                try (PreparedStatement ups = conn.prepareStatement(upd)) {
                                    ups.setInt(1, id);
                                    ups.executeUpdate();
                                }
                                // store email in session so resetPassword.jsp can use it
                                session.setAttribute("resetEmail", email);
                                response.sendRedirect("resetPassword.jsp");
                                return;
                            }
                        } else {
                            message = "Invalid OTP. Please check and try again.";
                        }
                    }
                }
            } catch (Exception e) {
                e.printStackTrace();
                message = "Error: " + e.getMessage();
            }
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Verify OTP - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <meta name="viewport" content="width=device-width, initial-scale=1">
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
    <h2>Verify OTP</h2>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>Registered Email</label>
        <input type="email" name="email" required>

        <label>OTP</label>
        <input type="text" name="otp" required>

        <button type="submit">Verify OTP</button>
    </form>

    <p class="mt-1">
        Didn't receive OTP? <a href="forgotPassword.jsp">Send OTP again</a>
    </p>
</div>
</body>
</html>
