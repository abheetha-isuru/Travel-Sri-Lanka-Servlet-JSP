<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profile - Travel Sri Lanka</title>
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
                <span>Welcome, ${sessionScope.user.firstName}</span>
                <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
            </div>
        </div>
    </header>

    <section class="section">
        <div class="container">
            <h1 class="section-title">My Profile</h1>
            
            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>
            
            <c:if test="${not empty success}">
                <div class="alert alert-success">${success}</div>
            </c:if>
            
            <div class="profile-container">
                <!-- Profile Sidebar -->
                <div class="profile-sidebar">
                    <div class="profile-picture">
                        <c:choose>
                            <c:when test="${not empty sessionScope.user.profilePicPath}">
                                <img src="${pageContext.request.contextPath}/profile-image?userId=${sessionScope.user.userId}" alt="Profile Picture">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/travel-images/profiles/default.jpg" alt="Default Profile">
                            </c:otherwise>
                        </c:choose>
                    </div>
                    
                    <h3>${sessionScope.user.firstName} ${sessionScope.user.lastName}</h3>
                    <p style="color: #666; margin-bottom: 1.5rem;">${sessionScope.user.email}</p>
                    
                    <div class="upload-section">
                        <form method="post" action="${pageContext.request.contextPath}/profile/upload-image" enctype="multipart/form-data" class="upload-form">
                            <input type="file" name="profilePicture" accept="image/*" id="profilePicture" required>
                            <label for="profilePicture" class="upload-btn">Choose New Photo</label>
                            <button type="submit" class="btn btn-primary" style="margin-top: 1rem; width: 100%;">Update Picture</button>
                        </form>
                    </div>
                </div>
                
                <!-- Profile Main Content -->
                <div class="profile-main">
                    <!-- Profile Information -->
                    <div class="profile-card">
                        <h3>Profile Information</h3>
                        <form method="post" action="${pageContext.request.contextPath}/profile">
                            <input type="hidden" name="action" value="updateInfo">
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="firstName">First Name *</label>
                                    <input type="text" id="firstName" name="firstName" value="${sessionScope.user.firstName}" required>
                                </div>
                                
                                <div class="form-group">
                                    <label for="lastName">Last Name *</label>
                                    <input type="text" id="lastName" name="lastName" value="${sessionScope.user.lastName}" required>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="email">Email Address *</label>
                                <input type="email" id="email" name="email" value="${sessionScope.user.email}" required>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="phone">Phone Number</label>
                                    <input type="text" id="phone" name="phone" value="${sessionScope.user.phone}">
                                </div>
                                
                                <div class="form-group">
                                    <label for="address">Address</label>
                                    <input type="text" id="address" name="address" value="${sessionScope.user.address}">
                                </div>
                            </div>
                            
                            <button type="submit" class="btn btn-primary">Update Profile</button>
                        </form>
                    </div>
                    
                    <!-- Change Password -->
                    <div class="profile-card">
                        <h3>Change Password</h3>
                        <form method="post" action="${pageContext.request.contextPath}/profile">
                            <input type="hidden" name="action" value="changePassword">
                            
                            <div class="form-group">
                                <label for="currentPassword">Current Password *</label>
                                <input type="password" id="currentPassword" name="currentPassword" required>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="newPassword">New Password *</label>
                                    <input type="password" id="newPassword" name="newPassword" required>
                                </div>
                                
                                <div class="form-group">
                                    <label for="confirmPassword">Confirm New Password *</label>
                                    <input type="password" id="confirmPassword" name="confirmPassword" required>
                                </div>
                            </div>
                            
                            <button type="submit" class="btn btn-secondary">Change Password</button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
        </div>
    </footer>

    <style>
        .profile-container {
            max-width: 1200px;
            margin: 2rem auto;
            display: grid;
            grid-template-columns: 350px 1fr;
            gap: 3rem;
            padding: 0 2rem;
        }
        
        .profile-sidebar {
            background: white;
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            height: fit-content;
            text-align: center;
        }
        
        .profile-picture {
            width: 150px;
            height: 150px;
            border-radius: 50%;
            overflow: hidden;
            margin: 0 auto 1.5rem;
            border: 4px solid #348f50;
            position: relative;
        }
        
        .profile-picture img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        
        .upload-section {
            margin-top: 1rem;
        }
        
        .upload-form input[type="file"] {
            display: none;
        }
        
        .upload-btn {
            background: #348f50;
            color: white;
            padding: 0.5rem 1rem;
            border-radius: 6px;
            cursor: pointer;
            display: inline-block;
            font-size: 0.9rem;
            transition: background 0.3s;
        }
        
        .upload-btn:hover {
            background: #2a7240;
        }
        
        .profile-main {
            display: flex;
            flex-direction: column;
            gap: 2rem;
        }
        
        .profile-card {
            background: white;
            border-radius: 12px;
            padding: 2rem;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        }
        
        .profile-card h3 {
            margin: 0 0 1.5rem 0;
            color: #333;
            font-size: 1.4rem;
            border-bottom: 2px solid #348f50;
            padding-bottom: 0.5rem;
        }
        
        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
            margin-bottom: 1rem;
        }
        
        .form-group {
            margin-bottom: 1rem;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            font-weight: 600;
            color: #555;
        }
        
        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 0.75rem;
            border: 2px solid #e1e5e9;
            border-radius: 8px;
            font-size: 1rem;
            transition: border-color 0.3s;
        }
        
        .form-group input:focus,
        .form-group textarea:focus {
            outline: none;
            border-color: #348f50;
        }
        
        .btn {
            padding: 0.75rem 1.5rem;
            border: none;
            border-radius: 8px;
            font-size: 1rem;
            cursor: pointer;
            transition: all 0.3s;
        }
        
        .btn-primary {
            background: #348f50;
            color: white;
        }
        
        .btn-primary:hover {
            background: #2a7240;
            transform: translateY(-1px);
        }
        
        .btn-secondary {
            background: #6c757d;
            color: white;
        }
        
        .btn-secondary:hover {
            background: #545b62;
        }
        
        .alert {
            padding: 1rem;
            border-radius: 8px;
            margin-bottom: 1rem;
        }
        
        .alert-success {
            background: #d4edda;
            color: #155724;
            border: 1px solid #c3e6cb;
        }
        
        .alert-error {
            background: #f8d7da;
            color: #721c24;
            border: 1px solid #f5c6cb;
        }
        
        @media (max-width: 768px) {
            .profile-container {
                grid-template-columns: 1fr;
                gap: 2rem;
                padding: 0 1rem;
            }
            
            .form-row {
                grid-template-columns: 1fr;
            }
        }
    </style>
</body>
</html>
