package com.fooddelivery;

import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.util.Base64;

public class SMSUtil {

    
    private static final boolean USE_REAL_SMS = false;

    
    private static final String ACCOUNT_SID = "YOUR_TWILIO_ACCOUNT_SID";
    private static final String AUTH_TOKEN = "YOUR_TWILIO_AUTH_TOKEN";
    private static final String FROM_NUMBER = "+1XXXXXXXXXX"; 
    
    
    public static boolean sendSms(String toNumber, String message) {
        if (!USE_REAL_SMS) {
            
            System.out.println("[SIMULATED SMS] To: " + toNumber + " Message: " + message);
            return true;
        }

        try {
            String urlStr = "https://api.twilio.com/2010-04-01/Accounts/" + ACCOUNT_SID + "/Messages.json";
            String data = "To=" + URLEncoder.encode(toNumber, "UTF-8")
                        + "&From=" + URLEncoder.encode(FROM_NUMBER, "UTF-8")
                        + "&Body=" + URLEncoder.encode(message, "UTF-8");

            URL url = new URL(urlStr);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();

            String auth = ACCOUNT_SID + ":" + AUTH_TOKEN;
            String encodedAuth = Base64.getEncoder().encodeToString(auth.getBytes("UTF-8"));
            conn.setRequestProperty("Authorization", "Basic " + encodedAuth);
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setRequestProperty("Content-Type", "application/x-www-form-urlencoded");

            byte[] out = data.getBytes("UTF-8");
            conn.setFixedLengthStreamingMode(out.length);
            conn.connect();
            try (OutputStream os = conn.getOutputStream()) {
                os.write(out);
            }

            int responseCode = conn.getResponseCode();
            // Twilio returns 201 on success; accept 200/201
            return responseCode == 201 || responseCode == 200;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
}
