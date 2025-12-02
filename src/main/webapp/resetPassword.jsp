<%@ page import="java.sql.*, com.fooddelivery.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String message = null;
    String resetEmail = (String) session.getAttribute("resetEmail");

    if (resetEmail == null) {
        // user didn't verify OTP; redirect to forgot page
        response.sendRedirect("forgotPassword.jsp");
        return;
    }

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (newPassword == null || newPassword.trim().isEmpty()) {
            message = "Please enter a new password.";
        } else if (!newPassword.equals(confirmPassword)) {
            message = "Passwords do not match.";
        } else {
            try (Connection conn = DBUtil.getConnection()) {
                String updSql = "UPDATE users SET password = ? WHERE email = ?";
                try (PreparedStatement ps = conn.prepareStatement(updSql)) {
                    ps.setString(1, newPassword); // in real apps hash this
                    ps.setString(2, resetEmail);
                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        // clear session variable
                        session.removeAttribute("resetEmail");
                        message = "Password updated successfully. You may now login.";
                    } else {
                        message = "Failed to update password. Please try again.";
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
    <title>Reset Password - Food Delivery</title>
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
    <h2>Reset Password</h2>
    <p>Enter your new password for: <b><%= resetEmail %></b></p>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>New Password</label>
        <input type="password" name="newPassword" required>

        <label>Confirm New Password</label>
        <input type="password" name="confirmPassword" required>

        <button type="submit">Update Password</button>
    </form>
</div>
</body>
</html>
