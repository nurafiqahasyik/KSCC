
package controller;

import dao.CustomerDA;
import dao.DBConnection;
//import com.kscc.dao.StaffDA;
//import com.kscc.dao.AdminDA;
import model.Customer;
//import com.kscc.model.Staff;
//import com.kscc.model.Admin;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("custEmail");
        String password = request.getParameter("custPassword");

        if (email == null || password == null
                || email.trim().isEmpty() || password.isEmpty()) {
            showError(request, response, "Please enter email and password.");
            return;
        }

        email = email.trim();

        Customer customer = new CustomerDA().loginCustomer(email);
        System.out.println("LOGIN customer=" + customer);
if (customer != null) {
    System.out.println("LOGIN hash=" + customer.getCustPassword());
}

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

                response.sendRedirect("ManageCustomerDetailsForm.jsp");
                return;
            }
        }

        /*Staff staff = new StaffDA().loginStaff(email);

        if (staff != null) {
            if (checkPassword(password, staff.getStaffPassword())) {
                HttpSession session = request.getSession();
                session.setAttribute("user_type", "staff");
                session.setAttribute("staffID", staff.getStaffID());
                session.setAttribute("staffName", staff.getStaffName());

                response.sendRedirect("staff/dashboard.jsp");
                return;
            }
        }

        Admin admin = new AdminDA().loginAdmin(email);

        if (admin != null) {
            if (checkPassword(password, admin.getAdminPassword())) {
                HttpSession session = request.getSession();
                session.setAttribute("user_type", "admin");
                session.setAttribute("adminID", admin.getAdminID());
                session.setAttribute("adminName", admin.getAdminName());

                response.sendRedirect("admin/dashboard.jsp");
                return;
            }
        }*/

        showError(request, response, "Incorrect email or password.");
    }
    private boolean checkPassword(String password, String storedHash) {
        if (storedHash == null || storedHash.isEmpty()) {
            return false;
        }

        String compatibleHash = storedHash.replaceFirst("^\\$2y\\$", "\\$2a\\$");

        try {
            return BCrypt.checkpw(password, compatibleHash);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }

    private void showError(HttpServletRequest request,
            HttpServletResponse response, String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }
}
