<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    try {
        int tankId = Integer.parseInt(request.getParameter("id"));
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseSetup.getConnection();
            
            // Soft delete - set is_active to FALSE
            pstmt = conn.prepareStatement("UPDATE aquariums SET is_active = FALSE WHERE aquarium_id = ?");
            pstmt.setInt(1, tankId);
            pstmt.executeUpdate();
            
            out.println("Tank deleted successfully");
            
        } catch (SQLException e) {
            out.println("Error: " + e.getMessage());
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch(Exception ex) {}
        }
        
    } catch (Exception e) {
        out.println("Invalid request");
    }
%>