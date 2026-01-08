package com.aquafeed.database;

import java.sql.*;

/**
 * Database Setup and Connection Manager
 * Creates all required tables automatically
 */
public class DatabaseSetup {
    
    // Database Configuration
    private static final String DB_URL = "jdbc:mysql://localhost:3306/smart_feeder_db";
    private static final String DB_USER = "root";
    private static final String DB_PASSWORD = ""; // XAMPP default (empty)
    
    // Connection
    private static Connection connection = null;
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("✅ MySQL Driver loaded successfully");
        } catch (ClassNotFoundException e) {
            System.err.println("❌ MySQL Driver not found!");
            e.printStackTrace();
        }
    }
    
    /**
     * Get database connection
     */
    public static Connection getConnection() throws SQLException {
        if (connection == null || connection.isClosed()) {
            connection = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
            System.out.println("✅ Connected to MySQL database");
        }
        return connection;
    }
    
    /**
     * Create all database tables
     */
    public static void createTables() {
        Connection conn = null;
        Statement stmt = null;
        
        try {
            conn = getConnection();
            stmt = conn.createStatement();
            
            System.out.println("🔧 Creating database tables...");
            
            // 1. Users table
            stmt.execute(
                "CREATE TABLE IF NOT EXISTS users (" +
                "user_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "username VARCHAR(50) UNIQUE NOT NULL, " +
                "email VARCHAR(100) UNIQUE NOT NULL, " +
                "password VARCHAR(255) NOT NULL, " +
                "role VARCHAR(20) DEFAULT 'USER', " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "is_active BOOLEAN DEFAULT TRUE" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
            );
            System.out.println("✅ Created table: users");
            
            // 2. Aquariums table
            stmt.execute(
                "CREATE TABLE IF NOT EXISTS aquariums (" +
                "aquarium_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "name VARCHAR(100) NOT NULL, " +
                "location VARCHAR(100), " +
                "tank_type VARCHAR(50), " +
                "capacity_liters DOUBLE, " +
                "fish_count INT DEFAULT 0, " +
                "temperature DOUBLE, " +
                "created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "user_id INT DEFAULT 1, " +
                "is_active BOOLEAN DEFAULT TRUE, " +
                "camera_enabled BOOLEAN DEFAULT TRUE, " +
                "auto_feed_enabled BOOLEAN DEFAULT TRUE" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
            );
            System.out.println("✅ Created table: aquariums");
            
            // 3. Feeding Activities table
            stmt.execute(
                "CREATE TABLE IF NOT EXISTS feeding_activities (" +
                "feed_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "aquarium_id INT NOT NULL, " +
                "feeding_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "feed_amount DOUBLE, " +
                "feed_status VARCHAR(20) DEFAULT 'Success', " +
                "feed_type VARCHAR(20) DEFAULT 'Manual', " +
                "triggered_by VARCHAR(50) DEFAULT 'User', " +
                "fish_detected BOOLEAN, " +
                "duration_seconds INT, " +
                "notes TEXT, " +
                "FOREIGN KEY (aquarium_id) REFERENCES aquariums(aquarium_id) ON DELETE CASCADE" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
            );
            System.out.println("✅ Created table: feeding_activities");
            
            // 4. Feeding Schedules table
            stmt.execute(
                "CREATE TABLE IF NOT EXISTS feeding_schedules (" +
                "schedule_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "aquarium_id INT NOT NULL, " +
                "schedule_name VARCHAR(100), " +
                "feeding_time TIME NOT NULL, " +
                "feed_amount DOUBLE DEFAULT 90.0, " +
                "days_of_week VARCHAR(50) DEFAULT 'Mon,Tue,Wed,Thu,Fri,Sat,Sun', " +
                "is_active BOOLEAN DEFAULT TRUE, " +
                "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "FOREIGN KEY (aquarium_id) REFERENCES aquariums(aquarium_id) ON DELETE CASCADE" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
            );
            System.out.println("✅ Created table: feeding_schedules");
            
            // 5. Sensor Readings table
            stmt.execute(
                "CREATE TABLE IF NOT EXISTS sensor_readings (" +
                "sensor_id INT AUTO_INCREMENT PRIMARY KEY, " +
                "aquarium_id INT NOT NULL, " +
                "sensor_type VARCHAR(50) NOT NULL, " +
                "sensor_value DOUBLE NOT NULL, " +
                "unit VARCHAR(20), " +
                "timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                "status VARCHAR(20), " +
                "FOREIGN KEY (aquarium_id) REFERENCES aquariums(aquarium_id) ON DELETE CASCADE" +
                ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4"
            );
            System.out.println("✅ Created table: sensor_readings");
            
            System.out.println("✅ All tables created successfully!");
            
            // Insert sample data if tables are empty
            insertSampleData(conn);
            
        } catch (SQLException e) {
            System.err.println("❌ Error creating tables: " + e.getMessage());
            e.printStackTrace();
        } finally {
            try {
                if (stmt != null) stmt.close();
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    /**
     * Insert sample data for testing
     */
    private static void insertSampleData(Connection conn) throws SQLException {
        Statement stmt = conn.createStatement();
        
        // Check if data already exists
        ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM aquariums");
        rs.next();
        int count = rs.getInt(1);
        
        if (count == 0) {
            System.out.println("🌱 Inserting sample data...");
            
            // Insert sample aquariums (matching your template: 62 total fish)
            stmt.execute(
                "INSERT INTO aquariums (name, location, tank_type, capacity_liters, fish_count, temperature) VALUES " +
                "('Tropical Tank A', 'Living Room', 'Tropical', 150.0, 20, 26.5), " +
                "('Marine Reef Tank', 'Office', 'Marine', 200.0, 15, 25.0), " +
                "('Koi Pond', 'Garden', 'Koi', 500.0, 12, 18.5), " +
                "('Goldfish Tank', 'Bedroom', 'Freshwater', 100.0, 15, 22.0)"
            );
            
            // Insert some feeding activities
            stmt.execute(
                "INSERT INTO feeding_activities (aquarium_id, feed_amount, feed_type, feed_status, triggered_by) VALUES " +
                "(1, 90.0, 'Automatic', 'Success', 'System'), " +
                "(2, 85.0, 'Manual', 'Success', 'User'), " +
                "(3, 120.0, 'Manual', 'Success', 'User')"
            );
            
            // Insert feeding schedule (Marine Reef Tank at 12:00 PM)
            stmt.execute(
                "INSERT INTO feeding_schedules (aquarium_id, schedule_name, feeding_time, feed_amount) VALUES " +
                "(2, 'Lunch Feed', '12:00:00', 85.0)"
            );
            
            // Insert sensor reading (Koi Pond temperature alert)
            stmt.execute(
                "INSERT INTO sensor_readings (aquarium_id, sensor_type, sensor_value, unit, status) VALUES " +
                "(3, 'Temperature', 18.5, '°C', 'Warning')"
            );
            
            System.out.println("✅ Sample data inserted successfully!");
        } else {
            System.out.println("ℹ️ Sample data already exists");
        }
        
        rs.close();
        stmt.close();
    }
    
    /**
     * Close database connection
     */
    public static void closeConnection() {
        try {
            if (connection != null && !connection.isClosed()) {
                connection.close();
                System.out.println("Database connection closed");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}