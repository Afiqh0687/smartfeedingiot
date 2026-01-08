<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    int tankId = 0;
    try {
        tankId = Integer.parseInt(request.getParameter("id"));
    } catch (Exception e) {
        response.sendRedirect("tanks.jsp");
        return;
    }
    
    // Handle update
    if ("POST".equals(request.getMethod())) {
        String name = request.getParameter("name");
        String location = request.getParameter("location");
        String tankType = request.getParameter("tankType");
        double capacity = Double.parseDouble(request.getParameter("capacity"));
        int fishCount = Integer.parseInt(request.getParameter("fishCount"));
        double temperature = Double.parseDouble(request.getParameter("temperature"));
        
        Connection conn = null;
        PreparedStatement pstmt = null;
        
        try {
            conn = DatabaseSetup.getConnection();
            String sql = "UPDATE aquariums SET name=?, location=?, tank_type=?, capacity=?, fish_count=?, temperature=? WHERE aquarium_id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setString(2, location);
            pstmt.setString(3, tankType);
            pstmt.setDouble(4, capacity);
            pstmt.setInt(5, fishCount);
            pstmt.setDouble(6, temperature);
            pstmt.setInt(7, tankId);
            
            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                response.sendRedirect("tanks.jsp?success=updated");
                return;
            }
        } catch (SQLException e) {
            out.println("<script>alert('Error: " + e.getMessage().replace("'", "\\'") + "');</script>");
        } finally {
            if (pstmt != null) try { pstmt.close(); } catch(Exception e) {}
        }
    }
    
    // Load tank data
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    
    String name = "", location = "", tankType = "";
    double capacity = 0, temperature = 0;
    int fishCount = 0;
    
    try {
        conn = DatabaseSetup.getConnection();
        pstmt = conn.prepareStatement("SELECT * FROM aquariums WHERE aquarium_id = ?");
        pstmt.setInt(1, tankId);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            name = rs.getString("name");
            location = rs.getString("location");
            tankType = rs.getString("tank_type");
            capacity = rs.getDouble("capacity");
            fishCount = rs.getInt("fish_count");
            temperature = rs.getDouble("temperature");
        } else {
            response.sendRedirect("tanks.jsp");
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
    <title>Edit Tank - AquaFeed Pro</title>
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
        <h1>✏️ Edit Tank</h1>
        <p class="subtitle">Update tank information</p>
        
        <form method="POST">
            <div class="form-group">
                <label>Tank Name: <span class="required">*</span></label>
                <input type="text" name="name" value="<%= name %>" required>
            </div>
            
            <div class="form-group">
                <label>Location: <span class="required">*</span></label>
                <input type="text" name="location" value="<%= location %>" required>
            </div>
            
            <div class="form-group">
                <label>Tank Type: <span class="required">*</span></label>
                <select name="tankType" required>
                    <option value="Tropical" <%= "Tropical".equals(tankType) ? "selected" : "" %>>Tropical</option>
                    <option value="Marine" <%= "Marine".equals(tankType) ? "selected" : "" %>>Marine</option>
                    <option value="Freshwater" <%= "Freshwater".equals(tankType) ? "selected" : "" %>>Freshwater</option>
                    <option value="Koi" <%= "Koi".equals(tankType) ? "selected" : "" %>>Koi</option>
                    <option value="Planted" <%= "Planted".equals(tankType) ? "selected" : "" %>>Planted</option>
                    <option value="Reef" <%= "Reef".equals(tankType) ? "selected" : "" %>>Reef</option>
                </select>
            </div>
            
            <div class="form-group">
                <label>Capacity (Liters): <span class="required">*</span></label>
                <input type="number" name="capacity" value="<%= capacity %>" step="0.1" min="10" required>
            </div>
            
            <div class="form-group">
                <label>Fish Count: <span class="required">*</span></label>
                <input type="number" name="fishCount" value="<%= fishCount %>" min="0" required>
            </div>
            
            <div class="form-group">
                <label>Temperature (°C): <span class="required">*</span></label>
                <input type="number" name="temperature" value="<%= temperature %>" step="0.1" required>
            </div>
            
            <div class="btn-group">
                <button type="submit" class="btn btn-save">💾 Save Changes</button>
                <a href="tanks.jsp" class="btn btn-cancel">Cancel</a>
            </div>
        </form>
    </div>
</body>
</html>