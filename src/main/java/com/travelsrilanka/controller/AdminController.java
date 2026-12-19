package com.travelsrilanka.controller;

import com.travelsrilanka.model.User;
import com.travelsrilanka.util.DatabaseUtil;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class AdminController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (!user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // Get ALL service applications
            String appSql = "SELECT a.*, u.first_name, u.last_name, u.email FROM applications a " +
                    "JOIN users u ON a.user_id = u.user_id ORDER BY a.created_at DESC";
            PreparedStatement appStmt = conn.prepareStatement(appSql);
            ResultSet appRs = appStmt.executeQuery();

            List<Map<String, Object>> applications = new ArrayList<>();
            while (appRs.next()) {
                Map<String, Object> app = new HashMap<>();
                app.put("app_id", appRs.getInt("app_id"));
                app.put("user_name", appRs.getString("first_name") + " " + appRs.getString("last_name"));
                app.put("user_email", appRs.getString("email"));
                app.put("application_type", appRs.getString("application_type"));
                app.put("details", appRs.getString("details"));
                app.put("status", appRs.getString("status"));
                app.put("admin_notes", appRs.getString("admin_notes"));
                app.put("created_at", appRs.getTimestamp("created_at"));
                applications.add(app);
            }

            // Get contact messages
            String contactSql = "SELECT * FROM contacts ORDER BY created_at DESC";
            PreparedStatement contactStmt = conn.prepareStatement(contactSql);
            ResultSet contactRs = contactStmt.executeQuery();

            List<Map<String, Object>> contacts = new ArrayList<>();
            while (contactRs.next()) {
                Map<String, Object> contact = new HashMap<>();
                contact.put("contact_id", contactRs.getInt("contact_id"));
                contact.put("name", contactRs.getString("name"));
                contact.put("email", contactRs.getString("email"));
                contact.put("subject", contactRs.getString("subject"));
                contact.put("message", contactRs.getString("message"));
                contact.put("status", contactRs.getString("status"));
                contact.put("created_at", contactRs.getTimestamp("created_at"));
                contacts.add(contact);
            }

            // Get ALL blog posts
            String blogSql = "SELECT bp.*, u.first_name, u.last_name FROM blog_posts bp " +
                    "JOIN users u ON bp.admin_id = u.user_id ORDER BY bp.created_at DESC";
            PreparedStatement blogStmt = conn.prepareStatement(blogSql);
            ResultSet blogRs = blogStmt.executeQuery();

            List<Map<String, Object>> blogPosts = new ArrayList<>();
            while (blogRs.next()) {
                Map<String, Object> post = new HashMap<>();
                post.put("post_id", blogRs.getInt("post_id"));
                post.put("title", blogRs.getString("title"));
                post.put("content", blogRs.getString("content"));
                post.put("status", blogRs.getString("status"));
                post.put("image_path", blogRs.getString("image_path"));
                post.put("author", blogRs.getString("first_name") + " " + blogRs.getString("last_name"));
                post.put("created_at", blogRs.getTimestamp("created_at"));
                blogPosts.add(post);
            }

            request.setAttribute("applications", applications);
            request.setAttribute("contacts", contacts);
            request.setAttribute("blogPosts", blogPosts);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading admin data: " + e.getMessage());
        }

        request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/auth?action=login");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (!user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // Check if it's a file upload request
            if (ServletFileUpload.isMultipartContent(request)) {
                handleFileUpload(request, response, user, conn);
            } else {
                handleRegularPost(request, response, user, conn);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error: " + e.getMessage());
        }

        response.sendRedirect(request.getContextPath() + "/admin");
    }

    private void handleFileUpload(HttpServletRequest request, HttpServletResponse response, User user, Connection conn) throws Exception {
        DiskFileItemFactory factory = new DiskFileItemFactory();
        ServletFileUpload upload = new ServletFileUpload(factory);

        List<FileItem> items = upload.parseRequest(request);
        String title = null;
        String content = null;
        String imagePath = null;
        String action = null;
        int postId = 0;

        for (FileItem item : items) {
            if (item.isFormField()) {
                if ("title".equals(item.getFieldName())) {
                    title = item.getString("UTF-8");
                } else if ("content".equals(item.getFieldName())) {
                    content = item.getString("UTF-8");
                } else if ("action".equals(item.getFieldName())) {
                    action = item.getString("UTF-8");
                } else if ("postId".equals(item.getFieldName())) {
                    try {
                        postId = Integer.parseInt(item.getString("UTF-8"));
                    } catch (NumberFormatException e) {
                        // Ignore if not a number
                    }
                }
            } else if ("image".equals(item.getFieldName()) && item.getSize() > 0) {
                // Validate image file
                String contentType = item.getContentType();
                if (!contentType.startsWith("image/")) {
                    throw new Exception("Please upload an image file only");
                }

                // Store image in database
                String fileName = System.currentTimeMillis() + "_" + item.getName();
                byte[] imageData = item.get();

                // We'll store the filename as path and image data separately
                imagePath = fileName;

                // Store image data for later database insertion
                request.setAttribute("imageData", imageData);
            }
        }

        if (title != null && content != null) {
            byte[] imageData = (byte[]) request.getAttribute("imageData");

            // Check if this is an update or create operation
            if ("updateBlogPost".equals(action) && postId > 0) {
                // UPDATE existing blog post
                if (imageData != null) {
                    // Update WITH new image
                    PreparedStatement stmt = conn.prepareStatement(
                            "UPDATE blog_posts SET title = ?, content = ?, image_path = ?, image_blob = ? WHERE post_id = ?"
                    );
                    stmt.setString(1, title);
                    stmt.setString(2, content);
                    stmt.setString(3, imagePath);
                    stmt.setBytes(4, imageData);
                    stmt.setInt(5, postId);
                    stmt.executeUpdate();
                } else {
                    // Update WITHOUT changing image
                    PreparedStatement stmt = conn.prepareStatement(
                            "UPDATE blog_posts SET title = ?, content = ? WHERE post_id = ?"
                    );
                    stmt.setString(1, title);
                    stmt.setString(2, content);
                    stmt.setInt(3, postId);
                    stmt.executeUpdate();
                }
            } else {
                // CREATE new blog post
                PreparedStatement stmt = conn.prepareStatement(
                        "INSERT INTO blog_posts (admin_id, title, content, image_path, image_blob, status) VALUES (?, ?, ?, ?, ?, 'PUBLISHED')"
                );
                stmt.setInt(1, user.getUserId());
                stmt.setString(2, title);
                stmt.setString(3, content);
                stmt.setString(4, imagePath);
                stmt.setBytes(5, imageData);
                stmt.executeUpdate();
            }
        }
    }

    private void handleRegularPost(HttpServletRequest request, HttpServletResponse response, User user, Connection conn) throws Exception {
        String action = request.getParameter("action");

        if ("updateApplication".equals(action)) {
            int appId = Integer.parseInt(request.getParameter("appId"));
            String status = request.getParameter("status");
            String notes = request.getParameter("notes");

            PreparedStatement stmt = conn.prepareStatement("UPDATE applications SET status = ? WHERE app_id = ?");
            stmt.setString(1, status);
            stmt.setInt(2, appId);
            stmt.executeUpdate();

        } else if ("updateBlogPost".equals(action)) {
            int postId = Integer.parseInt(request.getParameter("postId"));
            String status = request.getParameter("status");

            PreparedStatement stmt = conn.prepareStatement("UPDATE blog_posts SET status = ? WHERE post_id = ?");
            stmt.setString(1, status);
            stmt.setInt(2, postId);
            stmt.executeUpdate();
        }
    }
}