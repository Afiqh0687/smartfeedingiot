<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.aquafeed.database.DatabaseSetup" %>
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
    <title>Analytics - AquaFeed Pro</title>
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
        }
        .nav-item.active { background: rgba(255,255,255,0.15); color: white; }
        main { flex: 1; padding: 40px; margin-left: 260px; overflow-y: auto; }
        .stat-grid { 
            display: grid; 
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); 
            gap: 20px; 
            margin-bottom: 30px; 
        }
        .stat-box { 
            background: white; 
            padding: 25px; 
            border-radius: 15px; 
            text-align: center;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        .stat-box h2 { 
            font-size: 42px; 
            color: #2d5a43; 
            margin-bottom: 10px;
        }
        .stat-box p { color: #666; }
        .table-container {
            background: white;
            padding: 30px;
            border-radius: 15px;
            box-shadow: 0 2px 10px rgba(0,0,0,0.05);
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th {
            text-align: left;
            padding: 12px;
            border-bottom: 2px solid #eee;
            color: #2d5a43;
            font-weight: 600;
        }
        td {
            padding: 12px;
            border-bottom: 1px solid #eee;
        }
        tr:hover {
            background: #f8faf9;
        }
        .user-profile a {
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            font-size: 11px;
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
                <li><a href="analytics.jsp" class="nav-item active">Analytics</a></li>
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
        <h1 style="margin-bottom: 10px;">📊 Analytics</h1>
        <p style="color: #666; margin-bottom: 30px;">Feeding statistics and trends</p>

        <div class="stat-grid">
            <%
                Connection conn = null;
                Statement stmt = null;
                ResultSet rs = null;
                
                int totalFeedings = 0;
                int todayFeedings = 0;
                double totalFood = 0;
                
                try {
                    conn = DatabaseSetup.getConnection();
                    stmt = conn.createStatement();
                    
                    rs = stmt.executeQuery("SELECT COUNT(*) FROM feeding_activities");
                    if (rs.next()) totalFeedings = rs.getInt(1);
                    rs.close();
                    
                    rs = stmt.executeQuery("SELECT COUNT(*) FROM feeding_activities WHERE DATE(feeding_time) = CURDATE()");
                    if (rs.next()) todayFeedings = rs.getInt(1);
                    rs.close();
                    
                    rs = stmt.executeQuery("SELECT SUM(feed_amount) FROM feeding_activities");
                    if (rs.next()) totalFood = rs.getDouble(1);
                    
                } catch (SQLException e) {
                    e.printStackTrace();
                } finally {
                    if (rs != null) try { rs.close(); } catch(Exception e) {}
                    if (stmt != null) try { stmt.close(); } catch(Exception e) {}
                }
            %>
            
            <div class="stat-box">
                <h2><%= totalFeedings %></h2>
                <p>Total Feedings</p>
            </div>
            
            <div class="stat-box">
                <h2><%= todayFeedings %></h2>
                <p>Feedings Today</p>
            </div>
            
            <div class="stat-box">
                <h2><%= String.format("%.0f", totalFood) %>g</h2>
                <p>Total Food Used</p>
            </div>
        </div>

        <div class="table-container">
            <h2 style="margin-bottom: 20px;">Recent Feeding Activity</h2>
            <table>
                <thead>
                    <tr>
                        <th>Time</th>
                        <th>Tank</th>
                        <th>Amount</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            conn = DatabaseSetup.getConnection();
                            stmt = conn.createStatement();
                            
                            String sql = "SELECT fa.*, a.name " +
                                        "FROM feeding_activities fa " +
                                        "JOIN aquariums a ON fa.aquarium_id = a.aquarium_id " +
                                        "ORDER BY fa.feeding_time DESC LIMIT 15";
                            
                            rs = stmt.executeQuery(sql);
                            
                            while (rs.next()) {
                                out.println("<tr>");
                                out.println("  <td>" + rs.getTimestamp("feeding_time") + "</td>");
                                out.println("  <td>" + rs.getString("name") + "</td>");
                                out.println("  <td>" + rs.getDouble("feed_amount") + "g</td>");
                                out.println("  <td style='color: green;'>✅ " + rs.getString("feed_status") + "</td>");
                                out.println("</tr>");
                            }
                            
                        } catch (SQLException e) {
                            out.println("<tr><td colspan='4'>Error loading data</td></tr>");
                        } finally {
                            if (rs != null) try { rs.close(); } catch(Exception e) {}
                            if (stmt != null) try { stmt.close(); } catch(Exception e) {}
                        }
                    %>
                </tbody>
            </table>
        </div>
    </main>
</body>
</html>