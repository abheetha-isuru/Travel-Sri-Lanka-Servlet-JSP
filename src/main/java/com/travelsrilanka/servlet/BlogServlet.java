package com.travelsrilanka.servlet;

import com.travelsrilanka.util.DatabaseUtil;
import com.travelsrilanka.model.User;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import java.util.UUID;

@MultipartConfig(
    maxFileSize = 1024 * 1024 * 5, // 5MB
    maxRequestSize = 1024 * 1024 * 10 // 10MB
)
public class BlogServlet extends HttpServlet {
    
    private static final String UPLOAD_DIR = "uploads/blog";
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }
        
        String action = request.getParameter("action");
        
        switch (action) {
            case "create":
                createBlogPost(request, response, user);
                break;
            case "update":
                updateBlogPost(request, response);
                break;
            case "delete":
                deleteBlogPost(request, response);
                break;
            case "updateStatus":
                updateBlogStatus(request, response);
                break;
        }
    }
    
    private void createBlogPost(HttpServletRequest request, HttpServletResponse response, User user) throws ServletException, IOException {
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        Part imagePart = request.getPart("image");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "INSERT INTO blog_posts (title, content, image_path, image_data, admin_id, status) VALUES (?, ?, ?, ?, ?, 'PUBLISHED')";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, title);
            stmt.setString(2, content);
            
            if (imagePart != null && imagePart.getSize() > 0) {
                // Read image data
                byte[] imageData;
                try (InputStream input = imagePart.getInputStream()) {
                    imageData = input.readAllBytes();
                }
                
                String fileName = "blog_" + System.currentTimeMillis() + ".jpg";
                String imagePath = "/uploads/blog/" + fileName;
                
                stmt.setString(3, imagePath);
                stmt.setBytes(4, imageData);
            } else {
                stmt.setNull(3, java.sql.Types.VARCHAR);
                stmt.setNull(4, java.sql.Types.LONGVARBINARY);
            }
            
            stmt.setInt(5, user.getUserId());
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                request.getSession().setAttribute("success", "Blog post published successfully!");
            } else {
                request.getSession().setAttribute("error", "Failed to publish blog post");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Database error: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin");
    }
    
    private void updateBlogPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int postId = Integer.parseInt(request.getParameter("postId"));
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        Part imagePart = request.getPart("image");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            if (imagePart != null && imagePart.getSize() > 0) {
                // Read image data
                byte[] imageData;
                try (InputStream input = imagePart.getInputStream()) {
                    imageData = input.readAllBytes();
                }
                
                String fileName = "blog_" + System.currentTimeMillis() + ".jpg";
                String imagePath = "/uploads/blog/" + fileName;
                
                String updateSql = "UPDATE blog_posts SET title = ?, content = ?, image_path = ?, image_data = ? WHERE post_id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setString(1, title);
                updateStmt.setString(2, content);
                updateStmt.setString(3, imagePath);
                updateStmt.setBytes(4, imageData);
                updateStmt.setInt(5, postId);
                updateStmt.executeUpdate();
            } else {
                String updateSql = "UPDATE blog_posts SET title = ?, content = ? WHERE post_id = ?";
                PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                updateStmt.setString(1, title);
                updateStmt.setString(2, content);
                updateStmt.setInt(3, postId);
                updateStmt.executeUpdate();
            }
            
            request.getSession().setAttribute("success", "Blog post updated successfully!");
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Database error: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin");
    }
    
    private void deleteBlogPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int postId = Integer.parseInt(request.getParameter("postId"));
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String deleteComments = "DELETE FROM comments WHERE post_id = ?";
            PreparedStatement commentStmt = conn.prepareStatement(deleteComments);
            commentStmt.setInt(1, postId);
            commentStmt.executeUpdate();
            
            String deleteLikes = "DELETE FROM likes WHERE post_id = ?";
            PreparedStatement likeStmt = conn.prepareStatement(deleteLikes);
            likeStmt.setInt(1, postId);
            likeStmt.executeUpdate();
            
            String deleteRatings = "DELETE FROM ratings WHERE post_id = ?";
            PreparedStatement ratingStmt = conn.prepareStatement(deleteRatings);
            ratingStmt.setInt(1, postId);
            ratingStmt.executeUpdate();
            
            String imageSql = "SELECT image_path FROM blog_posts WHERE post_id = ?";
            PreparedStatement imageStmt = conn.prepareStatement(imageSql);
            imageStmt.setInt(1, postId);
            ResultSet rs = imageStmt.executeQuery();
            
            if (rs.next() && rs.getString("image_path") != null) {
                String imagePath = rs.getString("image_path");
                String fullPath = request.getServletContext().getRealPath("") + imagePath;
                File imageFile = new File(fullPath);
                if (imageFile.exists()) {
                    imageFile.delete();
                }
            }
            
            String deletePost = "DELETE FROM blog_posts WHERE post_id = ?";
            PreparedStatement postStmt = conn.prepareStatement(deletePost);
            postStmt.setInt(1, postId);
            int rows = postStmt.executeUpdate();
            
            if (rows > 0) {
                request.getSession().setAttribute("success", "Blog post deleted successfully!");
            } else {
                request.getSession().setAttribute("error", "Failed to delete blog post");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Database error: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin");
    }
    
    private void updateBlogStatus(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int postId = Integer.parseInt(request.getParameter("postId"));
        String status = request.getParameter("status");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "UPDATE blog_posts SET status = ? WHERE post_id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, status);
            stmt.setInt(2, postId);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                request.getSession().setAttribute("success", "Blog post status updated!");
            } else {
                request.getSession().setAttribute("error", "Failed to update status");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Database error: " + e.getMessage());
        }
        
        response.sendRedirect(request.getContextPath() + "/admin");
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
