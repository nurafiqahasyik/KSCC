package controller;

import java.io.IOException;
import java.net.URLEncoder;

import dao.BookingDA;
import javax.servlet.ServletException;       // Tomcat 10+ / GlassFish 6+: jakarta.servlet
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/manageBookingHandler")
public class manageBookingHandler extends HttpServlet {

    private BookingDA dao = new BookingDA();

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

        request.setCharacterEncoding("UTF-8");
        String action  = request.getParameter("action");
        String bookID  = request.getParameter("bookID");

        if (action == null || bookID == null) {
            response.sendRedirect("ManageBookingForm.jsp");
            return;
        }

        String details = "bookingDetailsForm.jsp?bookID=" + URLEncoder.encode(bookID, "UTF-8");

        if ("approve".equalsIgnoreCase(action)) {
            boolean ok = dao.approve(bookID);
            response.sendRedirect(ok ? details : details + "&msg=failed");
            return;
        }

        if ("reject".equalsIgnoreCase(action)) {
            String reason = request.getParameter("reason");
            if (reason == null || reason.trim().isEmpty()) {
                reason = "Payment proof invalid";
            }
            boolean ok = dao.reject(bookID, reason.trim());
            response.sendRedirect(ok ? details : details + "&msg=failed");
            return;
        }

        if ("complete".equalsIgnoreCase(action)) {
            boolean ok = dao.complete(bookID);
            response.sendRedirect(ok ? "ManageBookingForm.jsp" : details + "&msg=failed");
            return;
        }

        response.sendRedirect("ManageBookingForm.jsp");
    }
}