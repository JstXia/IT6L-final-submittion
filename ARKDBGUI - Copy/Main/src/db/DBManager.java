package db;

import java.sql.*;
import java.util.*;

public class DBManager {
    
    private static final String URL = "jdbc:mysql://localhost:3306/protoarkdb?useSSL=false&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "";
    
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("MySQL JDBC Driver not found!");
            e.printStackTrace();
        }
    }
    
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
    
    public static List<Map<String, Object>> fetchAll(String query, Object... params) throws SQLException {
        List<Map<String, Object>> results = new ArrayList<>();
        
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            for (int i = 0; i < params.length; i++) {
                stmt.setObject(i + 1, params[i]);
            }
            
            ResultSet rs = stmt.executeQuery();
            ResultSetMetaData meta = rs.getMetaData();
            int columnCount = meta.getColumnCount();
            
            while (rs.next()) {
                Map<String, Object> row = new CaseInsensitiveLinkedHashMap();
                for (int i = 1; i <= columnCount; i++) {
                    row.put(meta.getColumnName(i), rs.getObject(i));
                }
                results.add(row);
            }
            rs.close();
        }
        
        return results;
    }
    
    public static int execute(String query, Object... params) throws SQLException {
        try (Connection conn = getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            for (int i = 0; i < params.length; i++) {
                stmt.setObject(i + 1, params[i]);
            }
            
            return stmt.executeUpdate();
        }
    }
    
    // Test connection method
    public static boolean testConnection() {
        try (Connection conn = getConnection()) {
            System.out.println("Database connected successfully!");
            return conn != null && !conn.isClosed();
        } catch (SQLException e) {
            System.err.println("Database connection failed: " + e.getMessage());
            return false;
        }
    }

    private static class CaseInsensitiveLinkedHashMap extends LinkedHashMap<String, Object> {
        @Override
        public Object get(Object key) {
            if (!(key instanceof String) || containsKey(key)) {
                return super.get(key);
            }

            String requestedKey = (String) key;
            for (Map.Entry<String, Object> entry : entrySet()) {
                if (entry.getKey().equalsIgnoreCase(requestedKey)) {
                    return entry.getValue();
                }
            }

            return null;
        }
    }
}
