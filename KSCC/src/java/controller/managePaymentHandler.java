package controller;

import dao.BookingDA;
import dao.paymentDA;
import model.payment;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet({"/managePaymentHandler", "/paymentHandler", "/managePayment", "/PaymentController"})
public class managePaymentHandler extends HttpServlet {

    private paymentDA dao = new paymentDA();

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
        String bookingID = request.getParameter("bookingID");
        String paymentIDStr = request.getParameter("paymentID");
        String reason = request.getParameter("reason");
        if (reason == null) reason = "";

        if (action == null) action = "";

        // 1. Handle actions passed via bookingID (Modal / URL Links)
        if (bookingID != null && !bookingID.trim().isEmpty()) {
            bookingID = bookingID.trim();
            if ("approve".equalsIgnoreCase(action)) {
                // ikut sekali status BOOKING supaya Manage Booking & Manage Payment sama
                if (!new BookingDA().approve(bookingID)) dao.updatePaymentStatus(bookingID, "Approved", "");
                response.sendRedirect("managePaymentForm.jsp?bookingID=" + bookingID + "&approved=true");
                return;
            } else if ("reject".equalsIgnoreCase(action)) {
                if (reason.trim().isEmpty()) reason = "Payment proof invalid or unverified";
                if (!new BookingDA().reject(bookingID, reason)) dao.updatePaymentStatus(bookingID, "Rejected", reason);
                response.sendRedirect("managePaymentForm.jsp?bookingID=" + bookingID + "&rejected=true");
                return;
            } else if ("refund".equalsIgnoreCase(action) || "cancel".equalsIgnoreCase(action)) {
                payment p = dao.getPaymentByBookingID(bookingID);
                double amount = (p != null) ? p.getAmount() : 0.0;
                String refundNote = "Refund Issued - RM " + String.format("%.2f", amount);
                dao.updatePaymentStatus(bookingID, "Cancelled", refundNote);
                response.sendRedirect("managePaymentForm.jsp?bookingID=" + bookingID + "&cancelled=true");
                return;
            }
        }

        // 2. Fallback: Handle actions passed via numeric paymentID
        if (paymentIDStr != null && !paymentIDStr.trim().isEmpty()) {
            try {
                int paymentID = Integer.parseInt(paymentIDStr.trim());
                if ("approve".equalsIgnoreCase(action)) {
                    dao.updatePaymentStatus(paymentID, "Approved");
                } else if ("reject".equalsIgnoreCase(action)) {
                    dao.updatePaymentStatus(paymentID, "Rejected");
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        response.sendRedirect("managePaymentForm.jsp");
    }
}