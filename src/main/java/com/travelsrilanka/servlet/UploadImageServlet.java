package com.travelsrilanka.servlet;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

public class UploadImageServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null) {
            response.sendError(404);
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Try blog images first
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT image_data FROM blog_posts WHERE image_path = ?"
            );
            stmt.setString(1, pathInfo);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                byte[] imageData = rs.getBytes("image_data");
                if (imageData != null && imageData.length > 0) {
                    response.setContentType(getContentType(pathInfo));
                    response.setContentLength(imageData.length);
                    response.getOutputStream().write(imageData);
                    response.getOutputStream().flush();
                    return;
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        response.sendError(404);
    }
    
    private String getContentType(String fileName) {
        if (fileName.endsWith(".png")) return "image/png";
        if (fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) return "image/jpeg";
        if (fileName.endsWith(".gif")) return "image/gif";
        return "image/jpeg";
    }
}
