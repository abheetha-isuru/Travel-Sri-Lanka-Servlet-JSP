package com.travelsrilanka.controller;

import com.travelsrilanka.dao.UserDAO;
import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;
import org.mindrot.jbcrypt.BCrypt;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.text.SimpleDateFormat;

public class AuthController extends HttpServlet {
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("login".equals(action)) {
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
        } else if ("register".equals(action)) {
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
        } else if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("login".equals(action)) {
            handleLogin(request, response);
        } else if ("register".equals(action)) {
            handleRegister(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        System.out.println("=== LOGIN ATTEMPT ===");
        System.out.println("Email: " + email);
        System.out.println("Password: " + password);

        try (Connection conn = DatabaseUtil.getConnection()) {
            // Load user with profile image path AND new fields
            PreparedStatement stmt = conn.prepareStatement(
                    "SELECT user_id, email, password_hash, first_name, last_name, phone, gender, country, date_of_birth, role, profile_pic_path FROM users WHERE email = ?"
            );
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                String storedHash = rs.getString("password_hash");

                System.out.println("User found in database");
                System.out.println("Stored hash: " + storedHash);
                System.out.println("Hash length: " + (storedHash != null ? storedHash.length() : "null"));

                // FIXED: Check password with BOTH BCrypt AND plain text
                boolean passwordValid = checkPassword(password, storedHash);

                System.out.println("Password check result: " + passwordValid);

                if (passwordValid) {
                    User user = new User();
                    user.setUserId(rs.getInt("user_id"));
                    user.setEmail(rs.getString("email"));
                    user.setPasswordHash(rs.getString("password_hash"));
                    user.setFirstName(rs.getString("first_name"));
                    user.setLastName(rs.getString("last_name"));
                    user.setPhone(rs.getString("phone"));
                    user.setGender(rs.getString("gender"));
                    user.setCountry(rs.getString("country"));
                    user.setDateOfBirth(rs.getDate("date_of_birth"));
                    user.setRole(rs.getString("role"));
                    user.setProfilePicPath(rs.getString("profile_pic_path"));

                    HttpSession session = request.getSession();
                    session.setAttribute("user", user);

                    System.out.println("Login SUCCESS for: " + email);

                    // If password was plain text, upgrade to BCrypt
                    if (storedHash != null && !storedHash.startsWith("$2")) {
                        System.out.println("Upgrading plain text password to BCrypt...");
                        upgradePasswordToBCrypt(conn, user.getUserId(), password);
                    }

                    response.sendRedirect(request.getContextPath() + "/");
                } else {
                    System.out.println("Password INVALID");
                    request.setAttribute("error", "Invalid email or password");
                    request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
                }
            } else {
                System.out.println("User NOT found: " + email);
                request.setAttribute("error", "Invalid email or password");
                request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
            }
        } catch (Exception e) {
            System.err.println("Login error: " + e.getMessage());
            e.printStackTrace();
            request.setAttribute("error", "Login failed: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
        }
    }

    // FIXED: Handles both BCrypt and plain text passwords
    private boolean checkPassword(String plainPassword, String storedHash) {
        if (storedHash == null || plainPassword == null) {
            return false;
        }

        // Check if it's a BCrypt hash (starts with $2a$ or $2y$)
        if (storedHash.startsWith("$2a$") || storedHash.startsWith("$2y$")) {
            try {
                return BCrypt.checkpw(plainPassword, storedHash);
            } catch (Exception e) {
                System.err.println("BCrypt check failed: " + e.getMessage());
                return false;
            }
        } else {
            // Plain text comparison
            System.out.println("Using plain text comparison");
            System.out.println("Input: " + plainPassword);
            System.out.println("Stored: " + storedHash);
            return plainPassword.equals(storedHash);
        }
    }

    private void upgradePasswordToBCrypt(Connection conn, int userId, String plainPassword) {
        try {
            String bcryptHash = BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));

            PreparedStatement updateStmt = conn.prepareStatement(
                    "UPDATE users SET password_hash = ? WHERE user_id = ?"
            );
            updateStmt.setString(1, bcryptHash);
            updateStmt.setInt(2, userId);
            updateStmt.executeUpdate();

            System.out.println("Password upgraded to BCrypt for user ID: " + userId);
        } catch (Exception e) {
            System.err.println("Failed to upgrade password: " + e.getMessage());
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String gender = request.getParameter("gender");
        String country = request.getParameter("country");
        String dateOfBirthStr = request.getParameter("dateOfBirth");

        // Validate required fields
        if (firstName == null || firstName.trim().isEmpty() ||
                lastName == null || lastName.trim().isEmpty() ||
                email == null || email.trim().isEmpty() ||
                phone == null || phone.trim().isEmpty() ||
                password == null || password.trim().isEmpty() ||
                gender == null || gender.trim().isEmpty() ||
                country == null || country.trim().isEmpty() ||
                dateOfBirthStr == null || dateOfBirthStr.trim().isEmpty()) {
            request.setAttribute("error", "All fields are required");
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
            return;
        }

        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match");
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
            return;
        }

        // Age validation
        try {
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            java.util.Date dateOfBirth = sdf.parse(dateOfBirthStr);

            // Calculate age
            java.util.Calendar today = java.util.Calendar.getInstance();
            java.util.Calendar birthDate = java.util.Calendar.getInstance();
            birthDate.setTime(dateOfBirth);
            int age = today.get(java.util.Calendar.YEAR) - birthDate.get(java.util.Calendar.YEAR);

            if (today.get(java.util.Calendar.MONTH) < birthDate.get(java.util.Calendar.MONTH) ||
                    (today.get(java.util.Calendar.MONTH) == birthDate.get(java.util.Calendar.MONTH) &&
                            today.get(java.util.Calendar.DAY_OF_MONTH) < birthDate.get(java.util.Calendar.DAY_OF_MONTH))) {
                age--;
            }

            if (age < 18) {
                request.setAttribute("error", "You must be at least 18 years old to register");
                request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
                return;
            }

            try {
                String hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt(12));
                User user = new User(email, hashedPassword, firstName, lastName, phone, gender, country, dateOfBirth);

                if (userDAO.createUser(user)) {
                    request.setAttribute("success", "Registration successful! Please login.");
                    request.getRequestDispatcher("/WEB-INF/views/auth/login.jsp").forward(request, response);
                } else {
                    request.setAttribute("error", "Registration failed");
                    request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
                }
            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("error", "Registration failed: " + e.getMessage());
                request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
            }
        } catch (java.text.ParseException e) {
            request.setAttribute("error", "Invalid date format. Please use YYYY-MM-DD format.");
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Registration failed: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/auth/register.jsp").forward(request, response);
        }
    }
}