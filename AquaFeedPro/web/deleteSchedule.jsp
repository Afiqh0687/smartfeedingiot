<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    try {
        int scheduleId = Integer.parseInt(request.getParameter("id"));
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseSetup.getConnection();
            pstmt = conn.prepareStatement("UPDATE feeding_schedules SET is_active = FALSE WHERE schedule_id = ?");
            pstmt.setInt(1, scheduleId);
            pstmt.executeUpdate();
            
            out.println("Schedule deleted successfully");
            
        } catch (SQLException e) {
            out.println("Error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch(Exception ex) {}
        }
        
    } catch (Exception e) {
        out.println("Invalid request");
    }
%>