<%@ page import="java.sql.*, java.util.*, com.fooddelivery.DBUtil, com.fooddelivery.SMSUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String message = null;

    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String email = request.getParameter("email");
        if (email == null || email.trim().isEmpty()) {
            message = "Please enter your registered email.";
        } else {
            try (Connection conn = DBUtil.getConnection()) {
                // 1) look up user's mobile by email
                String userSql = "SELECT mobile FROM users WHERE email = ?";
                String mobile = null;
                try (PreparedStatement ups = conn.prepareStatement(userSql)) {
                    ups.setString(1, email);
                    try (ResultSet urs = ups.executeQuery()) {
                        if (urs.next()) {
                            mobile = urs.getString("mobile");
                        }
                    }
                }

                if (mobile == null || mobile.trim().isEmpty()) {
                    message = "No user found with this email. Please check or register.";
                } else {
                    // 2) generate 6-digit OTP
                    Random rnd = new Random();
                    int otpInt = 100000 + rnd.nextInt(900000);
                    String otp = String.valueOf(otpInt);

                    // 3) expiry: now + 5 minutes
                    Calendar cal = Calendar.getInstance();
                    cal.add(Calendar.MINUTE, 5);
                    java.sql.Timestamp expiresAt = new java.sql.Timestamp(cal.getTimeInMillis());

                    // 4) insert into password_reset_otps
                    String insertSql = "INSERT INTO password_reset_otps (email, otp, expires_at) VALUES (?, ?, ?)";
                    try (PreparedStatement ins = conn.prepareStatement(insertSql)) {
                        ins.setString(1, email);
                        ins.setString(2, otp);
                        ins.setTimestamp(3, expiresAt);
                        ins.executeUpdate();
                    }

                    // 5) send OTP via SMSUtil (simulated or real)
                    String smsText = "Your OTP for FoodDeliveryApp password reset is: " + otp + ". It expires in 5 minutes.";
                    boolean sent = SMSUtil.sendSms(mobile, smsText);

                    if (sent) {
                        message = "OTP sent to your registered mobile number. Please check your phone.";
                    } else {
                        message = "Failed to send OTP via SMS. Check server logs or SMS configuration.";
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
    <title>Forgot Password - Food Delivery</title>
    <link rel="stylesheet" href="assets/css/style.css">
    <meta name="viewport" content="width=device-width, initial-scale=1">
</head>
<body>
<header>
    <h1>Welcome to Charm's food app💖</h1>
    <nav>
        <a href="index.jsp">Home</a>
        <a href="login.jsp">Login</a>
        <a href="register.jsp">Register</a>
    </nav>
</header>

<div class="container">
    <h2>Reset Password</h2>
    <p>Enter your registered email. An OTP will be sent to your mobile.</p>

    <% if (message != null) { %>
        <p><b><%= message %></b></p>
    <% } %>

    <form method="post">
        <label>Registered Email</label>
        <input type="email" name="email" required>
        <button type="submit">Send OTP</button>
    </form>

    <p class="mt-1">
        Already have OTP? <a href="verifyOtp.jsp">Verify OTP</a>
    </p>
</div>
</body>
</html>
