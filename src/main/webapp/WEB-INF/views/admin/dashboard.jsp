<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>
        .admin-nav-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin: 2rem 0;
        }
        .admin-nav-card {
            background: white;
            border-radius: 12px;
            padding: 2rem;
            text-align: center;
            cursor: pointer;
            transition: all 0.3s ease;
            border: 2px solid #f0f0f0;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        }
        .admin-nav-card:hover, .admin-nav-card.active {
            border-color: #348f50;
            transform: translateY(-5px);
            box-shadow: 0 5px 20px rgba(52, 143, 80, 0.2);
        }
        .nav-card-icon {
            font-size: 3rem;
            margin-bottom: 1rem;
        }
        .admin-nav-card h3 {
            color: #333;
            margin-bottom: 0.5rem;
        }
        .admin-nav-card p {
            color: #666;
            font-size: 0.9rem;
        }
        .admin-content-section {
            background: white;
            border-radius: 12px;
            padding: 2rem;
            margin-top: 2rem;
            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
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
            <a href="${pageContext.request.contextPath}/blog">Blog</a>
            <a href="${pageContext.request.contextPath}/services">Services</a>
            <a href="${pageContext.request.contextPath}/contact">Contact</a>
        </nav>
        <div class="user-menu">
            <span>Admin: ${sessionScope.user.firstName}</span>
            <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
        </div>
    </div>
</header>

<section class="section admin-section">
    <div class="container">
        <h1 class="section-title">Admin Dashboard</h1>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>

        <!-- Admin Navigation Cards -->
        <div class="admin-nav-grid">
            <div class="admin-nav-card" onclick="showSection('applications')">
                <div class="nav-card-icon">📋</div>
                <h3>Service Applications</h3>
                <p>${applications.size()} pending</p>
            </div>

            <div class="admin-nav-card" onclick="showSection('messages')">
                <div class="nav-card-icon">✉️</div>
                <h3>Contact Messages</h3>
                <p>${contacts.size()} new</p>
            </div>

            <div class="admin-nav-card" onclick="showSection('create-post')">
                <div class="nav-card-icon">📝</div>
                <h3>Create Blog Post</h3>
                <p>Write new content</p>
            </div>

            <div class="admin-nav-card" onclick="showSection('blog-posts')">
                <div class="nav-card-icon">📰</div>
                <h3>Published Posts</h3>
                <p>${blogPosts.size()} total</p>
            </div>
        </div>

        <!-- Service Applications Section -->
        <div id="applications-section" class="admin-content-section">
            <h2>Service Applications (${applications.size()} total)</h2>
            <c:forEach var="app" items="${applications}">
                <div class="card" style="margin-bottom: 1rem; border-left: 4px solid #348f50;">
                    <h4>Application #${app.app_id} - ${app.user_name} (${app.user_email})</h4>
                    <p><strong>Type:</strong> ${app.application_type}</p>
                    <p><strong>Details:</strong> ${app.details}</p>
                    <p><strong>Status:</strong>
                        <span class="status-badge status-${app.status.toLowerCase()}">${app.status}</span>
                    </p>
                    <p><strong>Applied:</strong> <fmt:formatDate value="${app.created_at}" pattern="MMM dd, yyyy HH:mm"/></p>

                    <form method="post" class="application-form" style="margin-top: 1rem;">
                        <input type="hidden" name="action" value="updateApplication">
                        <input type="hidden" name="appId" value="${app.app_id}">
                        <div class="form-row">
                            <div class="form-group">
                                <select name="status" class="form-control">
                                    <option value="PENDING" ${app.status == 'PENDING' ? 'selected' : ''}>Pending</option>
                                    <option value="APPROVED" ${app.status == 'APPROVED' ? 'selected' : ''}>Approved</option>
                                    <option value="REJECTED" ${app.status == 'REJECTED' ? 'selected' : ''}>Rejected</option>
                                    <option value="COMPLETED" ${app.status == 'COMPLETED' ? 'selected' : ''}>Completed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <input type="text" name="notes" placeholder="Admin notes..." class="form-control" value="${app.admin_notes}">
                            </div>
                            <div class="form-group">
                                <button type="submit" class="btn btn-primary">Update</button>
                            </div>
                        </div>
                    </form>
                </div>
            </c:forEach>

            <c:if test="${empty applications}">
                <p class="empty-state">No service applications found.</p>
            </c:if>
        </div>

        <!-- Contact Messages Section -->
        <div id="messages-section" class="admin-content-section" style="display: none;">
            <h2>Contact Messages (${contacts.size()} total)</h2>
            <c:forEach var="contact" items="${contacts}">
                <div class="card" style="margin-bottom: 1rem; border-left: 4px solid #56b4d3;">
                    <h4>${contact.name} (${contact.email})</h4>
                    <p><strong>Subject:</strong> ${contact.subject}</p>
                    <p><strong>Message:</strong> ${contact.message}</p>
                    <p><strong>Status:</strong> ${contact.status}</p>
                    <p><strong>Received:</strong> <fmt:formatDate value="${contact.created_at}" pattern="MMM dd, yyyy HH:mm"/></p>
                </div>
            </c:forEach>

            <c:if test="${empty contacts}">
                <p class="empty-state">No contact messages found.</p>
            </c:if>
        </div>

        <!-- Create Blog Post Section -->
        <div id="create-post-section" class="admin-content-section" style="display: none;">
            <h2>Create New Blog Post</h2>
            <form method="post" action="${pageContext.request.contextPath}/admin/blog" enctype="multipart/form-data" class="blog-form">
                <input type="hidden" name="action" value="create">
                <div class="form-group">
                    <label for="title">Post Title *</label>
                    <input type="text" id="title" name="title" class="form-control" required>
                </div>
                <div class="form-group">
                    <label for="content">Post Content *</label>
                    <textarea id="content" name="content" class="form-control" rows="8" required></textarea>
                </div>
                <div class="form-group">
                    <label for="image">Blog Image (Optional)</label>
                    <input type="file" id="image" name="image" class="form-control" accept="image/*" onchange="previewImage(this)">
                    <img id="imagePreview" style="display: none; max-width: 300px; margin-top: 1rem; border-radius: 8px;">
                </div>
                <button type="submit" class="btn btn-primary btn-full">Publish Blog Post</button>
            </form>
        </div>

        <!-- Blog Posts Section -->
        <div id="blog-posts-section" class="admin-content-section" style="display: none;">
            <h2>Published Blog Posts (${blogPosts.size()} total)</h2>
            <c:forEach var="post" items="${blogPosts}">
                <div class="card blog-post-card" style="margin-bottom: 1.5rem; border-left: 4px solid #1abc9c;">
                    <div class="blog-post-header">
                        <h4>${post.title}</h4>
                        <div class="blog-post-actions">
                            <button onclick="editPost(${post.post_id}, '${post.title}', '${post.content}')"
                                    class="btn btn-secondary btn-sm">Edit</button>
                            <button onclick="confirmDelete(${post.post_id})"
                                    class="btn btn-danger btn-sm">Delete</button>
                        </div>
                    </div>

                    <p>${fn:substring(post.content, 0, 200)}...</p>
                    <c:if test="${not empty post.image_path}">
                        <c:choose>
                            <c:when test="${fn:contains(post.image_path, '/uploads/blog/')}">
                                <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/uploads/blog/')}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="fileName" value="${fn:substringAfter(post.image_path, '/travel-images/blog/')}" />
                            </c:otherwise>
                        </c:choose>
                        <img src="${pageContext.request.contextPath}/blog-image?file=${fileName}" alt="Blog Image" style="max-width: 200px; border-radius: 4px;">
                    </c:if>

                    <div class="blog-post-meta">
                        <span><strong>Status:</strong> ${post.status}</span>
                        <span><strong>Author:</strong> ${post.author}</span>
                        <span><strong>Created:</strong> <fmt:formatDate value="${post.created_at}" pattern="MMM dd, yyyy HH:mm"/></span>
                    </div>

                    <!-- Edit Form (Hidden by default) -->
                    <!-- CHANGED: action from "/admin/blog" to "/admin" -->
                    <!-- CHANGED: action value from "update" to "updateBlogPost" -->
                    <form id="edit-form-${post.post_id}" class="edit-blog-form" method="post" action="${pageContext.request.contextPath}/admin" enctype="multipart/form-data" style="display: none; margin-top: 1rem; padding-top: 1rem; border-top: 2px solid #eee;">
                        <input type="hidden" name="action" value="updateBlogPost">
                        <input type="hidden" name="postId" value="${post.post_id}">
                        <div class="form-group">
                            <label>Title</label>
                            <input type="text" name="title" value="${post.title}" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label>Content</label>
                            <textarea name="content" class="form-control" rows="6" required>${post.content}</textarea>
                        </div>
                        <div class="form-group">
                            <label>Update Image (Leave empty to keep current)</label>
                            <input type="file" name="image" class="form-control" accept="image/*">
                        </div>
                        <div class="form-row">
                            <button type="submit" class="btn btn-primary">Save Changes</button>
                            <button type="button" onclick="cancelEdit(${post.post_id})" class="btn btn-secondary">Cancel</button>
                        </div>
                    </form>

                    <!-- Status Update Form -->
                    <form method="post" action="${pageContext.request.contextPath}/admin/blog" style="margin-top: 1rem;">
                        <input type="hidden" name="action" value="updateStatus">
                        <input type="hidden" name="postId" value="${post.post_id}">
                        <div class="form-row">
                            <select name="status" class="form-control" style="width: auto;">
                                <option value="PUBLISHED" ${post.status == 'PUBLISHED' ? 'selected' : ''}>Published</option>
                                <option value="DRAFT" ${post.status == 'DRAFT' ? 'selected' : ''}>Draft</option>
                                <option value="ARCHIVED" ${post.status == 'ARCHIVED' ? 'selected' : ''}>Archived</option>
                            </select>
                            <button type="submit" class="btn btn-secondary">Update Status</button>
                        </div>
                    </form>
                </div>
            </c:forEach>

            <c:if test="${empty blogPosts}">
                <p class="empty-state">No blog posts found.</p>
            </c:if>
        </div>
    </div>
</section>

<footer class="footer">
    <div class="container">
        <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
    </div>
</footer>

<script>
    function showSection(sectionId) {
        // Hide all sections
        $('.admin-content-section').hide();

        // Show selected section
        $('#' + sectionId + '-section').show();

        // Update active nav card
        $('.admin-nav-card').removeClass('active');
        $('.admin-nav-card').each(function() {
            if ($(this).attr('onclick').includes(sectionId)) {
                $(this).addClass('active');
            }
        });
    }

    function editPost(postId, title, content) {
        // Hide all edit forms
        $('.edit-blog-form').hide();

        // Show edit form for this post
        $('#edit-form-' + postId).show();

        // Scroll to the form
        $('html, body').animate({
            scrollTop: $('#edit-form-' + postId).offset().top - 100
        }, 500);
    }

    function cancelEdit(postId) {
        $('#edit-form-' + postId).hide();
    }

    function confirmDelete(postId) {
        Swal.fire({
            title: 'Are you sure?',
            text: "This will permanently delete the blog post and all associated comments!",
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#d33',
            cancelButtonColor: '#3085d6',
            confirmButtonText: 'Yes, delete it!',
            cancelButtonText: 'Cancel'
        }).then((result) => {
            if (result.isConfirmed) {
                // Submit delete form
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/admin/blog';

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
        });
    }

    function previewImage(input) {
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                $('#imagePreview').attr('src', e.target.result).show();
            }
            reader.readAsDataURL(input.files[0]);
        }
    }

    // Initialize - Show applications by default
    $(document).ready(function() {
        showSection('applications');

        // Handle form submissions
        $('.blog-form').submit(function(e) {
            const title = $('#title').val().trim();
            const content = $('#content').val().trim();

            if (!title || !content) {
                e.preventDefault();
                Swal.fire('Error', 'Title and content are required!', 'error');
            }
        });

        $('.edit-blog-form').submit(function(e) {
            const title = $(this).find('input[name="title"]').val().trim();
            const content = $(this).find('textarea[name="content"]').val().trim();

            if (!title || !content) {
                e.preventDefault();
                Swal.fire('Error', 'Title and content are required!', 'error');
            }
        });
    });
</script>
</body>
</html>