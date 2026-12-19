package com.travelsrilanka.controller;

import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class ProfileController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }
        request.getRequestDispatcher("/profile.jsp").forward(request, response);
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

        try (Connection conn = DatabaseUtil.getConnection()) {
            String contentType = request.getContentType();
            if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
                handleImageUpload(request, response, user, conn);
            } else {
                handleRegularPost(request, response, user, conn);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    private void handleImageUpload(HttpServletRequest request, HttpServletResponse response,
                                   User user, Connection conn) throws Exception {
        Part imagePart = request.getPart("profilePicture");

        if (imagePart != null && imagePart.getSize() > 0) {
            // Read image data
            byte[] imageData;
            try (InputStream input = imagePart.getInputStream()) {
                imageData = input.readAllBytes();
            }

            // Update database
            PreparedStatement stmt = conn.prepareStatement(
                    "UPDATE users SET profile_image_data = ?, profile_pic_path = ? WHERE user_id = ?"
            );
            stmt.setBytes(1, imageData);
            stmt.setString(2, "/profile-image?userId=" + user.getUserId()); // THIS IS CRITICAL
            stmt.setInt(3, user.getUserId());

            int result = stmt.executeUpdate();

            if (result > 0) {
                // Update user object
                user.setProfilePicPath("/profile-image?userId=" + user.getUserId());
                HttpSession session = request.getSession();
                session.setAttribute("user", user);
                request.setAttribute("success", "Profile picture updated successfully!");
            } else {
                request.setAttribute("error", "Failed to update profile picture");
            }
        } else {
            request.setAttribute("error", "Please select an image file to upload");
        }
    }

    private void handleRegularPost(HttpServletRequest request, HttpServletResponse response,
                                   User user, Connection conn) throws Exception {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("updateInfo".equals(action)) {
            String firstName = request.getParameter("firstName");
            String lastName = request.getParameter("lastName");
            String email = request.getParameter("email");
            String phone = request.getParameter("phone");
            String address = request.getParameter("address");
            String gender = request.getParameter("gender");
            String country = request.getParameter("country");
            String dateOfBirthStr = request.getParameter("dateOfBirth");

            // Validate
            if (firstName == null || firstName.trim().isEmpty() ||
                    lastName == null || lastName.trim().isEmpty() ||
                    email == null || email.trim().isEmpty()) {
                request.setAttribute("error", "First name, last name, and email are required");
                return;
            }

            PreparedStatement stmt = conn.prepareStatement(
                    "UPDATE users SET first_name = ?, last_name = ?, email = ?, phone = ?, " +
                            "address = ?, gender = ?, country = ?, date_of_birth = ? WHERE user_id = ?"
            );
            stmt.setString(1, firstName.trim());
            stmt.setString(2, lastName.trim());
            stmt.setString(3, email.trim());
            stmt.setString(4, phone != null ? phone.trim() : null);
            stmt.setString(5, address != null ? address.trim() : null);
            stmt.setString(6, gender != null ? gender.trim() : null);
            stmt.setString(7, country != null ? country.trim() : null);

            if (dateOfBirthStr != null && !dateOfBirthStr.trim().isEmpty()) {
                java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                java.util.Date dateOfBirth = sdf.parse(dateOfBirthStr);
                stmt.setDate(8, new java.sql.Date(dateOfBirth.getTime()));
            } else {
                stmt.setNull(8, java.sql.Types.DATE);
            }

            stmt.setInt(9, user.getUserId());

            int result = stmt.executeUpdate();

            if (result > 0) {
                // Update user object
                user.setFirstName(firstName.trim());
                user.setLastName(lastName.trim());
                user.setEmail(email.trim());
                user.setPhone(phone != null ? phone.trim() : null);
                user.setAddress(address != null ? address.trim() : null);
                user.setGender(gender != null ? gender.trim() : null);
                user.setCountry(country != null ? country.trim() : null);

                if (dateOfBirthStr != null && !dateOfBirthStr.trim().isEmpty()) {
                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd");
                    java.util.Date dateOfBirth = sdf.parse(dateOfBirthStr);
                    user.setDateOfBirth(dateOfBirth);
                } else {
                    user.setDateOfBirth(null);
                }

                session.setAttribute("user", user);
                request.setAttribute("success", "Profile updated successfully!");
            }
        } else if ("changePassword".equals(action)) {
            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");

            // Validate
            if (currentPassword == null || newPassword == null || confirmPassword == null ||
                    currentPassword.isEmpty() || newPassword.isEmpty() || confirmPassword.isEmpty()) {
                request.setAttribute("error", "All password fields are required");
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("error", "New passwords do not match");
                return;
            }

            if (newPassword.length() < 6) {
                request.setAttribute("error", "New password must be at least 6 characters");
                return;
            }

            // Verify current password
            PreparedStatement checkStmt = conn.prepareStatement(
                    "SELECT password_hash FROM users WHERE user_id = ?"
            );
            checkStmt.setInt(1, user.getUserId());
            ResultSet rs = checkStmt.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("password_hash");
                if (!BCrypt.checkpw(currentPassword, storedHash)) {
                    request.setAttribute("error", "Current password is incorrect");
                    return;
                }

                // Update password
                String newHash = BCrypt.hashpw(newPassword, BCrypt.gensalt());
                PreparedStatement updateStmt = conn.prepareStatement(
                        "UPDATE users SET password_hash = ? WHERE user_id = ?"
                );
                updateStmt.setString(1, newHash);
                updateStmt.setInt(2, user.getUserId());

                int result = updateStmt.executeUpdate();
                if (result > 0) {
                    request.setAttribute("success", "Password changed successfully!");
                }
            }
        }
    }
}