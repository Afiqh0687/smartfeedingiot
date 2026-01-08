<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Check if user is logged in
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String loggedInUser = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Settings - AquaFeed Pro</title>
    <style>
        :root { --sidebar-bg: #2d5a43; --main-bg: #f8faf9; --accent-green: #52c48a; }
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
            position: fixed;
            height: 100vh;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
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
        }
        .nav-item.active { background: rgba(255,255,255,0.15); color: white; }
        main { flex: 1; padding: 40px; margin-left: 260px; }
        .settings-section { 
            background: white; 
            padding: 30px; 
            border-radius: 15px; 
            margin-bottom: 20px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        .form-group { margin-bottom: 20px; }
        .form-group label { 
            display: block; 
            margin-bottom: 8px; 
            font-weight: 600; 
        }
        .form-group input { 
            width: 100%; 
            padding: 12px; 
            border: 2px solid #ddd; 
            border-radius: 8px; 
            font-size: 14px; 
        }
        .form-group input:focus {
            outline: none;
            border-color: var(--accent-green);
        }
        .btn { 
            padding: 12px 24px; 
            background: var(--accent-green); 
            color: white; 
            border: none; 
            border-radius: 8px; 
            cursor: pointer; 
            font-weight: 600;
            transition: 0.2s;
        }
        .btn:hover {
            transform: translateY(-2px);
        }
        .user-profile a {
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            font-size: 11px;
        }
        .info-item {
            padding: 12px 0;
            border-bottom: 1px solid #eee;
        }
        .info-item:last-child {
            border-bottom: none;
        }
        .status-badge {
            display: inline-block;
            padding: 4px 12px;
            background: #d4edda;
            color: #155724;
            border-radius: 12px;
            font-size: 13px;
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
                <li><a href="schedule.jsp" class="nav-item">Feeding Schedule</a></li>
                <li><a href="analytics.jsp" class="nav-item">Analytics</a></li>
                <li><a href="camera.jsp" class="nav-item">Camera Feed</a></li>
                <li><a href="settings.jsp" class="nav-item active">Settings</a></li>
            </ul>
        </div>
        <div class="user-profile" style="font-size: 0.8em; opacity: 0.9;">
            <p><strong><%= loggedInUser %></strong><br>
            <small>Premium Account</small><br>
            <a href="logout.jsp">Logout</a></p>
        </div>
    </nav>

    <main>
        <h1 style="margin-bottom: 10px;">⚙️ Settings</h1>
        <p style="color: #666; margin-bottom: 30px;">Configure your system preferences</p>

        <div class="settings-section">
            <h2 style="margin-bottom: 20px;">📡 ESP32 Configuration</h2>
            <form onsubmit="saveSettings(event)">
                <div class="form-group">
                    <label>ESP32 IP Address:</label>
                    <input type="text" id="esp32Ip" value="192.168.1.100" placeholder="192.168.1.100">
                </div>
                <div class="form-group">
                    <label>Port:</label>
                    <input type="text" id="esp32Port" value="80" placeholder="80">
                </div>
                <div class="form-group">
                    <label>API Endpoint:</label>
                    <input type="text" id="apiEndpoint" value="/api/feed" placeholder="/api/feed">
                </div>
                <button type="submit" class="btn">💾 Save Settings</button>
            </form>
        </div>

        <div class="settings-section">
            <h2 style="margin-bottom: 20px;">🗄️ Database Information</h2>
            <div class="info-item">
                <strong>Database Name:</strong> smart_feeder_db
            </div>
            <div class="info-item">
                <strong>Host:</strong> localhost:3306
            </div>
            <div class="info-item">
                <strong>Status:</strong> <span class="status-badge">● Connected</span>
            </div>
            <div class="info-item">
                <strong>Tables:</strong> 5 (users, aquariums, feeding_activities, feeding_schedules, sensor_readings)
            </div>
        </div>

        <div class="settings-section">
            <h2 style="margin-bottom: 20px;">👤 User Information</h2>
            <div class="info-item">
                <strong>Username:</strong> <%= loggedInUser %>
            </div>
            <div class="info-item">
                <strong>Role:</strong> <%= session.getAttribute("role") %>
            </div>
            <div class="info-item">
                <strong>Account Status:</strong> <span class="status-badge">● Active</span>
            </div>
        </div>

        <div class="settings-section">
            <h2 style="margin-bottom: 20px;">ℹ️ System Information</h2>
            <div class="info-item">
                <strong>Version:</strong> AquaFeed Pro v1.0
            </div>
            <div class="info-item">
                <strong>Server:</strong> Apache Tomcat
            </div>
            <div class="info-item">
                <strong>Framework:</strong> Java Servlets + JSP
            </div>
            <div class="info-item">
                <strong>Student ID:</strong> S72594
            </div>
            <div class="info-item">
                <strong>Project:</strong> IoT Smart Feeding System - FYP 2024/2025
            </div>
        </div>
    </main>

    <script>
        function saveSettings(event) {
            event.preventDefault();
            
            const esp32Ip = document.getElementById('esp32Ip').value;
            const esp32Port = document.getElementById('esp32Port').value;
            const apiEndpoint = document.getElementById('apiEndpoint').value;
            
            // Save to localStorage
            localStorage.setItem('esp32Ip', esp32Ip);
            localStorage.setItem('esp32Port', esp32Port);
            localStorage.setItem('apiEndpoint', apiEndpoint);
            
            alert('✅ Settings saved successfully!\n\nESP32 IP: ' + esp32Ip + '\nPort: ' + esp32Port + '\nEndpoint: ' + apiEndpoint);
        }
        
        // Load settings on page load
        window.onload = function() {
            const savedIp = localStorage.getItem('esp32Ip');
            const savedPort = localStorage.getItem('esp32Port');
            const savedEndpoint = localStorage.getItem('apiEndpoint');
            
            if (savedIp) document.getElementById('esp32Ip').value = savedIp;
            if (savedPort) document.getElementById('esp32Port').value = savedPort;
            if (savedEndpoint) document.getElementById('apiEndpoint').value = savedEndpoint;
        };
    </script>
</body>
</html>