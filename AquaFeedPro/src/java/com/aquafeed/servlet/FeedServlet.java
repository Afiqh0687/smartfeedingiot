package com.aquafeed.servlet;

import com.aquafeed.database.DatabaseSetup;
import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet(name = "FeedServlet", urlPatterns = {"/feed"})
public class FeedServlet extends HttpServlet {
    
    private static final String ESP32_IP = "192.168.1.100"; // Change to your ESP32 IP
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String action = request.getParameter("action");
        
        if ("feedNow".equals(action)) {
            feedNow(request, response);
        }
    }
    
    private void feedNow(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        
        int aquariumId = Integer.parseInt(request.getParameter("aquariumId"));
        double amount = Double.parseDouble(request.getParameter("amount"));
        
        System.out.println("🍽️ Manual feeding triggered for aquarium " + aquariumId);
        
        // Log to database
        boolean success = logFeeding(aquariumId, amount);
        
        // Send JSON response
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        out.println("{");
        out.println("  \"success\": " + success + ",");
        out.println("  \"message\": \"" + (success ? "Feeding completed successfully!" : "Feeding failed") + "\",");
        out.println("  \"aquariumId\": " + aquariumId + ",");
        out.println("  \"amount\": " + amount);
        out.println("}");
        
        out.close();
    }
    
    private boolean logFeeding(int aquariumId, double amount) {
        try {
            Connection conn = DatabaseSetup.getConnection();
            
            String sql = "INSERT INTO feeding_activities " +
                        "(aquarium_id, feed_amount, feed_type, feed_status, triggered_by) " +
                        "VALUES (?, ?, 'Manual', 'Success', 'User')";
            
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, aquariumId);
            pstmt.setDouble(2, amount);
            
            int rows = pstmt.executeUpdate();
            pstmt.close();
            
            System.out.println("✅ Feeding logged to database");
            return rows > 0;
            
        } catch (SQLException e) {
            System.err.println("❌ Error logging feeding: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}