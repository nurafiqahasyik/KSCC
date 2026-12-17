package controller;

import java.io.IOException;

import dao.CustomerDA;
import javax.servlet.ServletException;       // Tomcat 10+ guna jakarta.servlet
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/CustomerHandler")
public class CustomerHandler extends HttpServlet {

    private CustomerDA dao = new CustomerDA();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    private void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        String custID = request.getParameter("custID");

        if ("update".equalsIgnoreCase(action) && custID != null) {
            String name = request.getParameter("custName");
            String phone = request.getParameter("custPhoneNum");

            // validate sebelum simpan
            if (name != null && !name.trim().isEmpty()
                    && phone != null && phone.matches("\\d{9,12}")) {
                dao.update(Integer.parseInt(custID), name.trim(), phone.trim());
            }
            boolean ok = dao.update(Integer.parseInt(custID), name.trim(), phone.trim());
            response.sendRedirect("ManageCustomerDetailsForm.jsp?msg=" + (ok ? "updated" : "failed"));

        } else if ("deactivate".equalsIgnoreCase(action) && custID != null) {
            dao.setStatus(Integer.parseInt(custID), "Not Active");
            response.sendRedirect("ManageCustomerDetailsForm.jsp");

        } else {
            response.sendRedirect("ManageCustomerDetailsForm.jsp");
        }
    }
}