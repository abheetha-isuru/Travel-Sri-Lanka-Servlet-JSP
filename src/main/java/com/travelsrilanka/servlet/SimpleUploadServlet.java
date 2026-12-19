package com.travelsrilanka.servlet;

import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.*;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.UUID;

@WebServlet("/upload-image")
@MultipartConfig(maxFileSize = 5 * 1024 * 1024) // 5MB
public class SimpleUploadServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        String uploadType = request.getParameter("type"); // "profile" or "blog"
        
        try {
            Part filePart = request.getPart("file");
            if (filePart == null || filePart.getSize() == 0) {
                request.setAttribute("error", "No file selected");
                forwardToOriginalPage(request, response, uploadType);
                return;
            }
            
            String fileName = getFileName(filePart);
            if (fileName == null || fileName.isEmpty()) {
                request.setAttribute("error", "Invalid file name");
                forwardToOriginalPage(request, response, uploadType);
                return;
            }
            
            // Generate unique filename
            String extension = fileName.substring(fileName.lastIndexOf("."));
            String uniqueFileName = UUID.randomUUID().toString() + extension;
            
            // Determine upload directory
            String uploadDir = "profile".equals(uploadType) ? "profiles" : "blog";
            String uploadPath = "/home/aetos/travel-uploads/" + uploadDir + "/";
            
            // Create directory if not exists
            File dir = new File(uploadPath);
            if (!dir.exists()) {
                dir.mkdirs();
            }
            
            // Save file
            File uploadFile = new File(uploadPath + uniqueFileName);
            try (InputStream input = filePart.getInputStream();
                 FileOutputStream output = new FileOutputStream(uploadFile)) {
                
                byte[] buffer = new byte[1024];
                int bytesRead;
                while ((bytesRead = input.read(buffer)) != -1) {
                    output.write(buffer, 0, bytesRead);
                }
            }
            
            // Update database
            String relativePath = "/uploads/" + uploadDir + "/" + uniqueFileName;
            updateDatabase(user, uploadType, relativePath);
            
            request.setAttribute("success", "Image uploaded successfully!");
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Upload failed: " + e.getMessage());
        }
        
        forwardToOriginalPage(request, response, uploadType);
    }
    
    private void updateDatabase(User user, String type, String path) throws Exception {
        try (Connection conn = DatabaseUtil.getConnection()) {
            if ("profile".equals(type)) {
                PreparedStatement stmt = conn.prepareStatement(
                    "UPDATE users SET profile_pic_path = ? WHERE user_id = ?");
                stmt.setString(1, path);
                stmt.setInt(2, user.getUserId());
                stmt.executeUpdate();
                user.setProfilePicPath(path);
            }
        }
    }
    
    private void forwardToOriginalPage(HttpServletRequest request, HttpServletResponse response, String type) 
            throws ServletException, IOException {
        if ("profile".equals(type)) {
            response.sendRedirect(request.getContextPath() + "/profile");
        } else {
            response.sendRedirect(request.getContextPath() + "/admin");
        }
    }
    
    private String getFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] tokens = contentDisp.split(";");
        for (String token : tokens) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf("=") + 2, token.length() - 1);
            }
        }
        return "";
    }
}
