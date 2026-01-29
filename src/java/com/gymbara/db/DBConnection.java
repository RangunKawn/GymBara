package com.gymbara.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    
    private static final String URL = "jdbc:derby://localhost:1527/gymbara_db"; 
    private static final String USER = "app";
    private static final String PASSWORD = "app";

    public static Connection getConnection() {
        Connection con = null;
        try {
            Class.forName("org.apache.derby.jdbc.ClientDriver");
            
            con = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("SUCCESS: Connected to the database!");
            
        } catch (ClassNotFoundException e) {
            System.out.println("ERROR: Derby Driver not found. Did you add the Library?");
            e.printStackTrace();
        } catch (SQLException e) {
            System.out.println("ERROR: Could not connect to DB. Is the server started?");
            e.printStackTrace();
        }
        return con;
    }
}