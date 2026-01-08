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
    <title>Camera Feed - AquaFeed Pro</title>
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
        .camera-container {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        .camera-feed {
            width: 100%;
            max-width: 800px;
            height: 600px;
            background: #000;
            border-radius: 10px;
            display: flex;
            justify-content: center;
            align-items: center;
            color: white;
            margin: 20px 0;
            position: relative;
        }
        .camera-feed img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }
        .btn {
            padding: 12px 24px;
            background: var(--accent-green);
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            margin-right: 10px;
            transition: 0.2s;
        }
        .btn:hover {
            transform: translateY(-2px);
        }
        .btn-stop {
            background: #ff4444;
        }
        .user-profile a {
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            font-size: 11px;
        }
        .status {
            display: inline-block;
            padding: 8px 16px;
            background: #e6f9f0;
            border-radius: 20px;
            color: #155724;
            font-size: 14px;
            margin-bottom: 20px;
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
                <li><a href="camera.jsp" class="nav-item active">Camera Feed</a></li>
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
        <h1 style="margin-bottom: 10px;">📷 Live Camera Feed</h1>
        <p style="color: #666; margin-bottom: 30px;">Monitor your fish in real-time</p>

        <div class="camera-container">
            <div class="status" id="status">● Camera Ready</div>
            
            <div class="camera-feed" id="cameraFeed">
                <img id="cameraImage" src="" alt="Camera feed will appear here" style="display: none;">
                <div id="placeholder" style="text-align: center;">
                    <h3 style="margin-bottom: 10px;">📷 ESP32-CAM Not Connected</h3>
                    <p style="color: #999;">Configure your ESP32-CAM IP in Settings</p>
                    <p style="color: #999; margin-top: 10px;">Default: http://192.168.1.100</p>
                </div>
            </div>
            
            <button class="btn" onclick="capturePhoto()">📸 Capture Photo</button>
            <button class="btn" onclick="startLiveStream()">▶️ Start Live Stream</button>
            <button class="btn btn-stop" onclick="stopLiveStream()">⏹️ Stop Stream</button>
        </div>
    </main>

    <script>
        const ESP32_IP = '192.168.1.100'; // Change to your ESP32 IP in settings
        let streamInterval;
        let isStreaming = false;
        
        function capturePhoto() {
            const img = document.getElementById('cameraImage');
            const placeholder = document.getElementById('placeholder');
            const status = document.getElementById('status');
            
            img.src = 'http://' + ESP32_IP + '/capture?timestamp=' + new Date().getTime();
            img.style.display = 'block';
            placeholder.style.display = 'none';
            status.innerHTML = '● Photo Captured';
            status.style.background = '#d4edda';
            
            console.log('📸 Photo captured from: http://' + ESP32_IP);
        }
        
        function startLiveStream() {
            if (isStreaming) {
                alert('⚠️ Stream already running!');
                return;
            }
            
            const status = document.getElementById('status');
            status.innerHTML = '● Live Streaming...';
            status.style.background = '#d1ecf1';
            
            isStreaming = true;
            streamInterval = setInterval(() => {
                capturePhoto();
            }, 1000); // Refresh every 1 second
            
            alert('✅ Live stream started (1 FPS)');
        }
        
        function stopLiveStream() {
            if (!isStreaming) {
                alert('⚠️ No stream running!');
                return;
            }
            
            clearInterval(streamInterval);
            isStreaming = false;
            
            const status = document.getElementById('status');
            status.innerHTML = '● Camera Ready';
            status.style.background = '#e6f9f0';
            
            alert('⏹️ Live stream stopped');
        }
    </script>
</body>
</html>