package com.travelsrilanka.controller;

import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class BlogActionController extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }
        
        User user = (User) session.getAttribute("user");
        String action = request.getParameter("action");
        int postId = Integer.parseInt(request.getParameter("postId"));
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            if ("like".equals(action)) {
                // Toggle like
                PreparedStatement checkStmt = conn.prepareStatement("SELECT like_id FROM likes WHERE user_id = ? AND post_id = ?");
                checkStmt.setInt(1, user.getUserId());
                checkStmt.setInt(2, postId);
                ResultSet rs = checkStmt.executeQuery();
                
                if (rs.next()) {
                    // Unlike
                    PreparedStatement deleteStmt = conn.prepareStatement("DELETE FROM likes WHERE user_id = ? AND post_id = ?");
                    deleteStmt.setInt(1, user.getUserId());
                    deleteStmt.setInt(2, postId);
                    deleteStmt.executeUpdate();
                } else {
                    // Like
                    PreparedStatement insertStmt = conn.prepareStatement("INSERT INTO likes (user_id, post_id) VALUES (?, ?)");
                    insertStmt.setInt(1, user.getUserId());
                    insertStmt.setInt(2, postId);
                    insertStmt.executeUpdate();
                }
            } else if ("rate".equals(action)) {
                int rating = Integer.parseInt(request.getParameter("rating"));
                
                // Insert or update rating
                PreparedStatement stmt = conn.prepareStatement(
                    "INSERT INTO ratings (user_id, post_id, rating_value) VALUES (?, ?, ?) " +
                    "ON DUPLICATE KEY UPDATE rating_value = ?"
                );
                stmt.setInt(1, user.getUserId());
                stmt.setInt(2, postId);
                stmt.setInt(3, rating);
                stmt.setInt(4, rating);
                stmt.executeUpdate();
            } else if ("comment".equals(action)) {
                String content = request.getParameter("content");
                
                PreparedStatement stmt = conn.prepareStatement("INSERT INTO comments (user_id, post_id, content) VALUES (?, ?, ?)");
                stmt.setInt(1, user.getUserId());
                stmt.setInt(2, postId);
                stmt.setString(3, content);
                stmt.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error processing " + action + ". Please try again.");
        }
        
        // Redirect back to blog detail page
        response.sendRedirect(request.getContextPath() + "/blog/view?id=" + postId);
    }
}
