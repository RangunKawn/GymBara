package com.gymbara.servlets;

import com.gymbara.db.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Date; 
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AuthServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("register".equals(action)) {
            handleRegister(request, response);
        } else if ("login".equals(action)) {
            handleLogin(request, response);
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = request.getParameter("email");
        String user = request.getParameter("username");
        String pass = request.getParameter("password");
        
        String ageStr = request.getParameter("age");
        String weightStr = request.getParameter("weight");
        String heightStr = request.getParameter("height");
        String fatStr = request.getParameter("body_fat");

        int age = Integer.parseInt(ageStr);
        double weight = Double.parseDouble(weightStr);
        double height = Double.parseDouble(heightStr);
        double bodyFat = (fatStr != null && !fatStr.isEmpty()) ? Double.parseDouble(fatStr) : 0.0;

        try {
            Connection con = DBConnection.getConnection();
            
            String sql = "INSERT INTO users (email, username, password, age, weight, height, body_fat, total_xp, join_date) VALUES (?, ?, ?, ?, ?, ?, ?, 0, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, user);
            ps.setString(3, pass);
            ps.setInt(4, age);
            ps.setDouble(5, weight);
            ps.setDouble(6, height);
            ps.setDouble(7, bodyFat);
            ps.setDate(8, new java.sql.Date(System.currentTimeMillis()));
            
            ps.executeUpdate();
            
            response.sendRedirect("index.jsp?status=registered");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=exists");
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = request.getParameter("email");
        String pass = request.getParameter("password");

        try {
            Connection con = DBConnection.getConnection();
            String sql = "SELECT * FROM users WHERE email=? AND password=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, pass);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                HttpSession session = request.getSession();
                session.setAttribute("user", rs.getString("username")); 
                session.setAttribute("xp", rs.getInt("total_xp"));
                
                response.sendRedirect("dashboard.jsp");
            } else {
                response.sendRedirect("index.jsp?error=invalid");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}