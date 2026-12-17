package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // Tukar ikut setting XAMPP kau
    private static final String URL  = "jdbc:mysql://localhost:3307/kscc?useSSL=false&serverTimezone=Asia/Kuala_Lumpur";
    private static final String USER = "root";
    private static final String PASS = "";      // XAMPP default: kosong

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC Driver tak jumpa. Tambah mysql-connector-j.jar dalam Libraries.", e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }

    // Test cepat: Run File (Shift+F6) pada class ni
    public static void main(String[] args) {
        try (Connection con = getConnection()) {
            System.out.println("Connected: " + (con != null && !con.isClosed()));
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}

