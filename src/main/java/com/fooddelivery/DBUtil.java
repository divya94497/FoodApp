package com.fooddelivery;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {

   
    private static final String URL = "jdbc:mysql://localhost:3306/food_delivery_db?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";             
    private static final String PASSWORD = "Dkukka@21"; 

    static {
        try {
            // Load MySQL JDBC driver
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    // Get a new DB connection every time we need it
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
