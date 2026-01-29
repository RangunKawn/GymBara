package com.gymbara.servlets;

import com.gymbara.db.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class UpdateProfileServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("user");
        
        if(username == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String formType = request.getParameter("form_type");

        try {
            Connection con = DBConnection.getConnection();
            
            if ("personal".equals(formType)) {
                int age = Integer.parseInt(request.getParameter("age"));
                String email = request.getParameter("email");
                String password = request.getParameter("password"); 
                
                String sql = "UPDATE users SET age=?, email=?, password=? WHERE username=?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setInt(1, age);
                ps.setString(2, email);
                ps.setString(3, password);
                ps.setString(4, username);
                ps.executeUpdate();
                
            } else if ("metrics".equals(formType)) {
                double weight = Double.parseDouble(request.getParameter("weight"));
                double height = Double.parseDouble(request.getParameter("height"));
                String fatStr = request.getParameter("body_fat");
                double bodyFat = (fatStr != null && !fatStr.isEmpty()) ? Double.parseDouble(fatStr) : 0.0;
                
                String sql = "UPDATE users SET weight=?, height=?, body_fat=? WHERE username=?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setDouble(1, weight);
                ps.setDouble(2, height);
                ps.setDouble(3, bodyFat);
                ps.setString(4, username);
                ps.executeUpdate();
            }
            
            response.sendRedirect("profile.jsp?status=updated");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("profile.jsp?error=failed");
        }
    }
}