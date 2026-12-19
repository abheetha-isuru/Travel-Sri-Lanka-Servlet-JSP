
package com.travelsrilanka.util;

import org.mindrot.jbcrypt.BCrypt;

public class SecurityUtil {

    // Password hashing with BCrypt
    public static String hashPassword(String plainPassword) {
        return BCrypt.hashpw(plainPassword, BCrypt.gensalt(12));
    }

    // Handles both BCrypt AND plain text passwords
    public static boolean verifyPassword(String plainPassword, String storedHash) {
        if (storedHash == null || plainPassword == null) {
            return false;
        }

        // Check if it's a BCrypt hash (starts with $2a$ or $2y$ and is 60 chars)
        if (storedHash.startsWith("$2a$") || storedHash.startsWith("$2y$")) {
            try {
                return BCrypt.checkpw(plainPassword, storedHash);
            } catch (Exception e) {
                // Fall through to plain text comparison
            }
        }

        // If not BCrypt, try plain text comparison
        return plainPassword.equals(storedHash);
    }

    // XSS Protection
    public static String sanitizeInput(String input) {
        if (input == null) return null;

        return input.replaceAll("<", "&lt;")
                .replaceAll(">", "&gt;")
                .replaceAll("\"", "&quot;")
                .replaceAll("'", "&#x27;")
                .replaceAll("/", "&#x2F;")
                .replaceAll("&", "&amp;");
    }

    // Input validation
    public static boolean isValidEmail(String email) {
        return email != null && email.matches("^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$");
    }

    public static boolean isValidPassword(String password) {
        return password != null && password.length() >= 6;
    }

    public static boolean isValidName(String name) {
        return name != null && name.trim().length() >= 2 && name.matches("^[A-Za-z\\s]+$");
    }

    // Helper method to migrate plain text to BCrypt
    public static String migrateToBCrypt(String plainPassword, String currentHash) {
        if (currentHash == null || currentHash.isEmpty()) {
            return hashPassword(plainPassword);
        }

        // If already BCrypt, return as-is
        if (currentHash.startsWith("$2a$") || currentHash.startsWith("$2y$")) {
            return currentHash;
        }

        // If plain text, convert to BCrypt
        return hashPassword(plainPassword);
    }
}
