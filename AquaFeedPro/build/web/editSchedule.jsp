<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    int scheduleId = 0;
    try {
        scheduleId = Integer.parseInt(request.getParameter("id"));
    } catch (Exception e) {
        response.sendRedirect("schedule.jsp");
        return;
    }
    
    // Handle update
    if ("POST".equals(request.getMethod())) {
        int aquariumId = Integer.parseInt(request.getParameter("aquariumId"));
        String scheduleName = request.getParameter("scheduleName");
        String feedingTime = request.getParameter("feedingTime");
        double feedAmount = Double.parseDouble(request.getParameter("feedAmount"));
        String daysOfWeek = request.getParameter("daysOfWeek");
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseSetup.getConnection();
            String sql = "UPDATE feeding_schedules SET aquarium_id=?, schedule_name=?, feeding_time=?, feed_amount=?, days_of_week=? WHERE schedule_id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, aquariumId);
            pstmt.setString(2, scheduleName);
            pstmt.setString(3, feedingTime);
            pstmt.setDouble(4, feedAmount);
            pstmt.setString(5, daysOfWeek);
            pstmt.setInt(6, scheduleId);
            
            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                response.sendRedirect("schedule.jsp?success=updated");
                return;
            }
        } catch (SQLException e) {
            out.println("<script>alert('Error: " + e.getMessage().replace("'", "\\'") + "');</script>");
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch(Exception e) {}
        }
    }
    
    // Load schedule data
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    int aquariumId = 0;
    String scheduleName = "", feedingTime = "", daysOfWeek = "";
    double feedAmount = 0;
    
    try {
        conn = DatabaseSetup.getConnection();
        pstmt = conn.prepareStatement("SELECT * FROM feeding_schedules WHERE schedule_id = ?");
        pstmt.setInt(1, scheduleId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            aquariumId = rs.getInt("aquarium_id");
            scheduleName = rs.getString("schedule_name");
            feedingTime = rs.getString("feeding_time");
            feedAmount = rs.getDouble("feed_amount");
            daysOfWeek = rs.getString("days_of_week");
        } else {
            response.sendRedirect("schedule.jsp");
            return;
        }
    } catch (SQLException e) {
        out.println("Error: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch(Exception e) {}
        if (pstmt != null) try { pstmt.close(); } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Schedule - AquaFeed Pro</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #2d5a43 0%, #52c48a 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        .container {
            background: white;
            padding: 40px;
            border-radius: 20px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
            width: 100%;
            max-width: 600px;
        }
        h1 { 
            color: #2d5a43; 
            margin-bottom: 10px;
            font-size: 28px;
        }
        .subtitle {
            color: #666;
            margin-bottom: 30px;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #333;
        }
        .form-group input,
        .form-group select {
            width: 100%;
            padding: 12px;
            border: 2px solid #ddd;
            border-radius: 8px;
            font-size: 14px;
            transition: border 0.3s;
        }
        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #52c48a;
        }
        .btn-group {
            display: flex;
            gap: 10px;
            margin-top: 30px;
        }
        .btn {
            flex: 1;
            padding: 14px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            font-size: 16px;
            transition: transform 0.2s;
            text-align: center;
            text-decoration: none;
        }
        .btn:hover {
            transform: translateY(-2px);
        }
        .btn-save { 
            background: linear-gradient(135deg, #2d5a43 0%, #52c48a 100%);
            color: white; 
        }
        .btn-cancel { 
            background: #e0e0e0;
            color: #333;
        }
        .required {
            color: red;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1>✏️ Edit Schedule</h1>
        <p class="subtitle">Update feeding schedule information</p>
        
        <form method="POST">
            <div class="form-group">
                <label>Select Tank: <span class="required">*</span></label>
                <select name="aquariumId" required>
                    <%
                        Connection tankConn = null;
                        Statement tankStmt = null;
                        ResultSet tankRs = null;
                        
                        try {
                            tankConn = DatabaseSetup.getConnection();
                            tankStmt = tankConn.createStatement();
                            tankRs = tankStmt.executeQuery("SELECT aquarium_id, name FROM aquariums WHERE is_active = TRUE");
                            
                            while (tankRs.next()) {
                                int tankId = tankRs.getInt("aquarium_id");
                                String tankName = tankRs.getString("name");
                                String selected = (tankId == aquariumId) ? "selected" : "";
                                out.println("<option value='" + tankId + "' " + selected + ">" + tankName + "</option>");
                            }
                            
                        } catch (SQLException e) {
                            out.println("<option>Error loading tanks</option>");
                        } finally {
                            if (tankRs != null) try { tankRs.close(); } catch(Exception e) {}
                            if (tankStmt != null) try { tankStmt.close(); } catch(Exception e) {}
                        }
                    %>
                </select>
            </div>
            
            <div class="form-group">
                <label>Schedule Name: <span class="required">*</span></label>
                <input type="text" name="scheduleName" value="<%= scheduleName %>" required>
            </div>
            
            <div class="form-group">
                <label>Feeding Time: <span class="required">*</span></label>
                <input type="time" name="feedingTime" value="<%= feedingTime %>" required>
            </div>
            
            <div class="form-group">
                <label>Feed Amount (grams): <span class="required">*</span></label>
                <input type="number" name="feedAmount" value="<%= feedAmount %>" step="0.1" min="10" required>
            </div>
            
            <div class="form-group">
                <label>Days of Week: <span class="required">*</span></label>
                <input type="text" name="daysOfWeek" value="<%= daysOfWeek %>" required>
                <small style="color: #666; font-size: 12px;">Comma-separated (e.g., Mon,Wed,Fri)</small>
            </div>
            
            <div class="btn-group">
                <button type="submit" class="btn btn-save">💾 Save Changes</button>
                <a href="schedule.jsp" class="btn btn-cancel">Cancel</a>
            </div>
        </form>
    </div>
</body>
</html>