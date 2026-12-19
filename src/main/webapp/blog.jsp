<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.travelsrilanka.util.DatabaseUtil" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<%
// Load blog posts with interactions
try (Connection conn = DatabaseUtil.getConnection()) {
    String sql = "SELECT bp.*, u.first_name, u.last_name, " +
                "(SELECT COUNT(*) FROM likes l WHERE l.post_id = bp.post_id) as like_count, " +
                "(SELECT AVG(rating_value) FROM ratings r WHERE r.post_id = bp.post_id) as avg_rating, " +
                "(SELECT COUNT(*) FROM comments c WHERE c.post_id = bp.post_id) as comment_count " +
                "FROM blog_posts bp " +
                "JOIN users u ON bp.admin_id = u.user_id " +
                "WHERE bp.status = 'PUBLISHED' ORDER BY bp.created_at DESC";
    PreparedStatement stmt = conn.prepareStatement(sql);
    ResultSet rs = stmt.executeQuery();

    java.util.List<java.util.Map<String, Object>> posts = new java.util.ArrayList<>();
    while (rs.next()) {
        java.util.Map<String, Object> post = new java.util.HashMap<>();
        post.put("post_id", rs.getInt("post_id"));
        post.put("title", rs.getString("title"));
        post.put("content", rs.getString("content"));
        post.put("author", rs.getString("first_name") + " " + rs.getString("last_name"));
        post.put("created_at", rs.getTimestamp("created_at"));
        post.put("image_path", rs.getString("image_path"));
        post.put("like_count", rs.getInt("like_count"));
        post.put("avg_rating", rs.getDouble("avg_rating"));
        post.put("comment_count", rs.getInt("comment_count"));

        // Load comments for this post
        PreparedStatement commentStmt = conn.prepareStatement(
            "SELECT c.*, u.first_name, u.last_name FROM comments c " +
            "JOIN users u ON c.user_id = u.user_id WHERE c.post_id = ? ORDER BY c.created_at DESC LIMIT 3"
        );
        commentStmt.setInt(1, rs.getInt("post_id"));
        ResultSet commentRs = commentStmt.executeQuery();

        java.util.List<java.util.Map<String, Object>> comments = new java.util.ArrayList<>();
        while (commentRs.next()) {
            java.util.Map<String, Object> comment = new java.util.HashMap<>();
            comment.put("content", commentRs.getString("content"));
            comment.put("user_name", commentRs.getString("first_name") + " " + commentRs.getString("last_name"));
            comment.put("created_at", commentRs.getTimestamp("created_at"));
            comments.add(comment);
        }
        post.put("comments", comments);

        posts.add(post);
    }

    request.setAttribute("posts", posts);
} catch (Exception e) {
    request.setAttribute("error", "Error loading blog posts: " + e.getMessage());
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blog - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <header class="header">
        <div class="nav-container">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Travel Sri Lanka" style="height: 30px; margin-right: 10px; vertical-align: middle;">
                Travel Sri Lanka
            </a>
            <nav class="nav-menu" id="navMenu">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/blog">Blog</a>
                <a href="${pageContext.request.contextPath}/services">Services</a>
                <a href="${pageContext.request.contextPath}/contact">Contact</a>
            </nav>
            <div class="user-menu">
                <c:choose>
                    <c:when test="${sessionScope.user != null}">
                        <div style="display: flex; align-items: center; gap: 0.5rem;">
                            <c:choose>
                                <c:when test="${not empty sessionScope.user.profilePicPath}">
                                    <img src="${pageContext.request.contextPath}${sessionScope.user.profilePicPath}"
                                         alt="Profile" style="width: 30px; height: 30px; border-radius: 50%; object-fit: cover;">
                                </c:when>
                                <c:otherwise>
                                    <img src="${pageContext.request.contextPath}/images/profile-placeholder.svg"
                                         alt="Profile" style="width: 30px; height: 30px; border-radius: 50%;">
                                </c:otherwise>
                            </c:choose>
                            <span>Welcome, ${sessionScope.user.firstName}</span>
                        </div>
                        <a href="${pageContext.request.contextPath}/profile" class="btn btn-secondary">Profile</a>
                        <c:if test="${sessionScope.user.admin}">
                            <a href="${pageContext.request.contextPath}/admin" class="btn btn-secondary">Admin</a>
                        </c:if>
                        <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/auth?action=login" class="btn btn-secondary">Login</a>
                        <a href="${pageContext.request.contextPath}/auth?action=register" class="btn btn-primary">Register</a>
                    </c:otherwise>
                </c:choose>
            </div>
            <button class="mobile-menu-toggle" onclick="toggleMobileMenu()">☰</button>
        </div>
    </header>

    <section class="section">
        <div class="container">
            <h1 class="section-title">Travel Insights & Guides</h1>

            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>

            <div class="blog-grid">
                <c:forEach var="post" items="${posts}">
                    <div class="blog-card">
                        <c:if test="${not empty post.image_path}">
                            <div class="blog-image">
                                <img src="${pageContext.request.contextPath}/${post.image_path}" alt="Blog Image">
                            </div>
                        </c:if>

                        <div class="blog-card-content">
                            <h3 class="blog-card-title">${post.title}</h3>
                            <div class="blog-meta">
                                By ${post.author} | <fmt:formatDate value="${post.created_at}" pattern="MMM dd, yyyy"/>
                            </div>
                            <p class="blog-excerpt">${fn:substring(post.content, 0, 120)}...</p>

                            <div class="blog-stats">
                                <span class="stat">❤️ ${post.like_count}</span>
                                <span class="stat">⭐ ${post.avg_rating > 0 ? String.format("%.1f", post.avg_rating) : "0.0"}</span>
                                <span class="stat">💬 ${post.comment_count}</span>
                            </div>

                            <c:if test="${sessionScope.user != null}">
                                <div class="blog-actions">
                                    <div class="action-row">
                                        <button onclick="toggleLike(${post.post_id})" class="action-btn like-btn" id="like-${post.post_id}">
                                            ❤️ Like
                                        </button>
                                    </div>

                                    <div class="rating-section">
                                        <span>Rate:</span>
                                        <div class="star-rating" data-post-id="${post.post_id}">
                                            <c:forEach var="i" begin="1" end="5">
                                                <button onclick="ratePost(${post.post_id}, ${i})" class="star-btn" data-rating="${i}">⭐</button>
                                            </c:forEach>
                                        </div>
                                    </div>

                                    <div class="comment-section">
                                        <input type="text" id="comment-${post.post_id}" placeholder="Add comment..." class="comment-input">
                                        <button onclick="addComment(${post.post_id})" class="action-btn comment-btn">Comment</button>
                                    </div>

                                    <div class="comments-list" id="comments-${post.post_id}">
                                        <c:forEach var="comment" items="${post.comments}">
                                            <div class="comment">
                                                <strong>${comment.user_name}:</strong> ${comment.content}
                                                <div class="comment-time"><fmt:formatDate value="${comment.created_at}" pattern="MMM dd, HH:mm"/></div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </div>
                            </c:if>

                            <c:if test="${sessionScope.user != null && sessionScope.user.admin}">
                                <div class="admin-actions" style="margin-top: 1rem; padding-top: 1rem; border-top: 1px solid #eee;">
                                    <button onclick="editBlogPost(${post.post_id}, '${fn:escapeXml(post.title)}', '${fn:escapeXml(post.content)}')"
                                            class="btn btn-secondary btn-sm">Edit</button>
                                    <button onclick="deleteBlogPost(${post.post_id})"
                                            class="btn btn-danger btn-sm">Delete</button>
                                </div>

                                <!-- Edit Form (Hidden) -->
                                <div id="edit-form-${post.post_id}" class="edit-form" style="display: none; margin-top: 1rem; padding: 1rem; background: #f8f9fa; border-radius: 8px;">
                                    <form method="post" action="${pageContext.request.contextPath}/admin/blog" enctype="multipart/form-data">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="postId" value="${post.post_id}">
                                        <div class="form-group">
                                            <label>Title</label>
                                            <input type="text" name="title" value="${post.title}" class="form-control" required>
                                        </div>
                                        <div class="form-group">
                                            <label>Content</label>
                                            <textarea name="content" class="form-control" rows="4" required>${post.content}</textarea>
                                        </div>
                                        <div class="form-group">
                                            <label>Update Image (Optional)</label>
                                            <input type="file" name="image" class="form-control" accept="image/*">
                                        </div>
                                        <div class="form-row">
                                            <button type="submit" class="btn btn-primary btn-sm">Save Changes</button>
                                            <button type="button" onclick="cancelEdit(${post.post_id})" class="btn btn-secondary btn-sm">Cancel</button>
                                        </div>
                                    </form>
                                </div>
                            </c:if>

                            <c:if test="${sessionScope.user == null}">
                                <div class="login-prompt">
                                    <a href="${pageContext.request.contextPath}/auth?action=login" class="login-link">Login to interact with posts</a>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </c:forEach>
            </div>

            <c:if test="${empty posts}">
                <div class="empty-state">
                    <h3>No blog posts available</h3>
                    <p>Check back later for travel insights and guides.</p>
                </div>
            </c:if>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <p>&copy; 026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru.</p>
        </div>
    </footer>

    <script src="${pageContext.request.contextPath}/js/main.js"></script>
    <script>
        // SET THIS VARIABLE - it's the most important part!
        var ctx = '${pageContext.request.contextPath}';

        function toggleLike(postId) {
            if (!${sessionScope.user != null}) {
                alert('Please login to like posts');
                return;
            }

            $.ajax({
                url: ctx + '/blog-action',  // FIXED: using ctx variable
                type: 'POST',
                data: {
                    action: 'like',
                    postId: postId
                },
                success: function(response) {
                    console.log('Like response:', response);
                    const btn = $('#like-' + postId);
                    btn.toggleClass('liked');
                    location.reload();
                },
                error: function(xhr, status, error) {
                    console.error('Like error:', error);
                    alert('Error liking post. Please try again.');
                }
            });
        }

        function ratePost(postId, rating) {
            if (!${sessionScope.user != null}) {
                alert('Please login to rate posts');
                return;
            }

            $.ajax({
                url: ctx + '/blog-action',  // FIXED: using ctx variable
                type: 'POST',
                data: {
                    action: 'rate',
                    postId: postId,
                    rating: rating
                },
                success: function(response) {
                    console.log('Rating response:', response);
                    location.reload();
                },
                error: function(xhr, status, error) {
                    console.error('Rating error:', error);
                    alert('Error rating post. Please try again.');
                }
            });
        }

        function addComment(postId) {
            if (!${sessionScope.user != null}) {
                alert('Please login to comment on posts');
                return;
            }

            const content = $('#comment-' + postId).val().trim();
            if (!content) {
                alert('Please enter a comment');
                return;
            }

            $.ajax({
                url: ctx + '/blog-action',  // FIXED: using ctx variable
                type: 'POST',
                data: {
                    action: 'comment',
                    postId: postId,
                    content: content
                },
                success: function(response) {
                    console.log('Comment response:', response);
                    $('#comment-' + postId).val('');
                    location.reload();
                },
                error: function(xhr, status, error) {
                    console.error('Comment error:', error);
                    alert('Error adding comment. Please try again.');
                }
            });
        }

        function editBlogPost(postId, title, content) {
            $('#edit-form-' + postId).show();
            $('html, body').animate({
                scrollTop: $('#edit-form-' + postId).offset().top - 100
            }, 500);
        }

        function cancelEdit(postId) {
            $('#edit-form-' + postId).hide();
        }

        function deleteBlogPost(postId) {
            if (confirm('Are you sure you want to delete this blog post? This action cannot be undone.')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = ctx + '/admin/blog';  // FIXED: using ctx variable

                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'delete';
                form.appendChild(actionInput);

                const postIdInput = document.createElement('input');
                postIdInput.type = 'hidden';
                postIdInput.name = 'postId';
                postIdInput.value = postId;
                form.appendChild(postIdInput);

                document.body.appendChild(form);
                form.submit();
            }
        }

        // Initialize interactions
        $(document).ready(function() {
            console.log('Blog page loaded');

            // Star hover effects
            $('.star-btn').hover(
                function() {
                    $(this).addClass('star-hover');
                    const rating = $(this).data('rating');
                    const container = $(this).closest('.star-rating');
                    container.find('.star-btn').each(function(index) {
                        if (index < rating) {
                            $(this).addClass('star-hover');
                        } else {
                            $(this).removeClass('star-hover');
                        }
                    });
                },
                function() {
                    $('.star-btn').removeClass('star-hover');
                }
            );
        });
    </script>
</body>
</html>
