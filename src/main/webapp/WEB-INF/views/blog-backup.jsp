<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blog - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>
    <header class="header">
        <div class="nav-container">
            <a href="${pageContext.request.contextPath}/" class="logo">
                <img src="${pageContext.request.contextPath}/images/logo.png" alt="Travel Sri Lanka" style="height: 30px; margin-right: 10px; vertical-align: middle;">
                Travel Sri Lanka
            </a>
            <nav class="nav-menu">
                <a href="${pageContext.request.contextPath}/">Home</a>
                <a href="${pageContext.request.contextPath}/blog">Blog</a>
                <a href="${pageContext.request.contextPath}/services">Services</a>
                <a href="${pageContext.request.contextPath}/contact">Contact</a>
            </nav>
            <div class="user-menu">
                <c:choose>
                    <c:when test="${sessionScope.user != null}">
                        <span>Welcome, ${sessionScope.user.firstName}</span>
                        <c:if test="${sessionScope.user.admin}">
                            <a href="${pageContext.request.contextPath}/admin" class="btn btn-secondary">Admin</a>
                        </c:if>
                        <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/auth?action=login" class="btn btn-secondary">Login</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </header>

    <section class="section">
        <div class="container">
            <h1 class="section-title">Travel Insights & Guides</h1>
            
            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>
            
            <c:forEach var="post" items="${posts}">
                <div class="blog-post">
                    <div class="blog-header">
                        <h2 class="blog-title">${post.title}</h2>
                        <div class="blog-meta">
                            Published by ${post.author} | <fmt:formatDate value="${post.created_at}" pattern="MMM dd, yyyy"/>
                            | Likes: ${post.likes} | Rating: <fmt:formatNumber value="${post.rating}" maxFractionDigits="1"/>★
                        </div>
                    </div>
                    <div class="blog-content">
                        <c:if test="${not empty post.image_path}">
                            <img src="${pageContext.request.contextPath}${post.image_path}" alt="Blog Image" 
                                 style="width: 100%; max-width: 500px; height: 250px; object-fit: cover; border-radius: 8px; margin-bottom: 1rem;">
                        </c:if>
                        
                        <!-- Blog Content with Read More -->
                        <div class="blog-text" data-post-id="${post.post_id}">
                            <c:choose>
                                <c:when test="${fn:length(post.content) > 300}">
                                    <p class="content-preview">
                                        ${fn:substring(post.content, 0, 300)}...
                                        <br><br>
                                        <button class="btn btn-link read-more-btn" onclick="toggleContent(${post.post_id})" style="color: #348f50; text-decoration: none; padding: 0; font-weight: 600;">
                                            Read More →
                                        </button>
                                    </p>
                                    <p class="content-full" style="display: none;">
                                        ${post.content}
                                        <br><br>
                                        <button class="btn btn-link read-less-btn" onclick="toggleContent(${post.post_id})" style="color: #348f50; text-decoration: none; padding: 0; font-weight: 600;">
                                            ← Read Less
                                        </button>
                                    </p>
                                </c:when>
                                <c:otherwise>
                                    <p>${post.content}</p>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                    
                    <c:if test="${sessionScope.user != null}">
                        <div class="blog-actions">
                            <form method="post" style="display: inline;">
                                <input type="hidden" name="action" value="like">
                                <input type="hidden" name="postId" value="${post.post_id}">
                                <button type="submit" class="btn btn-secondary">❤️ Like</button>
                            </form>
                            
                            <div style="display: inline-block; margin-left: 1rem;">
                                <span>Rate: </span>
                                <c:forEach var="i" begin="1" end="5">
                                    <button onclick="ratePost(${post.post_id}, ${i})" class="star-btn">⭐</button>
                                </c:forEach>
                            </div>
                            
                            <div style="margin-top: 1rem;">
                                <form method="post">
                                    <input type="hidden" name="action" value="comment">
                                    <input type="hidden" name="postId" value="${post.post_id}">
                                    <input type="text" name="content" placeholder="Add a comment..." class="form-control" style="display: inline-block; width: 70%;">
                                    <button type="submit" class="btn btn-primary">Comment</button>
                                </form>
                            </div>
                        </div>
                    </c:if>
                    
                    <c:if test="${sessionScope.user == null}">
                        <div class="blog-actions">
                            <p><a href="${pageContext.request.contextPath}/auth?action=login">Login</a> to like, rate, and comment on posts.</p>
                        </div>
                <!-- Show Comments -->
                <div style="margin-top: 1rem; padding-top: 1rem; border-top: 1px solid #e1e8ed;">
                    <h4>Comments</h4>
                    <c:forEach var="comment" items="${post.comments}">
                        <div style="margin-bottom: 1rem; padding: 0.5rem; background: #f8f9fa; border-radius: 4px;">
                            <strong>${comment.user_name}:</strong> ${comment.content}
                            <small style="color: #5d6d7e; display: block;">
                                <fmt:formatDate value="${comment.created_at}" pattern="MMM dd, yyyy HH:mm"/>
                            </small>
                        </div>
                    </c:forEach>
                    
                    <c:if test="${empty post.comments}">
                        <p style="color: #5d6d7e;">No comments yet. Be the first to comment!</p>
                    </c:if>
                </div>
            </c:forEach>
            
            <!-- Pagination -->
            <c:if test="${totalPages > 1}">
                <div class="pagination-container" style="text-align: center; margin: 3rem 0;">
                    <div class="pagination">
                        <c:if test="${currentPage > 1}">
                            <a href="?page=${currentPage - 1}" class="btn btn-secondary">← Previous</a>
                        </c:if>
                        
                        <c:forEach begin="1" end="${totalPages}" var="pageNum">
                            <c:choose>
                                <c:when test="${pageNum == currentPage}">
                                    <span class="btn btn-primary" style="margin: 0 0.2rem;">${pageNum}</span>
                                </c:when>
                                <c:otherwise>
                                    <a href="?page=${pageNum}" class="btn btn-secondary" style="margin: 0 0.2rem;">${pageNum}</a>
                                </c:otherwise>
                            </c:choose>
                        </c:forEach>
                        
                        <c:if test="${currentPage < totalPages}">
                            <a href="?page=${currentPage + 1}" class="btn btn-secondary">Next →</a>
                        </c:if>
                    </div>
                    <p style="margin-top: 1rem; color: #666;">
                        Showing page ${currentPage} of ${totalPages} (${totalPosts} total posts)
                    </p>
                </div>
            </c:if>
            
            <c:if test="${empty posts}">
                <div class="text-center">
                    <h3>No blog posts available</h3>
                    <p>Check back later for travel insights and guides.</p>
                </div>
            </c:if>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
        </div>
    </footer>

    <script>
        function ratePost(postId, rating) {
            const form = document.createElement('form');
            form.method = 'POST';
            form.innerHTML = `
                <input type="hidden" name="action" value="rate">
                <input type="hidden" name="postId" value="${postId}">
                <input type="hidden" name="rating" value="${rating}">
            `;
            document.body.appendChild(form);
            form.submit();
        }
        
        // Read More/Less functionality
        function toggleContent(postId) {
            const blogText = document.querySelector(`[data-post-id="${postId}"]`);
            const preview = blogText.querySelector('.content-preview');
            const full = blogText.querySelector('.content-full');
            
            if (preview.style.display !== 'none') {
                preview.style.display = 'none';
                full.style.display = 'block';
            } else {
                preview.style.display = 'block';
                full.style.display = 'none';
            }
        }
    </script>
</body>
</html>
