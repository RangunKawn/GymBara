package com.gymbara.servlets;

import com.gymbara.db.DBConnection;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class TaskServlet extends HttpServlet {

    private String getRankName(int xp) {
        if (xp >= 50000) return "Beast";
        if (xp >= 20000) return "Pro";
        if (xp >= 5000) return "Gymrat";
        if (xp >= 1000) return "Amateur";
        return "Newbie";
    }

    private String getRankImg(int xp) {
        if (xp >= 50000) return "beast.png";
        if (xp >= 20000) return "pro.png";
        if (xp >= 5000) return "gymrat.png";
        if (xp >= 1000) return "amateur.png";
        return "newbie.png";
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("user");
        if(username == null) return;

        String taskName = request.getParameter("taskName");
        int baseXP = Integer.parseInt(request.getParameter("xp")); 
        String action = request.getParameter("action");

        try {
            Connection con = DBConnection.getConnection();
            
            int oldXP = 0;
            int currentStreak = 0;
            java.sql.Date lastActivityDate = null;
            
            PreparedStatement ps1 = con.prepareStatement("SELECT total_xp, current_streak, last_activity_date FROM users WHERE username=?");
            ps1.setString(1, username);
            ResultSet rs1 = ps1.executeQuery();
            if (rs1.next()) {
                oldXP = rs1.getInt("total_xp");
                currentStreak = rs1.getInt("current_streak");
                lastActivityDate = rs1.getDate("last_activity_date");
            }

            if ("check".equals(action)) {
                LocalDate today = LocalDate.now();
                LocalDate lastActive = (lastActivityDate != null) ? lastActivityDate.toLocalDate() : null;
                
                if (lastActive == null) {
                    currentStreak = 1;
                } else if (lastActive.isEqual(today.minusDays(1))) {
                    currentStreak++;
                } else if (lastActive.isBefore(today.minusDays(1))) {
                    currentStreak = 1;
                } 
                
                int bonusXP = currentStreak * 5;
                int totalReward = baseXP + bonusXP;

                PreparedStatement psUp = con.prepareStatement("UPDATE users SET total_xp = total_xp + ?, current_streak = ?, last_activity_date = CURRENT_DATE WHERE username=?");
                psUp.setInt(1, totalReward);
                psUp.setInt(2, currentStreak);
                psUp.setString(3, username);
                psUp.executeUpdate();
                
                PreparedStatement psLog = con.prepareStatement("INSERT INTO daily_logs (username, task_name, log_date, xp_gained) VALUES (?, ?, CURRENT_DATE, ?)");
                psLog.setString(1, username);
                psLog.setString(2, taskName);
                psLog.setInt(3, totalReward); 
                psLog.executeUpdate();
                
            } else if ("uncheck".equals(action)) {
                int xpToDeduct = baseXP; 
                
                PreparedStatement psGetLog = con.prepareStatement("SELECT xp_gained FROM daily_logs WHERE username=? AND task_name=? AND log_date=CURRENT_DATE");
                psGetLog.setString(1, username);
                psGetLog.setString(2, taskName);
                ResultSet rsLog = psGetLog.executeQuery();
                if(rsLog.next()) {
                    xpToDeduct = rsLog.getInt("xp_gained");
                }

                PreparedStatement psDown = con.prepareStatement("UPDATE users SET total_xp = total_xp - ? WHERE username=?");
                psDown.setInt(1, xpToDeduct);
                psDown.setString(2, username);
                psDown.executeUpdate();
                
                PreparedStatement psDel = con.prepareStatement("DELETE FROM daily_logs WHERE username=? AND task_name=? AND log_date=CURRENT_DATE");
                psDel.setString(1, username);
                psDel.setString(2, taskName);
                psDel.executeUpdate();
            }

            int newXP = 0;
            PreparedStatement ps2 = con.prepareStatement("SELECT total_xp FROM users WHERE username=?");
            ps2.setString(1, username);
            ResultSet rs2 = ps2.executeQuery();
            if (rs2.next()) newXP = rs2.getInt("total_xp");

            int oldLevel = 1 + (oldXP / 500);
            int newLevel = 1 + (newXP / 500);
            
            String oldRank = getRankName(oldXP);
            String newRank = getRankName(newXP);
            String newRankImg = getRankImg(newXP);

            boolean levelUp = newLevel > oldLevel;
            boolean rankUp = !newRank.equals(oldRank) && (newXP > oldXP);

            String json = "{";
            json += "\"xp\": " + newXP + ",";
            json += "\"streak\": " + currentStreak + ",";
            json += "\"levelUp\": " + levelUp + ",";
            json += "\"newLevel\": " + newLevel + ",";
            json += "\"rankUp\": " + rankUp + ",";
            json += "\"newRank\": \"" + newRank + "\",";
            json += "\"rankImg\": \"" + newRankImg + "\"";
            json += "}";
            
            out.print(json);
            
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}