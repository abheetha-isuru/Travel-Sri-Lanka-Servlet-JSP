<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${post.title} - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        /* ADD ONLY THIS CSS TO FIX HEADER OVERLAP */
        body {
            padding-top: 80px; /* Add space for fixed header */
        }

        .header {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            z-index: 1000;
            background: white;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }

        /* EXACT SAME DESIGN AND POSITION as "Return to Home" button from login.jsp */
        .nav-back {
            position: fixed;
            top: 110px;
            left: 40px;
            padding: 12px 28px;
            background: white;
            color: #348f50;
            border: 2px solid #348f50;
            border-radius: var(--border-radius, 8px);
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
            box-shadow: 0 4px 20px rgba(52, 143, 80, 0.25);
            z-index: 100;
            font-size: 1rem;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .nav-back:hover {
            background: linear-gradient(135deg, #348f50, #56b4d3);
            color: white;
            transform: translateY(-3px);
            box-shadow: 0 8px 30px rgba(52, 143, 80, 0.35);
        }

        .nav-back:active {
            transform: translateY(0);
        }

        .nav-back svg {
            transition: transform 0.3s ease;
        }

        .nav-back:hover svg {
            transform: translateX(-3px);
        }

        /* Responsive adjustments - same as login.jsp */
        @media (max-width: 768px) {
            .nav-back {
                top: 90px;
                padding: 10px 20px;
                font-size: 0.9rem;
                left: 20px;
            }
        }

        @media (max-width: 480px) {
            .nav-back {
                top: 80px;
                padding: 8px 16px;
                font-size: 0.85rem;
                left: 15px;
            }
        }
    </style>
    <!-- Add jQuery -->
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body data-context-path="${pageContext.request.contextPath}">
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

<!-- EXACT SAME DESIGN AND POSITION as "Return to Home" button -->
<a href="${pageContext.request.contextPath}/blog" class="nav-back">
    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
        <path d="m15 18-6-6 6-6"/>
    </svg>
    Back to Articles
</a>

<section class="blog-detail-section">
    <div class="container">
        <!-- Navigation - REMOVED the old nav-back from here since we have it above -->

        <!-- Article Container -->
        <article class="article-container">
            <!-- Hero Section -->
            <header class="article-hero">
                <div class="hero-content">
                    <div class="article-category">Travel Guide</div>
                    <h1 class="article-title">${post.title}</h1>
                    <div class="article-subtitle">Discover the beauty and culture of Sri Lanka through our expert insights</div>

                    <div class="article-meta-bar">
                        <div class="author-section">
                            <div class="author-avatar">
                                <span>${post.author.substring(0,1).toUpperCase()}</span>
                            </div>
                            <div class="author-info">
                                <div class="author-name">${post.author}</div>
                                <div class="publish-info">
                                    <time><fmt:formatDate value="${post.created_at}" pattern="MMMM dd, yyyy"/></time>
                                    <span class="separator">•</span>
                                    <span>5 min read</span>
                                </div>
                            </div>
                        </div>

                        <div class="engagement-stats">
                            <div class="stat-item">
                                <span class="stat-number">${post.like_count}</span>
                                <span class="stat-label">Likes</span>
                            </div>
                            <div class="stat-item">
                                <span class="stat-number">${post.comment_count}</span>
                                <span class="stat-label">Comments</span>
                            </div>
                            <c:if test="${post.avg_rating > 0}">
                                <div class="stat-item">
                                    <span class="stat-number"><fmt:formatNumber value="${post.avg_rating}" pattern="#.##"/></span>
                                    <span class="stat-label">Rating</span>
                                </div>
                            </c:if>
                        </div>
                    </div>
                </div>
            </header>

            <!-- Featured Image -->
            <c:if test="${not empty post.image_path}">
                <div class="featured-image">
                    <c:choose>
                        <c:when test="${fn:contains(post.image_path, '/uploads/blog/')}">
                            <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/uploads/blog/')}" />
                        </c:when>
                        <c:otherwise>
                            <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/travel-images/blog/')}" />
                        </c:otherwise>
                    </c:choose>
                    <img src="${pageContext.request.contextPath}/blog-image?file=${fileName}" alt="${post.title}">
                </div>
            </c:if>

            <!-- Article Content -->
            <div class="article-body">
                <div class="content-wrapper">
                    <div class="article-content">
                        <p class="lead-paragraph">${fn:substring(post.content, 0, 200)}...</p>
                        <div class="content-text">
                            ${fn:substring(post.content, 200, -1)}
                        </div>
                    </div>

                    <!-- Engagement Section -->
                    <c:if test="${sessionScope.user != null}">
                        <div class="engagement-section">
                            <div class="engagement-header">
                                <h3>What did you think?</h3>
                                <p>Share your thoughts and rate this article</p>
                            </div>

                            <div class="engagement-actions">
                                <form method="post" action="${pageContext.request.contextPath}/blog-action" class="like-form">
                                    <input type="hidden" name="action" value="like">
                                    <input type="hidden" name="postId" value="${post.post_id}">
                                    <button type="submit" class="engagement-btn like-btn">
                                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                            <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/>
                                        </svg>
                                        <span>Like Article</span>
                                    </button>
                                </form>

                                <div class="rating-widget">
                                    <span class="rating-label">Rate this article:</span>
                                    <div class="star-rating">
                                        <c:forEach var="i" begin="1" end="5">
                                            <button onclick="ratePost(${post.post_id}, ${i})" class="star-btn" data-rating="${i}">
                                                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                                    <polygon points="12,2 15.09,8.26 22,9.27 17,14.14 18.18,21.02 12,17.77 5.82,21.02 7,14.14 2,9.27 8.91,8.26"/>
                                                </svg>
                                            </button>
                                        </c:forEach>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:if>
                </div>
            </div>

            <!-- Comments Section -->
            <section class="comments-section">
                <div class="comments-header">
                    <h2>Discussion</h2>
                    <span class="comment-count">${post.comment_count} ${post.comment_count == 1 ? 'comment' : 'comments'}</span>
                </div>

                <c:if test="${sessionScope.user != null}">
                    <div class="comment-composer">
                        <form method="post" action="${pageContext.request.contextPath}/blog-action" class="comment-form">
                            <input type="hidden" name="action" value="comment">
                            <input type="hidden" name="postId" value="${post.post_id}">
                            <div class="composer-header">
                                <div class="user-avatar">
                                    <span>${sessionScope.user.firstName.substring(0,1).toUpperCase()}</span>
                                </div>
                                <div class="composer-info">
                                    <span class="user-name">${sessionScope.user.firstName} ${sessionScope.user.lastName}</span>
                                </div>
                            </div>
                            <textarea name="content" placeholder="Share your thoughts about this article..." class="comment-textarea" rows="4" required></textarea>
                            <div class="composer-actions">
                                <button type="submit" class="publish-btn">Publish Comment</button>
                            </div>
                        </form>
                    </div>
                </c:if>

                <div class="comments-list">
                    <c:forEach var="comment" items="${post.comments}">
                        <div class="comment-item">
                            <div class="comment-avatar">
                                <span>${comment.user_name.substring(0,1).toUpperCase()}</span>
                            </div>
                            <div class="comment-body">
                                <div class="comment-header">
                                    <span class="commenter-name">${comment.user_name}</span>
                                    <time class="comment-time">
                                        <fmt:formatDate value="${comment.created_at}" pattern="MMM dd, yyyy"/>
                                    </time>
                                </div>
                                <div class="comment-content">
                                    <p>${comment.content}</p>
                                </div>
                            </div>
                        </div>
                    </c:forEach>

                    <c:if test="${empty post.comments}">
                        <div class="empty-comments">
                            <div class="empty-icon">
                                <svg width="48" height="48" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5">
                                    <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                                </svg>
                            </div>
                            <h3>Start the conversation</h3>
                            <p>Be the first to share your thoughts about this article.</p>
                        </div>
                    </c:if>
                </div>
            </section>
        </article>
    </div>
</section>

<footer class="footer">
    <div class="container">
        <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
    </div>
</footer>

<script>
    // Get context path from data attribute
    function getContextPath() {
        const body = document.body;
        if (body && body.getAttribute('data-context-path')) {
            return body.getAttribute('data-context-path');
        }
        return '';
    }

    // Set global context path
    window.contextPath = getContextPath();
    console.log('Context path:', window.contextPath);
    console.log('Blog action URL:', window.contextPath + '/blog-action');

    // Rating function using AJAX
    function ratePost(postId, rating) {
        if (!window.contextPath) {
            console.error('Context path not found!');
            alert('Error: Application context not found. Please refresh the page.');
            return;
        }

        const url = window.contextPath + '/blog-action';
        console.log('Rating post:', postId, 'with rating:', rating);
        console.log('AJAX URL:', url);

        $.ajax({
            url: url,
            type: 'POST',
            data: {
                action: 'rate',
                postId: postId,
                rating: rating
            },
            success: function(response) {
                console.log('Rating successful:', response);
                location.reload();
            },
            error: function(xhr, status, error) {
                console.error('Rating failed:');
                console.error('Status:', status);
                console.error('Error:', error);
                console.error('Response:', xhr.responseText);
                console.error('Full URL:', url);

                if (xhr.status === 404) {
                    alert('Error: The rating service is not available (404). Please check if the server is running.');
                } else if (xhr.status === 500) {
                    alert('Server error occurred. Please try again later.');
                } else {
                    alert('Error processing rating. Please try again.');
                }
            }
        });
    }

    // Test if the servlet is accessible
    $(document).ready(function() {
        if (window.contextPath) {
            console.log('Testing blog-action servlet accessibility...');
            $.ajax({
                url: window.contextPath + '/blog-action',
                type: 'GET',
                complete: function(xhr) {
                    console.log('Test result: Status', xhr.status);
                    if (xhr.status === 405) {
                        console.log('Good: BlogActionController is accessible (405 Method Not Allowed expected for GET)');
                    } else if (xhr.status === 404) {
                        console.error('Error: BlogActionController NOT FOUND (404)');
                        console.error('Please check:');
                        console.error('1. Is BlogActionController deployed?');
                        console.error('2. Is it mapped to /blog-action in web.xml?');
                        console.error('3. Check server logs for deployment errors');
                    }
                }
            });
        }
    });
</script>
</body>
</html>