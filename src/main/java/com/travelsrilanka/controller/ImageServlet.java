package com.travelsrilanka.controller;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class ImageServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.length() <= 1) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        
        String imagePath = pathInfo; // Keep the full path like /uploads/profiles/image.jpg
        
        // Try to serve file from uploads directory first
        String realPath = request.getServletContext().getRealPath(imagePath);
        java.io.File imageFile = new java.io.File(realPath);
        
        if (imageFile.exists() && imageFile.isFile()) {
            serveFileImage(response, imageFile, imagePath);
            return;
        }
        
        // Fallback: try database for existing images
        try (Connection conn = DatabaseUtil.getConnection()) {
            
            // Try to get profile image from database
            if (imagePath.contains("/profiles/")) {
                PreparedStatement stmt = conn.prepareStatement(
                    "SELECT profile_image_data FROM users WHERE profile_pic_path = ?"
                );
                stmt.setString(1, imagePath);
                ResultSet rs = stmt.executeQuery();
                
                if (rs.next()) {
                    byte[] imageData = rs.getBytes("profile_image_data");
                    if (imageData != null) {
                        serveImage(response, imageData, imagePath);
                        return;
                    }
                }
            }
            
            // Try to get blog image from database
            if (imagePath.contains("/blog/")) {
                PreparedStatement blogStmt = conn.prepareStatement(
                    "SELECT image_data FROM blog_posts WHERE image_path = ?"
                );
                blogStmt.setString(1, imagePath);
                ResultSet blogRs = blogStmt.executeQuery();
                
                if (blogRs.next()) {
                    byte[] imageData = blogRs.getBytes("image_data");
                    if (imageData != null) {
                        serveImage(response, imageData, imagePath);
                        return;
                    }
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        // If no image found, serve default placeholder
        serveDefaultImage(response, imagePath);
    }
    
    private void serveFileImage(HttpServletResponse response, java.io.File imageFile, String imagePath) 
            throws IOException {
        
        String contentType = getContentType(imagePath);
        response.setContentType(contentType);
        response.setContentLength((int) imageFile.length());
        
        // Set cache headers
        response.setHeader("Cache-Control", "public, max-age=31536000");
        response.setDateHeader("Expires", System.currentTimeMillis() + 31536000000L);
        
        try (java.io.FileInputStream fis = new java.io.FileInputStream(imageFile);
             OutputStream out = response.getOutputStream()) {
            
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = fis.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
            out.flush();
        }
    }
    
    private void serveImage(HttpServletResponse response, byte[] imageData, String imageName) 
            throws IOException {
        
        // Set content type based on file extension
        String contentType = getContentType(imageName);
        response.setContentType(contentType);
        response.setContentLength(imageData.length);
        
        // Set cache headers
        response.setHeader("Cache-Control", "public, max-age=31536000");
        response.setDateHeader("Expires", System.currentTimeMillis() + 31536000000L);
        
        try (OutputStream out = response.getOutputStream()) {
            out.write(imageData);
            out.flush();
        }
    }
    
    private void serveDefaultImage(HttpServletResponse response, String imageName) 
            throws IOException {
        
        response.setContentType("image/svg+xml");
        
        String svg;
        if (imageName.contains("profile")) {
            svg = generateProfilePlaceholder();
        } else {
            svg = generateBlogPlaceholder();
        }
        
        try (OutputStream out = response.getOutputStream()) {
            out.write(svg.getBytes("UTF-8"));
            out.flush();
        }
    }
    
    private String getContentType(String fileName) {
        String extension = fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();
        switch (extension) {
            case "jpg":
            case "jpeg":
                return "image/jpeg";
            case "png":
                return "image/png";
            case "gif":
                return "image/gif";
            case "webp":
                return "image/webp";
            case "svg":
                return "image/svg+xml";
            default:
                return "image/jpeg";
        }
    }
    
    private String generateProfilePlaceholder() {
        return "<svg width=\"120\" height=\"120\" viewBox=\"0 0 120 120\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">" +
               "<circle cx=\"60\" cy=\"60\" r=\"60\" fill=\"url(#gradient)\"/>" +
               "<circle cx=\"60\" cy=\"45\" r=\"18\" fill=\"white\"/>" +
               "<path d=\"M24 96C24 78 40 66 60 66C80 66 96 78 96 96\" fill=\"white\"/>" +
               "<defs>" +
               "<linearGradient id=\"gradient\" x1=\"0\" y1=\"0\" x2=\"120\" y2=\"120\" gradientUnits=\"userSpaceOnUse\">" +
               "<stop stop-color=\"#348f50\"/>" +
               "<stop offset=\"1\" stop-color=\"#56b4d3\"/>" +
               "</linearGradient>" +
               "</defs>" +
               "</svg>";
    }
    
    private String generateBlogPlaceholder() {
        return "<svg width=\"500\" height=\"250\" viewBox=\"0 0 500 250\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">" +
               "<rect width=\"500\" height=\"250\" fill=\"url(#gradient)\"/>" +
               "<text x=\"250\" y=\"125\" text-anchor=\"middle\" fill=\"white\" font-size=\"24\" font-family=\"Arial\">Travel Sri Lanka</text>" +
               "<defs>" +
               "<linearGradient id=\"gradient\" x1=\"0\" y1=\"0\" x2=\"500\" y2=\"250\" gradientUnits=\"userSpaceOnUse\">" +
               "<stop stop-color=\"#348f50\"/>" +
               "<stop offset=\"1\" stop-color=\"#56b4d3\"/>" +
               "</linearGradient>" +
               "</defs>" +
               "</svg>";
    }
}
