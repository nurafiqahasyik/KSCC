
package controller;

import dao.CustomerDA;
import dao.AdminDA;
import dao.StaffDA;

import model.Customer;
import model.Admin;
import model.Staff;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/LoginHandler")
public class LoginHandler extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("custEmail");
        String password = request.getParameter("custPassword");

        String context = request.getContextPath();

        if (email == null || password == null
                || email.trim().isEmpty() || password.isEmpty()) {

            showError(request, response,
                    "Please enter email and password.");
            return;
        }

        email = email.trim();

        // =================================
        // 1. ADMIN LOGIN
        // =================================

        if (email.equalsIgnoreCase("admin@kscc.com")) {

            Admin admin = new AdminDA().loginAdmin(email);

            if (admin != null &&
                password.equals(admin.getAdminPassword())) { 

                HttpSession session = request.getSession();

                session.setAttribute("user_type", "admin");
                session.setAttribute("adminID", admin.getAdminID());
                session.setAttribute("adminName", admin.getAdminName());
                session.setAttribute("adminEmail", admin.getAdminEmail());

                response.sendRedirect(context + "/ManageBookingForm.jsp");
                return;
            }

            showError(request, response,
                    "Incorrect email or password.");
            return;
        }

        // =================================
        // 2. STAFF LOGIN
        // =================================

        if (email.toLowerCase().endsWith("@kscc.com")) {

            Staff staff = new StaffDA().loginStaff(email);

            if (staff != null &&
                checkPassword(password, staff.getStaffPassword())) {

                HttpSession session = request.getSession();

                session.setAttribute("user_type", "staff");
                session.setAttribute("staffID", staff.getStaffID());
                session.setAttribute("staffName", staff.getStaffName());
                session.setAttribute("staffEmail", staff.getStaffEmail());

                response.sendRedirect(context + "");
                return;
            }

            showError(request, response,
                    "Incorrect email or password.");
            return;
        }

        // =================================
        // 3. CUSTOMER LOGIN
        // =================================

        Customer customer = new CustomerDA().loginCustomer(email);

        if (customer != null) {

            if ("Inactive".equalsIgnoreCase(customer.getCustStatus())) {

                showError(request, response,
                        "Your account has been deactivated. Please contact KSCC staff.");
                return;
            }

            if (checkPassword(password, customer.getCustPassword())) {

                HttpSession session = request.getSession();

                session.setAttribute("user_type", "customer");
                session.setAttribute("custEmail", customer.getCustEmail());
                session.setAttribute("custName", customer.getCustName());
                session.setAttribute("custPhoneNum", customer.getCustPhoneNum());

                response.sendRedirect(
                        context + "");
                return;
            }
        }

        showError(request, response,
                "Incorrect email or password.");
    }

    // =================================
    // PASSWORD VERIFICATION
    // =================================

    private boolean checkPassword(String password, String storedHash) {

        if (storedHash == null || storedHash.isEmpty()) {
            return false;
        }

        String compatibleHash =
                storedHash.replaceFirst("^\\$2y\\$", "\\$2a\\$");

        try {
            return BCrypt.checkpw(password, compatibleHash);

        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    // =================================
    // ERROR MESSAGE
    // =================================

    private void showError(HttpServletRequest request,
            HttpServletResponse response, String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);

        request.getRequestDispatcher("/loginForm.jsp")
                .forward(request, response);
    }
}
