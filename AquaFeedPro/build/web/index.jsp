<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String loggedInUser = (String) session.getAttribute("username");
    
    // Initialize database
    DatabaseSetup.createTables();
    
    // Get statistics
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;
    
    int totalFish = 0;
    String nextFeeding = "No scheduled feeding";
    String nextTank = "";
    int minutesUntil = 0;
    
    try {
        conn = DatabaseSetup.getConnection();
        stmt = conn.createStatement();
        
        rs = stmt.executeQuery("SELECT SUM(fish_count) FROM aquariums WHERE is_active = TRUE");
        if (rs.next()) totalFish = rs.getInt(1);
        rs.close();
        
        rs = stmt.executeQuery(
            "SELECT a.name, fs.feeding_time FROM feeding_schedules fs " +
            "JOIN aquariums a ON fs.aquarium_id = a.aquarium_id " +
            "WHERE fs.is_active = TRUE ORDER BY fs.feeding_time LIMIT 1"
        );
        if (rs.next()) {
            nextTank = rs.getString("name");
            nextFeeding = rs.getString("feeding_time");
            minutesUntil = 45;
        }
        rs.close();
        
    } catch (SQLException e) {
        e.printStackTrace();
    } finally {
        if (rs != null) try { rs.close(); } catch(Exception e) {}
        if (stmt != null) try { stmt.close(); } catch(Exception e) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AquaFeed Pro Dashboard</title>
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
        .nav-item.active {
            background-color: rgba(255, 255, 255, 0.15);
            color: white;
        }
        .nav-item:hover:not(.active) { background-color: rgba(255, 255, 255, 0.05); }
        main { flex: 1; padding: 40px; margin-left: 260px; overflow-y: auto; }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }
        .card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.02);
            border: 1px solid #eee;
        }
        .stat-card { border-left: 5px solid var(--accent-green); }
        .alert {
            padding: 15px;
            border-radius: 10px;
            margin-bottom: 10px;
            display: flex;
            align-items: center;
        }
        .alert-warning { background: #fff9e6; border: 1px solid #ffeeba; color: #856404; }
        .alert-success { background: #e6f9f0; border: 1px solid #b7ebcf; color: #155724; }
        .btn-feed {
            background-color: var(--accent-green);
            color: white;
            border: none;
            padding: 10px 20px;
            border-radius: 8px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
        }
        .btn-feed:hover { background-color: #3da871; transform: scale(1.05); }
        .btn-skip {
            background: none;
            border: 1px solid #ccc;
            padding: 10px 15px;
            border-radius: 8px;
            margin-right: 10px;
            cursor: pointer;
        }
        .chart-container {
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            height: 200px;
            padding-top: 20px;
        }
        .bar {
            width: 10%;
            background: #9d70ff;
            border-radius: 5px 5px 0 0;
        }
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
        }
        .modal-content {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%,-50%);
            background: white;
            padding: 30px;
            border-radius: 15px;
            width: 90%;
            max-width: 400px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.2);
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
        }
        .form-group select,
        .form-group input {
            width: 100%;
            padding: 10px;
            border-radius: 8px;
            border: 1px solid #ddd;
            font-size: 14px;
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
        .user-profile a:hover {
            color: white;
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
                <li><a href="index.jsp" class="nav-item active">Dashboard</a></li>
                <li><a href="tanks.jsp" class="nav-item">Fish Tanks</a></li>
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
        <div class="header">
            <div>
                <h1>Welcome to AquaFeed Pro! 🐟</h1>
                <p>Monitor your fish feeding and aquarium health</p>
            </div>
            <span style="color: green; font-size: 0.9em;">● All systems active</span>
        </div>

        <div class="card stat-card">
            <small>Total Fish</small>
            <h2 style="margin: 5px 0;"><%= totalFish %></h2>
            <small style="color: green;">↑ +3 this month</small>
        </div>

        <div class="card" style="display: flex; justify-content: space-between; align-items: center;">
            <div>
                <strong>Next Feeding</strong><br>
                <small><%= nextTank.isEmpty() ? "No scheduled feeding" : nextTank + " - " + nextFeeding + " (in " + minutesUntil + " minutes)" %></small>
            </div>
            <div>
                <button class="btn-skip">Skip</button>
                <button class="btn-feed" onclick="openFeedModal()">Feed Now</button>
            </div>
        </div>

        <h3>Recent Alerts</h3>
        <%
            Connection alertConn = null;
            Statement alertStmt = null;
            ResultSet alertRs = null;
            
            try {
                alertConn = DatabaseSetup.getConnection();
                alertStmt = alertConn.createStatement();
                
                alertRs = alertStmt.executeQuery(
                    "SELECT a.name, sr.sensor_value FROM sensor_readings sr " +
                    "JOIN aquariums a ON sr.aquarium_id = a.aquarium_id " +
                    "WHERE sr.sensor_type = 'Temperature' AND sr.status = 'Warning' " +
                    "ORDER BY sr.timestamp DESC LIMIT 1"
                );
                
                if (alertRs.next()) {
                    out.println("<div class='alert alert-warning'>");
                    out.println("⚠️ <strong>Temperature Alert - " + alertRs.getString("name") + ":</strong> ");
                    out.println("Temperature dropped to " + alertRs.getDouble("sensor_value") + "°C. Recommended: 20-24°C");
                    out.println("</div>");
                }
                alertRs.close();
                
                alertRs = alertStmt.executeQuery(
                    "SELECT a.name FROM feeding_activities fa " +
                    "JOIN aquariums a ON fa.aquarium_id = a.aquarium_id " +
                    "WHERE fa.feed_status = 'Success' " +
                    "ORDER BY fa.feeding_time DESC LIMIT 1"
                );
                
                if (alertRs.next()) {
                    out.println("<div class='alert alert-success'>");
                    out.println("✅ <strong>Feeding Completed - " + alertRs.getString("name") + ":</strong> ");
                    out.println("Automated feeding successful.");
                    out.println("</div>");
                }
                
            } catch (SQLException e) {
                out.println("<div class='alert alert-warning'>⚠️ Unable to load recent alerts</div>");
            } finally {
                if (alertRs != null) try { alertRs.close(); } catch(Exception e) {}
                if (alertStmt != null) try { alertStmt.close(); } catch(Exception e) {}
            }
        %>

        <div class="card">
            <div style="display: flex; justify-content: space-between;">
                <strong>Weekly Food Consumption</strong>
                <span style="color: #9d70ff; font-weight: bold;">1,947g Total</span>
            </div>
            <div class="chart-container">
                <div class="bar" style="height: 80%;"></div>
                <div class="bar" style="height: 85%;"></div>
                <div class="bar" style="height: 75%;"></div>
                <div class="bar" style="height: 90%;"></div>
                <div class="bar" style="height: 82%;"></div>
                <div class="bar" style="height: 78%;"></div>
                <div class="bar" style="height: 70%;"></div>
            </div>
        </div>
    </main>

    <div id="feedModal" class="modal">
        <div class="modal-content">
            <h2 style="margin-bottom: 20px; color: #2d5a43;">🍽️ Manual Feeding</h2>
            <form id="feedForm">
                <div class="form-group">
                    <label>Select Tank:</label>
                    <select id="aquariumId" name="aquariumId" required>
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
                    <label>Feed Amount (grams):</label>
                    <input type="number" id="amount" name="amount" value="90" min="10" max="200" required>
                </div>
                
                <button type="submit" class="btn-feed" style="width:100%; padding:12px;">
                    Release Food Now
                </button>
                <button type="button" class="btn-cancel" onclick="closeFeedModal()">
                    Cancel
                </button>
            </form>
        </div>
    </div>

    <script>
        function openFeedModal() {
            document.getElementById('feedModal').style.display = 'block';
        }
        
        function closeFeedModal() {
            document.getElementById('feedModal').style.display = 'none';
        }
        
        document.getElementById('feedForm').addEventListener('submit', function(e) {
            e.preventDefault();
            
            const aquariumId = document.getElementById('aquariumId').value;
            const amount = document.getElementById('amount').value;
            
            if (!aquariumId) {
                alert('Please select a tank!');
                return;
            }
            
            const submitBtn = this.querySelector('button[type="submit"]');
            submitBtn.textContent = '⏳ Feeding...';
            submitBtn.disabled = true;
            
            fetch('feed', {
                method: 'POST',
                headers: {'Content-Type': 'application/x-www-form-urlencoded'},
                body: 'action=feedNow&aquariumId=' + aquariumId + '&amount=' + amount
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('✅ ' + data.message + '\n\nTank ID: ' + data.aquariumId + '\nAmount: ' + data.amount + 'g');
                    closeFeedModal();
                    location.reload();
                } else {
                    alert('❌ ' + data.message);
                    submitBtn.textContent = 'Release Food Now';
                    submitBtn.disabled = false;
                }
            })
            .catch(error => {
                alert('❌ Error: ' + error);
                submitBtn.textContent = 'Release Food Now';
                submitBtn.disabled = false;
            });
        });
        
        window.onclick = function(event) {
            const modal = document.getElementById('feedModal');
            if (event.target == modal) {
                closeFeedModal();
            }
        }
    </script>
</body>
</html>