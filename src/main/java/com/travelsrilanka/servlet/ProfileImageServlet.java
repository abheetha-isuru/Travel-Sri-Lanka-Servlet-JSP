package com.travelsrilanka.servlet;

import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;

@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class ProfileImageServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }
        
        Part imagePart = request.getPart("profilePicture");
        
        if (imagePart != null && imagePart.getSize() > 0) {
            try (Connection conn = DatabaseUtil.getConnection()) {
                
                // Read image data
                byte[] imageData;
                try (InputStream input = imagePart.getInputStream()) {
                    imageData = input.readAllBytes();
                }
                
                // Generate path
                String fileName = "profile_" + user.getUserId() + ".jpg";
                String imagePath = "/travel-images/profiles/" + fileName;
                
                // Update database
                PreparedStatement stmt = conn.prepareStatement(
                    "UPDATE users SET profile_image_data = ?, profile_pic_path = ? WHERE user_id = ?"
                );
                stmt.setBytes(1, imageData);
                stmt.setString(2, imagePath);
                stmt.setInt(3, user.getUserId());
                
                int result = stmt.executeUpdate();
                
                if (result > 0) {
                    user.setProfilePicPath(imagePath);
                    session.setAttribute("user", user);
                    request.getSession().setAttribute("success", "Profile picture updated!");
                } else {
                    request.getSession().setAttribute("error", "Failed to update profile picture");
                }
                
            } catch (Exception e) {
                e.printStackTrace();
                request.getSession().setAttribute("error", "Error: " + e.getMessage());
            }
        }
        
        response.sendRedirect(request.getContextPath() + "/profile");
    }
}
