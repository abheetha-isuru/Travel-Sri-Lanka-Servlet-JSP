package com.travelsrilanka.servlet;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

public class BlogImageServlet extends HttpServlet {
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String fileName = request.getParameter("file");
        if (fileName == null) {
            response.sendError(404);
            return;
        }
        
        // Try both path formats
        String imagePath1 = "/uploads/blog/" + fileName;
        String imagePath2 = "/travel-images/blog/" + fileName;
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Try first path format
            PreparedStatement stmt = conn.prepareStatement(
                "SELECT image_data FROM blog_posts WHERE image_path = ? OR image_path = ?"
            );
            stmt.setString(1, imagePath1);
            stmt.setString(2, imagePath2);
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
        
        // Return placeholder image
        response.setContentType("image/svg+xml");
        String placeholder = "<svg width=\"400\" height=\"200\" xmlns=\"http://www.w3.org/2000/svg\">" +
                           "<rect width=\"400\" height=\"200\" fill=\"#f8f9fa\"/>" +
                           "<text x=\"200\" y=\"100\" text-anchor=\"middle\" fill=\"#6c757d\" font-size=\"16\">Image Not Available</text>" +
                           "</svg>";
        response.getOutputStream().write(placeholder.getBytes());
        response.getOutputStream().flush();
    }
}
