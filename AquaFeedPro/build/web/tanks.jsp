<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String loggedInUser = (String) session.getAttribute("username");
    
    // Handle add tank form submission
    if ("POST".equals(request.getMethod()) && "addTank".equals(request.getParameter("action"))) {
        String name = request.getParameter("name");
        String location = request.getParameter("location");
        String tankType = request.getParameter("tankType");
        double capacity = Double.parseDouble(request.getParameter("capacity"));
        int fishCount = Integer.parseInt(request.getParameter("fishCount"));
        double temperature = Double.parseDouble(request.getParameter("temperature"));
        
        Connection addConn = null;
        PreparedStatement addPstmt = null;
        
        try {
            addConn = DatabaseSetup.getConnection();
            String sql = "INSERT INTO aquariums (name, location, tank_type, capacity, fish_count, temperature, user_id) " +
                        "VALUES (?, ?, ?, ?, ?, ?, 1)";
            addPstmt = addConn.prepareStatement(sql);
            addPstmt.setString(1, name);
            addPstmt.setString(2, location);
            addPstmt.setString(3, tankType);
            addPstmt.setDouble(4, capacity);
            addPstmt.setInt(5, fishCount);
            addPstmt.setDouble(6, temperature);
            
            int rows = addPstmt.executeUpdate();
            if (rows > 0) {
                out.println("<script>alert('✅ Tank added successfully!'); window.location.href='tanks.jsp';</script>");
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
    <title>Fish Tanks - AquaFeed Pro</title>
    <style>
        :root {
            --sidebar-bg: #2d5a43;
            --main-bg: #f8faf9;
            --accent-green: #52c48a;
        }
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', sans-serif;
            background-color: var(--main-bg);
            display: flex;
            min-height: 100vh;
        }
        nav {
            width: 260px;
            background-color: var(--sidebar-bg);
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
        .nav-item.active { background-color: rgba(255, 255, 255, 0.15); color: white; }
        .nav-item:hover:not(.active) { background-color: rgba(255, 255, 255, 0.05); }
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
        .btn-add:hover {
            transform: translateY(-2px);
        }
        .tank-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 20px;
        }
        .tank-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
            border-left: 5px solid var(--accent-green);
            transition: transform 0.2s;
        }
        .tank-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 20px rgba(0,0,0,0.1);
        }
        .tank-card h3 { 
            color: var(--sidebar-bg); 
            margin-bottom: 15px;
            font-size: 20px;
        }
        .tank-info { 
            margin-bottom: 10px; 
            display: flex; 
            justify-content: space-between;
            padding: 8px 0;
            border-bottom: 1px solid #f0f0f0;
        }
        .tank-info label { color: #666; font-size: 14px; }
        .tank-info span { font-weight: 600; color: #333; }
        .tank-actions {
            display: flex;
            gap: 10px;
            margin-top: 15px;
        }
        .btn {
            flex: 1;
            padding: 10px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            font-size: 13px;
            transition: 0.2s;
        }
        .btn-feed { background: var(--accent-green); color: white; }
        .btn-feed:hover { background: #3da871; }
        .btn-edit { background: #4a90e2; color: white; }
        .btn-edit:hover { background: #357abd; }
        .btn-delete { background: #ff4444; color: white; padding: 10px 15px; }
        .btn-delete:hover { background: #cc0000; }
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
                <li><a href="tanks.jsp" class="nav-item active">Fish Tanks</a></li>
                <li><a href="schedule.jsp" class="nav-item">Feeding Schedule</a></li>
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
                <h1 style="margin-bottom: 5px;">🐟 Fish Tanks</h1>
                <p style="color: #666;">Manage and monitor all your aquariums</p>
            </div>
            <button class="btn-add" onclick="showAddTankModal()">
                ➕ Add New Tank
            </button>
        </div>

        <div class="tank-grid">
            <%
                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;
                int tankCount = 0;
                
                try {
                    conn = DatabaseSetup.getConnection();
                    stmt = conn.createStatement();
                    rs = stmt.executeQuery("SELECT * FROM aquariums WHERE is_active = TRUE ORDER BY aquarium_id DESC");
                    
                    while (rs.next()) {
                        tankCount++;
                        int tankId = rs.getInt("aquarium_id");
                        String tankName = rs.getString("name");
                        String tankLocation = rs.getString("location");
                        String tankType = rs.getString("tank_type");
                        double capacity = rs.getDouble("capacity");
                        int fishCount = rs.getInt("fish_count");
                        double temperature = rs.getDouble("temperature");
                        
                        out.println("<div class='tank-card'>");
                        out.println("  <h3>" + tankName + "</h3>");
                        
                        out.println("  <div class='tank-info'>");
                        out.println("    <label>Type:</label>");
                        out.println("    <span>" + tankType + "</span>");
                        out.println("  </div>");
                        
                        out.println("  <div class='tank-info'>");
                        out.println("    <label>Location:</label>");
                        out.println("    <span>" + tankLocation + "</span>");
                        out.println("  </div>");
                        
                        out.println("  <div class='tank-info'>");
                        out.println("    <label>Fish Count:</label>");
                        out.println("    <span>" + fishCount + " fish</span>");
                        out.println("  </div>");
                        
                        out.println("  <div class='tank-info'>");
                        out.println("    <label>Capacity:</label>");
                        out.println("    <span>" + capacity + " L</span>");
                        out.println("  </div>");
                        
                        out.println("  <div class='tank-info'>");
                        out.println("    <label>Temperature:</label>");
                        out.println("    <span>" + temperature + " °C</span>");
                        out.println("  </div>");
                        
                        out.println("  <div class='tank-actions'>");
                        out.println("    <button class='btn btn-feed' onclick=\"feedTank(" + tankId + ", '" + tankName.replace("'", "\\'") + "')\">🍽️ Feed</button>");
                        out.println("    <button class='btn btn-edit' onclick=\"editTank(" + tankId + ")\">✏️ Edit</button>");
                        out.println("    <button class='btn btn-delete' onclick=\"deleteTank(" + tankId + ", '" + tankName.replace("'", "\\'") + "')\">🗑️</button>");
                        out.println("  </div>");
                        out.println("</div>");
                    }
                    
                    if (tankCount == 0) {
                        out.println("<div class='empty-state' style='grid-column: 1/-1;'>");
                        out.println("  <h3>🐟 No tanks yet</h3>");
                        out.println("  <p>Click 'Add New Tank' to get started!</p>");
                        out.println("</div>");
                    }
                    
                } catch (SQLException e) {
                    out.println("<div style='grid-column: 1/-1; padding: 20px; background: white; border-radius: 15px;'>");
                    out.println("<p style='color: red;'>❌ Error loading tanks: " + e.getMessage() + "</p>");
                    out.println("</div>");
                } finally {
                    if (rs != null) try { rs.close(); } catch(Exception e) {}
                    if (stmt != null) try { stmt.close(); } catch(Exception e) {}
                }
            %>
        </div>
    </main>

    <!-- Add Tank Modal -->
    <div id="addTankModal" class="modal">
        <div class="modal-content">
            <h2>➕ Add New Tank</h2>
            <form method="POST">
                <input type="hidden" name="action" value="addTank">
                
                <div class="form-group">
                    <label>Tank Name: *</label>
                    <input type="text" name="name" required placeholder="e.g., Tropical Tank B">
                </div>
                
                <div class="form-group">
                    <label>Location: *</label>
                    <input type="text" name="location" required placeholder="e.g., Living Room">
                </div>
                
                <div class="form-group">
                    <label>Tank Type: *</label>
                    <select name="tankType" required>
                        <option value="">-- Select Type --</option>
                        <option value="Tropical">Tropical</option>
                        <option value="Marine">Marine</option>
                        <option value="Freshwater">Freshwater</option>
                        <option value="Koi">Koi</option>
                        <option value="Planted">Planted</option>
                        <option value="Reef">Reef</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label>Capacity (Liters): *</label>
                    <input type="number" name="capacity" required min="10" step="0.1" value="100" placeholder="100">
                </div>
                
                <div class="form-group">
                    <label>Fish Count: *</label>
                    <input type="number" name="fishCount" required min="0" value="0" placeholder="0">
                </div>
                
                <div class="form-group">
                    <label>Temperature (°C): *</label>
                    <input type="number" name="temperature" step="0.1" value="25.0" placeholder="25.0" required>
                </div>
                
                <button type="submit" class="btn-submit">
                    ✅ Add Tank
                </button>
                <button type="button" class="btn-cancel" onclick="hideAddTankModal()">
                    Cancel
                </button>
            </form>
        </div>
    </div>

    <script>
        function showAddTankModal() {
            document.getElementById('addTankModal').style.display = 'block';
        }
        
        function hideAddTankModal() {
            document.getElementById('addTankModal').style.display = 'none';
        }
        
        function feedTank(tankId, tankName) {
            if (confirm('Feed ' + tankName + ' now with 90g of food?')) {
                fetch('feed', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                    body: 'action=feedNow&aquariumId=' + tankId + '&amount=90'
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
        
        function editTank(tankId) {
            window.location.href = 'editTank.jsp?id=' + tankId;
        }
        
        function deleteTank(tankId, tankName) {
            if (confirm('⚠️ Are you sure you want to delete "' + tankName + '"?\n\nThis action cannot be undone!')) {
                fetch('deleteTank.jsp?id=' + tankId)
                    .then(() => {
                        alert('✅ Tank deleted successfully!');
                        location.reload();
                    })
                    .catch(error => {
                        alert('❌ Error deleting tank: ' + error);
                    });
            }
        }
        
        // Close modal when clicking outside
        window.onclick = function(event) {
            const modal = document.getElementById('addTankModal');
            if (event.target == modal) {
                hideAddTankModal();
            }
        }
    </script>
</body>
</html>