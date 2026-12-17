package controller;

import dao.DBConnection;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/RegisterHandler")
public class RegisterHandler extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("custName");
        String email = request.getParameter("custEmail");
        String phone = request.getParameter("custPhoneNum");
        String password = request.getParameter("custPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        if (name == null || email == null || phone == null
                || password == null || confirmPassword == null
                || name.trim().isEmpty() || email.trim().isEmpty()
                || phone.trim().isEmpty() || password.isEmpty()
                || confirmPassword.isEmpty()) {
            showError(request, response, "Please complete all fields.");
            return;
        }

        name = name.trim();
        email = email.trim();
        phone = phone.trim();

        if (!email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+$")) {
            showError(request, response, "Please enter a valid email.");
            return;
        }

        if (!phone.matches("^[0-9+\\-\\s]{9,15}$")) {
            showError(request, response, "Invalid phone number.");
            return;
        }

        if (password.length() < 6) {
            showError(request, response,
                    "Password must contain at least 6 characters.");
            return;
        }

        if (!password.equals(confirmPassword)) {
            showError(request, response, "Passwords do not match.");
            return;
        }

        String sql = "INSERT INTO customer "
                + "(custName, custEmail, custPhoneNum, custPassword) "
                + "VALUES (?, ?, ?, ?)";

        String hashedPassword = BCrypt.hashpw(
                password, BCrypt.gensalt());

        try (Connection conn = DBConnection.getConnection()) {

            if (conn == null) {
                showError(request, response,
                        "Unable to connect to database.");
                return;
            }

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, phone);
                ps.setString(4, hashedPassword);

                ps.executeUpdate();
            }

            request.setAttribute("success",
                    "Registration successful! Please login.");
            request.getRequestDispatcher("/loginForm.jsp")
                    .forward(request, response);

        } catch (SQLException e) {
            if ("23000".equals(e.getSQLState())) {
                showError(request, response,
                        "This email is already registered.");
            } else {
                e.printStackTrace();
                showError(request, response,
                        "Registration failed. Please try again.");
            }
        }
    }

    private void showError(HttpServletRequest request,
            HttpServletResponse response, String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);
        request.getRequestDispatcher("/registerForm.jsp")
                .forward(request, response);
    }
}

