<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String loggedInUser = (String) session.getAttribute("username");
    
    // Handle add schedule form submission
    if ("POST".equals(request.getMethod()) && "addSchedule".equals(request.getParameter("action"))) {
        int aquariumId = Integer.parseInt(request.getParameter("aquariumId"));
        String scheduleName = request.getParameter("scheduleName");
        String feedingTime = request.getParameter("feedingTime");
        double feedAmount = Double.parseDouble(request.getParameter("feedAmount"));
        String daysOfWeek = request.getParameter("daysOfWeek");
        
        Connection addConn = null;
        PreparedStatement addPstmt = null;
        
        try {
            addConn = DatabaseSetup.getConnection();
            String sql = "INSERT INTO feeding_schedules (aquarium_id, schedule_name, feeding_time, feed_amount, days_of_week) " +
                        "VALUES (?, ?, ?, ?, ?)";
            addPstmt = addConn.prepareStatement(sql);
            addPstmt.setInt(1, aquariumId);
            addPstmt.setString(2, scheduleName);
            addPstmt.setString(3, feedingTime);
            addPstmt.setDouble(4, feedAmount);
            addPstmt.setString(5, daysOfWeek);
            
            int rows = addPstmt.executeUpdate();
            if (rows > 0) {
                out.println("<script>alert('✅ Schedule added successfully!'); window.location.href='schedule.jsp';</script>");
            }
        } catch (SQLException e) {
            out.println("<script>alert('❌ Error: " + e.getMessage().replace("'", "\\'") + "');</script>");
        } finally {
            if (addPstmt != null) try { addPstmt.close(); } catch(Exception e) {}
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Feeding Schedule - AquaFeed Pro</title>
    <style>
        :root {
            --sidebar-bg: #2d5a43;
            --main-bg: #f8faf9;
            --accent-green: #52c48a;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', sans-serif;
            background: var(--main-bg);
            display: flex;
            min-height: 100vh;
        }
        nav {
            width: 260px;
            background: var(--sidebar-bg);
            color: white;
            padding: 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: fixed;
            height: 100vh;
        }
        .logo-section { text-align: center; margin-bottom: 40px; }
        .nav-links { list-style: none; padding: 0; }
        .nav-item {
            text-decoration: none;
            color: rgba(255,255,255,0.7);
            display: block;
            padding: 15px 20px;
            border-radius: 12px;
            margin-bottom: 8px;
            transition: 0.3s;
        }
        .nav-item.active { background: rgba(255, 255, 255, 0.15); color: white; }
        .nav-item:hover:not(.active) { background: rgba(255, 255, 255, 0.05); }
        main { flex: 1; padding: 40px; margin-left: 260px; overflow-y: auto; }
        .header-actions {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        .btn-add {
            background: var(--accent-green);
            color: white;
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            font-size: 14px;
            transition: transform 0.2s;
        }
        .btn-add:hover { transform: translateY(-2px); }
        .schedule-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 15px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
            transition: transform 0.2s;
        }
        .schedule-card:hover {
            transform: translateY(-3px);
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        .schedule-info h3 { color: var(--sidebar-bg); margin-bottom: 8px; font-size: 20px; }
        .schedule-info p { color: #666; font-size: 14px; margin-bottom: 5px; }
        .schedule-actions {
            display: flex;
            gap: 10px;
        }
        .btn { 
            padding: 10px 20px; 
            border: none; 
            border-radius: 8px; 
            cursor: pointer; 
            font-weight: 600;
            transition: 0.2s;
            font-size: 13px;
        }
        .btn:hover { transform: translateY(-2px); }
        .btn-feed { background: var(--accent-green); color: white; }
        .btn-edit { background: #4a90e2; color: white; }
        .btn-delete { background: #ff4444; color: white; }
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            overflow-y: auto;
        }
        .modal-content {
            position: relative;
            background: white;
            margin: 50px auto;
            padding: 30px;
            border-radius: 15px;
            width: 90%;
            max-width: 500px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
        }
        .modal-content h2 {
            margin-bottom: 25px;
            color: var(--sidebar-bg);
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
            border-color: var(--accent-green);
        }
        .btn-submit {
            width: 100%;
            padding: 14px;
            background: var(--accent-green);
            color: white;
            border: none;
            border-radius: 8px;
            font-weight: bold;
            cursor: pointer;
            font-size: 16px;
        }
        .btn-cancel {
            width: 100%;
            padding: 12px;
            margin-top: 10px;
            background: #e0e0e0;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
        }
        .user-profile a {
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            font-size: 11px;
        }
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            background: white;
            border-radius: 15px;
        }
        .empty-state h3 {
            color: #666;
            margin-bottom: 10px;
        }
        .checkbox-group {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 10px;
        }
        .checkbox-item {
            display: flex;
            align-items: center;
        }
        .checkbox-item input {
            width: auto;
            margin-right: 8px;
        }
    </style>
</head>
<body>
    <nav>
        <div>
            <div class="logo-section">
                <h3>AquaFeed Pro</h3>
                <small style="opacity: 0.6;">Smart Feeding System</small>
            </div>
            <ul class="nav-links">
                <li><a href="index.jsp" class="nav-item">Dashboard</a></li>
                <li><a href="tanks.jsp" class="nav-item">Fish Tanks</a></li>
                <li><a href="schedule.jsp" class="nav-item active">Feeding Schedule</a></li>
                <li><a href="analytics.jsp" class="nav-item">Analytics</a></li>
                <li><a href="camera.jsp" class="nav-item">Camera Feed</a></li>
                <li><a href="settings.jsp" class="nav-item">Settings</a></li>
            </ul>
        </div>
        <div class="user-profile" style="font-size: 0.8em; opacity: 0.9;">
            <p><strong><%= loggedInUser %></strong><br>
            <small>Premium Account</small><br>
            <a href="logout.jsp">Logout</a></p>
        </div>
    </nav>

    <main>
        <div class="header-actions">
            <div>
                <h1 style="margin-bottom: 5px;">📅 Feeding Schedule</h1>
                <p style="color: #666;">Automated feeding times for your tanks</p>
            </div>
            <button class="btn-add" onclick="showAddScheduleModal()">
                ➕ Add New Schedule
            </button>
        </div>

        <%
            Connection conn = null;
            Statement stmt = null;
            ResultSet rs = null;
            int scheduleCount = 0;
            
            try {
                conn = DatabaseSetup.getConnection();
                stmt = conn.createStatement();
                
                String sql = "SELECT fs.*, a.name as tank_name " +
                            "FROM feeding_schedules fs " +
                            "JOIN aquariums a ON fs.aquarium_id = a.aquarium_id " +
                            "WHERE fs.is_active = TRUE " +
                            "ORDER BY fs.feeding_time";
                
                rs = stmt.executeQuery(sql);
                
                while (rs.next()) {
                    scheduleCount++;
                    int scheduleId = rs.getInt("schedule_id");
                    int aquariumId = rs.getInt("aquarium_id");
                    String tankName = rs.getString("tank_name");
                    String scheduleName = rs.getString("schedule_name");
                    String feedingTime = rs.getString("feeding_time");
                    double feedAmount = rs.getDouble("feed_amount");
                    String daysOfWeek = rs.getString("days_of_week");
                    
                    out.println("<div class='schedule-card'>");
                    out.println("  <div class='schedule-info'>");
                    out.println("    <h3>" + tankName + " - " + scheduleName + "</h3>");
                    out.println("    <p>🕐 <strong>Time:</strong> " + feedingTime + "</p>");
                    out.println("    <p>📦 <strong>Amount:</strong> " + feedAmount + "g</p>");
                    out.println("    <p>📅 <strong>Days:</strong> " + daysOfWeek + "</p>");
                    out.println("  </div>");
                    out.println("  <div class='schedule-actions'>");
                    out.println("    <button class='btn btn-feed' onclick='feedNow(" + aquariumId + ", \"" + tankName.replace("\"", "\\\"") + "\", " + feedAmount + ")'>🍽️ Feed Now</button>");
                    out.println("    <button class='btn btn-edit' onclick='editSchedule(" + scheduleId + ")'>✏️ Edit</button>");
                    out.println("    <button class='btn btn-delete' onclick='deleteSchedule(" + scheduleId + ", \"" + tankName.replace("\"", "\\\"") + "\")'>🗑️ Delete</button>");
                    out.println("  </div>");
                    out.println("</div>");
                }
                
                if (scheduleCount == 0) {
                    out.println("<div class='empty-state'>");
                    out.println("  <h3>📅 No schedules yet</h3>");
                    out.println("  <p>Click 'Add New Schedule' to create your first automated feeding schedule!</p>");
                    out.println("</div>");
                }
                
            } catch (SQLException e) {
                out.println("<p style='color: red;'>Error: " + e.getMessage() + "</p>");
            } finally {
                if (rs != null) try { rs.close(); } catch(Exception e) {}
                if (stmt != null) try { stmt.close(); } catch(Exception e) {}
            }
        %>
    </main>

    <!-- Add Schedule Modal -->
    <div id="addScheduleModal" class="modal">
        <div class="modal-content">
            <h2>➕ Add New Schedule</h2>
            <form method="POST">
                <input type="hidden" name="action" value="addSchedule">
                
                <div class="form-group">
                    <label>Select Tank: *</label>
                    <select name="aquariumId" required>
                        <option value="">-- Choose a tank --</option>
                        <%
                            Connection tankConn = null;
                            Statement tankStmt = null;
                            ResultSet tankRs = null;
                            
                            try {
                                tankConn = DatabaseSetup.getConnection();
                                tankStmt = tankConn.createStatement();
                                tankRs = tankStmt.executeQuery("SELECT aquarium_id, name FROM aquariums WHERE is_active = TRUE");
                                
                                while (tankRs.next()) {
                                    out.println("<option value='" + tankRs.getInt("aquarium_id") + "'>" + tankRs.getString("name") + "</option>");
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
                    <label>Schedule Name: *</label>
                    <input type="text" name="scheduleName" required placeholder="e.g., Morning Feed">
                </div>
                
                <div class="form-group">
                    <label>Feeding Time: *</label>
                    <input type="time" name="feedingTime" required value="08:00">
                </div>
                
                <div class="form-group">
                    <label>Feed Amount (grams): *</label>
                    <input type="number" name="feedAmount" required min="10" step="0.1" value="90" placeholder="90">
                </div>
                
                <div class="form-group">
                    <label>Days of Week: *</label>
                    <input type="text" name="daysOfWeek" required value="Mon,Tue,Wed,Thu,Fri,Sat,Sun" placeholder="Mon,Tue,Wed,Thu,Fri,Sat,Sun">
                    <small style="color: #666; font-size: 12px;">Comma-separated (e.g., Mon,Wed,Fri)</small>
                </div>
                
                <button type="submit" class="btn-submit">
                    ✅ Add Schedule
                </button>
                <button type="button" class="btn-cancel" onclick="hideAddScheduleModal()">
                    Cancel
                </button>
            </form>
        </div>
    </div>

    <script>
        function showAddScheduleModal() {
            document.getElementById('addScheduleModal').style.display = 'block';
        }
        
        function hideAddScheduleModal() {
            document.getElementById('addScheduleModal').style.display = 'none';
        }
        
        function feedNow(aquariumId, tankName, amount) {
            if (confirm('🍽️ Feed ' + tankName + ' now with ' + amount + 'g of food?')) {
                fetch('feed', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: 'action=feedNow&aquariumId=' + aquariumId + '&amount=' + amount
                })
                .then(response => response.json())
                .then(data => {
                    if (data.success) {
                        alert('✅ ' + data.message);
                        location.reload();
                    } else {
                        alert('❌ ' + data.message);
                    }
                })
                .catch(error => {
                    alert('❌ Error: ' + error);
                });
            }
        }
        
        function editSchedule(scheduleId) {
            window.location.href = 'editSchedule.jsp?id=' + scheduleId;
        }
        
        function deleteSchedule(scheduleId, tankName) {
            if (confirm('⚠️ Delete schedule for ' + tankName + '?\n\nThis action cannot be undone!')) {
                fetch('deleteSchedule.jsp?id=' + scheduleId)
                    .then(() => {
                        alert('✅ Schedule deleted successfully!');
                        location.reload();
                    })
                    .catch(error => {
                        alert('❌ Error: ' + error);
                    });
            }
        }
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('addScheduleModal');
            if (event.target == modal) {
                hideAddScheduleModal();
            }
        }
    </script>
</body>
</html>