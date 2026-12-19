package com.travelsrilanka.controller;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import com.travelsrilanka.util.DatabaseUtil;
import com.travelsrilanka.model.User;

public class ServicesController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/services.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        User user = (User) session.getAttribute("user");
        String serviceType = request.getParameter("serviceType");
        String travelDates = request.getParameter("travelDates");
        String groupSize = request.getParameter("groupSize");
        String budget = request.getParameter("budget");
        String specialRequests = request.getParameter("specialRequests");

        try (Connection conn = DatabaseUtil.getConnection()) {
            // EXACT MATCH to your applications table columns
            String sql = "INSERT INTO applications (user_id, application_type, travel_dates, group_size, budget, special_requests, name, email, phone, details) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, user.getUserId());
            stmt.setString(2, serviceType != null ? serviceType : "General Inquiry");
            stmt.setString(3, travelDates != null ? travelDates : "");
            stmt.setInt(4, parseGroupSize(groupSize));
            stmt.setString(5, budget != null ? budget : "");
            stmt.setString(6, specialRequests != null ? specialRequests : "");
            stmt.setString(7, user.getFirstName() + " " + user.getLastName());
            stmt.setString(8, user.getEmail());
            stmt.setString(9, user.getPhone() != null ? user.getPhone() : "");
            stmt.setString(10, "Service application submitted on " + new java.util.Date());

            if (stmt.executeUpdate() > 0) {
                // Send confirmation email
                com.travelsrilanka.service.EmailService.sendApplicationConfirmation(
                        user.getEmail(),
                        user.getFirstName() + " " + user.getLastName(),
                        serviceType
                );
                request.setAttribute("message", "Application submitted successfully! Confirmation email sent.");
            } else {
                request.setAttribute("error", "Failed to submit application. Please try again.");
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        request.getRequestDispatcher("/WEB-INF/views/services.jsp").forward(request, response);
    }

    private int parseGroupSize(String groupSize) {
        if (groupSize == null || groupSize.trim().isEmpty()) {
            return 2;
        }

        try {
            if (groupSize.contains("-")) {
                String firstNumber = groupSize.split("-")[0].trim();
                return Integer.parseInt(firstNumber);
            } else {
                return Integer.parseInt(groupSize.trim());
            }
        } catch (NumberFormatException e) {
            return 2;
        }
    }
}