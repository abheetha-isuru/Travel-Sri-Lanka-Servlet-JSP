package com.travelsrilanka.servlet;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

public class ImageTestServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null) {
            response.sendError(404);
            return;
        }
        
        // Reconstruct the full path as stored in database
        String fullPath = pathInfo.startsWith("/") ? pathInfo : "/" + pathInfo;
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT image_data FROM blog_posts WHERE image_path = ?"
            );
            stmt.setString(1, fullPath);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                byte[] imageData = rs.getBytes("image_data");
                if (imageData != null && imageData.length > 0) {
                    response.setContentType("image/png");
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
}
