package model;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBManager {
    // 1. 싱글톤을 위한 자기 자신의 인스턴스 생성
    private static DBManager instance = new DBManager();

    // 2. 외부에서 new로 생성하지 못하도록 private 생성자
    private DBManager() {}

    // 3. VisitDAO에서 호출하는 getInstance() 메서드 (자기 자신 반환)
    public static DBManager getInstance() {
        return instance;
    }

    // 4. VisitDAO에서 호출하는 getConnection() 메서드 (실제 연결 반환)
    public Connection getConnection() {
        Connection conn = null;
        String driver = "oracle.jdbc.driver.OracleDriver";
        String url = "jdbc:oracle:thin:@localhost:1521:xe";
        String user = "jsl26";
        String pw = "1234";
        
        try {
            Class.forName(driver);
            conn = DriverManager.getConnection(url, user, pw);
            
            // 연결 성공 확인
            if (conn != null && conn.isClosed()) {
                System.err.println("Warning: Connection is closed immediately after creation");
                conn = null;
            }
        } catch (ClassNotFoundException e) {
            System.err.println("Error: Oracle JDBC Driver not found. Make sure ojdbc8.jar is in the classpath.");
            e.printStackTrace();
        } catch (SQLException e) {
            System.err.println("Error: Failed to establish database connection.");
            System.err.println("URL: " + url);
            System.err.println("User: " + user);
            System.err.println("Error Message: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error in getConnection: " + e.getMessage());
            e.printStackTrace();
        }
        
        if (conn == null) {
            System.err.println("Failed to create database connection. Please check:");
            System.err.println("1. Oracle Database is running");
            System.err.println("2. Connection details are correct (URL: " + url + ", User: " + user + ")");
            System.err.println("3. ojdbc8.jar is in the classpath");
        }
        
        return conn;
    }
}