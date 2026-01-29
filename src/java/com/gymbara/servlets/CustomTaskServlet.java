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

public class CustomTaskServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("user");
        if(username == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        String action = request.getParameter("action");
        String taskName = request.getParameter("taskName");

        try {
            Connection con = DBConnection.getConnection();
            
            if ("add".equals(action)) {
                String taskType = request.getParameter("taskType");
                
                if(taskType == null || taskType.isEmpty()) {
                    taskType = "Body";
                }
                
                String sql = "INSERT INTO custom_tasks (username, task_name, task_type) VALUES (?, ?, ?)";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, username);
                ps.setString(2, taskName);
                ps.setString(3, taskType);
                ps.executeUpdate();
                
            } else if ("delete".equals(action)) {
                String sql = "DELETE FROM custom_tasks WHERE username=? AND task_name=?";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setString(1, username);
                ps.setString(2, taskName);
                ps.executeUpdate();
                
                String cleanSql = "DELETE FROM daily_logs WHERE username=? AND task_name=?";
                PreparedStatement ps2 = con.prepareStatement(cleanSql);
                ps2.setString(1, username);
                ps2.setString(2, taskName);
                ps2.executeUpdate();
            }
            
            response.sendRedirect("dashboard.jsp");
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("dashboard.jsp?error=database_error");
        }
    }
}