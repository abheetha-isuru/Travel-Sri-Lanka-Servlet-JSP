package com.travelsrilanka.controller;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import com.travelsrilanka.util.DatabaseUtil;

public class ContactController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/contact.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");

        try (Connection conn = DatabaseUtil.getConnection()) {
            // EXACT MATCH to your contacts table columns
            String sql = "INSERT INTO contacts (first_name, last_name, email, phone, subject, message) VALUES (?, ?, ?, ?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, firstName);
            stmt.setString(2, lastName);
            stmt.setString(3, email);
            stmt.setString(4, phone != null ? phone : "");
            stmt.setString(5, subject);
            stmt.setString(6, message);

            if (stmt.executeUpdate() > 0) {
                // Send auto-response email
                com.travelsrilanka.service.EmailService.sendContactConfirmation(
                        email,
                        firstName + " " + lastName
                );
                request.setAttribute("message", "Message sent successfully! Auto-response email sent.");
            } else {
                request.setAttribute("error", "Failed to send message. Please try again.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        request.getRequestDispatcher("/WEB-INF/views/contact.jsp").forward(request, response);
    }
}