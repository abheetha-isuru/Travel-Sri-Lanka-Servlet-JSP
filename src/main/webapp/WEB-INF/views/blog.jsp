<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Blog - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        .read-more-btn {
            color: #348f50;
            text-decoration: none;
            font-weight: 500;
            cursor: pointer;
        }
        .read-more-btn:hover {
            text-decoration: underline;
        }
        .full-text {
            display: none;
        }
    </style>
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
                <a href="${pageContext.request.contextPath}/blog" class="active">Blog</a>
                <a href="${pageContext.request.contextPath}/services">Services</a>
                <a href="${pageContext.request.contextPath}/contact">Contact</a>
            </nav>
            <div class="user-menu">
                <c:choose>
                    <c:when test="${sessionScope.user != null}">
                        <span>Welcome, ${sessionScope.user.firstName}</span>
                        <a href="${pageContext.request.contextPath}/profile" class="btn btn-secondary">Profile</a>
                        <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/auth?action=login" class="btn btn-primary">Login</a>
                        <a href="${pageContext.request.contextPath}/auth?action=register" class="btn btn-secondary">Register</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </header>

    <section class="section">
        <div class="container">
            <h1 class="section-title">Travel Blog</h1>
            <p class="section-subtitle">Discover Sri Lanka through our travel experiences and guides</p>
            
            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>
            
            <div class="blog-grid">
            
            <c:forEach var="post" items="${posts}">
                <div class="blog-card">
                    <c:if test="${not empty post.image_path}">
                        <div class="blog-card-image">
                            <c:choose>
                                <c:when test="${fn:contains(post.image_path, '/uploads/blog/')}">
                                    <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/uploads/blog/')}" />
                                </c:when>
                                <c:otherwise>
                                    <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/travel-images/blog/')}" />
                                </c:otherwise>
                            </c:choose>
                            <img src="${pageContext.request.contextPath}/blog-image?file=${fileName}" alt="Blog Image">
                        </div>
                    </c:if>
                    <div class="blog-card-content">
                        <h3 class="blog-card-title">${post.title}</h3>
                        <div class="blog-card-meta">
                            <span>By ${post.author}</span>
                            <span><fmt:formatDate value="${post.created_at}" pattern="MMM dd, yyyy"/></span>
                        </div>
                        <p class="blog-card-excerpt">
                            <span class="excerpt-text">
                                <c:choose>
                                    <c:when test="${fn:length(post.content) > 150}">
                                        <span class="short-text">${fn:substring(post.content, 0, 150)}...</span>
                                        <span class="full-text" style="display: none;">${post.content}</span>
                                    </c:when>
                                    <c:otherwise>
                                        ${post.content}
                                    </c:otherwise>
                                </c:choose>
                            </span>
                            <c:if test="${fn:length(post.content) > 150}">
                                <br><a href="javascript:void(0)" class="read-more-btn" onclick="toggleReadMore(this)">Read More</a>
                            </c:if>
                        </p>
                        <div class="blog-card-stats">
                            <span>❤️ ${post.like_count}</span>
                            <span>💬 ${post.comment_count}</span>
                            <c:if test="${post.avg_rating > 0}">
                                <span>⭐ ${post.avg_rating}</span>
                            </c:if>
                        </div>
                        <a href="${pageContext.request.contextPath}/blog/view?id=${post.post_id}" class="btn btn-primary">View More</a>
                    </div>
                </div>
            </c:forEach>
            </div>
            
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
            <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru.</p>
        </div>
    </footer>

    <script>
        function toggleReadMore(btn) {
            const excerpt = btn.closest('.blog-card-excerpt');
            const shortText = excerpt.querySelector('.short-text');
            const fullText = excerpt.querySelector('.full-text');
            
            if (fullText.style.display === 'none' || !fullText.style.display) {
                shortText.style.display = 'none';
                fullText.style.display = 'inline';
                btn.textContent = 'Read Less';
            } else {
                shortText.style.display = 'inline';
                fullText.style.display = 'none';
                btn.textContent = 'Read More';
            }
        }
        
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
