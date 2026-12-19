package com.travelsrilanka.controller;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class BlogController extends HttpServlet {
    private static final int POSTS_PER_PAGE = 6;
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        
        if (pathInfo != null && pathInfo.equals("/view")) {
            handleBlogDetail(request, response);
        } else {
            handleBlogList(request, response);
        }
    }
    
    private void handleBlogDetail(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String postIdParam = request.getParameter("id");
        if (postIdParam == null) {
            response.sendRedirect(request.getContextPath() + "/blog");
            return;
        }
        
        try {
            int postId = Integer.parseInt(postIdParam);
            
            try (Connection conn = DatabaseUtil.getConnection()) {
                String sql = "SELECT bp.*, u.first_name, u.last_name, " +
                            "(SELECT COUNT(*) FROM likes l WHERE l.post_id = bp.post_id) as like_count, " +
                            "(SELECT AVG(rating_value) FROM ratings r WHERE r.post_id = bp.post_id) as avg_rating, " +
                            "(SELECT COUNT(*) FROM comments c WHERE c.post_id = bp.post_id) as comment_count " +
                            "FROM blog_posts bp " +
                            "JOIN users u ON bp.admin_id = u.user_id " +
                            "WHERE bp.post_id = ? AND bp.status = 'PUBLISHED'";
                
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, postId);
                ResultSet rs = stmt.executeQuery();
                
                if (rs.next()) {
                    Map<String, Object> post = new HashMap<>();
                    post.put("post_id", rs.getInt("post_id"));
                    post.put("title", rs.getString("title"));
                    post.put("content", rs.getString("content"));
                    post.put("image_path", rs.getString("image_path"));
                    post.put("author", rs.getString("first_name") + " " + rs.getString("last_name"));
                    post.put("created_at", rs.getTimestamp("created_at"));
                    post.put("like_count", rs.getInt("like_count"));
                    post.put("avg_rating", rs.getDouble("avg_rating"));
                    post.put("comment_count", rs.getInt("comment_count"));
                    
                    // Get comments
                    PreparedStatement commentStmt = conn.prepareStatement(
                        "SELECT c.*, u.first_name, u.last_name FROM comments c " +
                        "JOIN users u ON c.user_id = u.user_id " +
                        "WHERE c.post_id = ? ORDER BY c.created_at ASC"
                    );
                    commentStmt.setInt(1, postId);
                    ResultSet commentRs = commentStmt.executeQuery();
                    
                    List<Map<String, Object>> comments = new ArrayList<>();
                    while (commentRs.next()) {
                        Map<String, Object> comment = new HashMap<>();
                        comment.put("content", commentRs.getString("content"));
                        comment.put("user_name", commentRs.getString("first_name") + " " + commentRs.getString("last_name"));
                        comment.put("created_at", commentRs.getTimestamp("created_at"));
                        comments.add(comment);
                    }
                    post.put("comments", comments);
                    
                    request.setAttribute("post", post);
                    request.getRequestDispatcher("/WEB-INF/views/blog-detail.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/blog");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/blog");
        }
    }
    
    private void handleBlogList(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int page = 1;
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                try {
                    page = Integer.parseInt(pageParam);
                    if (page < 1) page = 1;
                } catch (NumberFormatException e) {
                    page = 1;
                }
            }
            
            int offset = (page - 1) * POSTS_PER_PAGE;
            
            try (Connection conn = DatabaseUtil.getConnection()) {
                PreparedStatement countStmt = conn.prepareStatement(
                    "SELECT COUNT(*) FROM blog_posts WHERE status = 'PUBLISHED'"
                );
                ResultSet countRs = countStmt.executeQuery();
                int totalPosts = 0;
                if (countRs.next()) {
                    totalPosts = countRs.getInt(1);
                }
                
                int totalPages = (int) Math.ceil((double) totalPosts / POSTS_PER_PAGE);
                
                String sql = "SELECT bp.*, u.first_name, u.last_name, " +
                            "(SELECT COUNT(*) FROM likes l WHERE l.post_id = bp.post_id) as like_count, " +
                            "(SELECT AVG(rating_value) FROM ratings r WHERE r.post_id = bp.post_id) as avg_rating, " +
                            "(SELECT COUNT(*) FROM comments c WHERE c.post_id = bp.post_id) as comment_count " +
                            "FROM blog_posts bp " +
                            "JOIN users u ON bp.admin_id = u.user_id " +
                            "WHERE bp.status = 'PUBLISHED' " +
                            "ORDER BY bp.created_at DESC " +
                            "LIMIT ? OFFSET ?";
                
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, POSTS_PER_PAGE);
                stmt.setInt(2, offset);
                
                ResultSet rs = stmt.executeQuery();
                List<Map<String, Object>> posts = new ArrayList<>();
                
                while (rs.next()) {
                    Map<String, Object> post = new HashMap<>();
                    post.put("post_id", rs.getInt("post_id"));
                    post.put("title", rs.getString("title"));
                    post.put("content", rs.getString("content"));
                    post.put("image_path", rs.getString("image_path"));
                    post.put("author", rs.getString("first_name") + " " + rs.getString("last_name"));
                    post.put("created_at", rs.getTimestamp("created_at"));
                    post.put("like_count", rs.getInt("like_count"));
                    post.put("avg_rating", rs.getDouble("avg_rating"));
                    post.put("comment_count", rs.getInt("comment_count"));
                    posts.add(post);
                }
                
                request.setAttribute("posts", posts);
                request.setAttribute("currentPage", page);
                request.setAttribute("totalPages", totalPages);
                request.setAttribute("totalPosts", totalPosts);
                
            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("error", "Error loading blog posts: " + e.getMessage());
                request.setAttribute("posts", new ArrayList<>());
                request.setAttribute("currentPage", 1);
                request.setAttribute("totalPages", 0);
                request.setAttribute("totalPosts", 0);
            }
            
            request.getRequestDispatcher("/WEB-INF/views/blog.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error processing blog request");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        doGet(request, response);
    }
}
