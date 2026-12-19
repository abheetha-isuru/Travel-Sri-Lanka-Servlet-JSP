<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Profile Management - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        /* FIX HEADER OVERLAP */
        body {
            padding-top: 80px;
            background: #f8fafc;
        }

        .header {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            z-index: 1000;
            background: white;
            box-shadow: 0 2px 20px rgba(0,0,0,0.08);
        }

        /* IMPROVED LAYOUT */
        .profile-container {
            max-width: 1100px;
            margin: 2rem auto;
            padding: 0 1rem;
        }

        .profile-grid {
            display: grid;
            grid-template-columns: 350px 1fr;
            gap: 2rem;
        }

        /* LEFT SIDEBAR - PROFILE SUMMARY */
        .profile-sidebar {
            background: white;
            border-radius: 16px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
            padding: 2rem;
            border: 1px solid rgba(52, 143, 80, 0.1);
        }

        .profile-image-section {
            text-align: center;
            margin-bottom: 2rem;
            padding-bottom: 2rem;
            border-bottom: 1px solid #e9ecef;
        }

        .profile-picture {
            width: 160px;
            height: 160px;
            border-radius: 50%;
            object-fit: cover;
            border: 6px solid white;
            box-shadow: 0 10px 30px rgba(52, 143, 80, 0.2);
            margin-bottom: 1.5rem;
            transition: all 0.3s ease;
        }

        .profile-picture:hover {
            transform: scale(1.03);
        }

        .user-name {
            color: #2c3e50;
            font-size: 1.8rem;
            margin-bottom: 0.5rem;
            font-weight: 700;
        }

        .user-email {
            color: #666;
            font-size: 1.1rem;
            margin: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
        }

        .profile-info-box {
            background: linear-gradient(135deg, #f8fff9 0%, #e8f4f8 100%);
            border-radius: 12px;
            padding: 1.5rem;
            border-left: 4px solid #348f50;
        }

        .info-item {
            margin-bottom: 1.2rem;
            padding-bottom: 1.2rem;
            border-bottom: 1px dashed rgba(52, 143, 80, 0.2);
        }

        .info-item:last-child {
            margin-bottom: 0;
            padding-bottom: 0;
            border-bottom: none;
        }

        .info-label {
            font-weight: 600;
            color: #348f50;
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 0.4rem;
        }

        .info-value {
            color: #2c3e50;
            font-size: 1rem;
            font-weight: 500;
        }

        /* MAIN CONTENT AREA */
        .profile-main {
            display: flex;
            flex-direction: column;
            gap: 2rem;
        }

        .alerts-container {
            background: white;
            border-radius: 16px;
            padding: 1.5rem;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
        }

        .alert {
            padding: 1.2rem 1.5rem;
            margin-bottom: 1rem;
            border-radius: 10px;
            font-weight: 500;
            border-left-width: 5px;
            border-left-style: solid;
            animation: slideIn 0.5s ease;
        }

        @keyframes slideIn {
            from { transform: translateX(-20px); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }

        .alert-success {
            background: linear-gradient(135deg, #d4f4e0 0%, #e8f8ed 100%);
            color: #155724;
            border-left-color: #28a745;
        }

        .alert-error {
            background: linear-gradient(135deg, #ffeaea 0%, #fff5f5 100%);
            color: #721c24;
            border-left-color: #dc3545;
        }

        /* TABS SECTION */
        .tabs-container {
            background: white;
            border-radius: 16px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
            overflow: hidden;
        }

        .profile-tabs {
            display: flex;
            background: #f8f9fa;
            padding: 0.5rem;
            border-bottom: 1px solid #e9ecef;
        }

        .tab-button {
            flex: 1;
            padding: 1rem 1.2rem;
            background: none;
            border: none;
            cursor: pointer;
            font-size: 0.95rem;
            color: #666;
            font-weight: 600;
            border-radius: 8px;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            white-space: nowrap;
            border: 2px solid transparent;
        }

        .tab-button:hover {
            background: white;
            color: #348f50;
            border-color: rgba(52, 143, 80, 0.2);
        }

        .tab-button.active {
            background: white;
            color: #348f50;
            box-shadow: 0 3px 10px rgba(52, 143, 80, 0.15);
            border-color: #348f50;
        }

        .tab-content {
            display: none;
            padding: 2.5rem;
        }

        .tab-content.active {
            display: block;
            animation: fadeIn 0.5s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        /* FORM STYLES */
        .form-group {
            margin-bottom: 1.8rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.6rem;
            font-weight: 600;
            color: #2c3e50;
            font-size: 0.95rem;
        }

        .form-row {
            display: flex;
            gap: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .form-row .form-group {
            flex: 1;
            margin-bottom: 0;
        }

        input[type="text"],
        input[type="email"],
        input[type="tel"],
        input[type="password"],
        input[type="date"],
        select,
        textarea {
            width: 100%;
            padding: 14px 16px;
            border: 2px solid #e1e5e9;
            border-radius: 10px;
            font-size: 1rem;
            background: white;
            transition: all 0.3s ease;
        }

        input:focus,
        select:focus,
        textarea:focus {
            outline: none;
            border-color: #348f50;
            box-shadow: 0 0 0 4px rgba(52, 143, 80, 0.15);
        }

        select {
            cursor: pointer;
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' fill='%23348f50' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 16px center;
            background-size: 12px;
        }

        textarea {
            min-height: 100px;
            resize: vertical;
            font-family: inherit;
        }

        .btn-primary {
            padding: 14px 32px;
            background: linear-gradient(135deg, #348f50, #56b4d3);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 6px 20px rgba(52, 143, 80, 0.2);
            display: inline-block;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(52, 143, 80, 0.3);
        }

        h2 {
            color: #2c3e50;
            font-size: 1.5rem;
            margin-bottom: 1.5rem;
            padding-bottom: 0.5rem;
            border-bottom: 2px solid #e9ecef;
        }

        .main-content {
            padding: 1rem;
        }

        /* Responsive adjustments */
        @media (max-width: 992px) {
            .profile-grid {
                grid-template-columns: 1fr;
                gap: 1.5rem;
            }

            .profile-sidebar {
                max-width: 500px;
                margin: 0 auto;
            }
        }

        @media (max-width: 768px) {
            .form-row {
                flex-direction: column;
                gap: 1rem;
            }

            .profile-tabs {
                flex-direction: column;
            }

            .tab-button {
                width: 100%;
            }

            .tab-content {
                padding: 1.5rem;
            }

            .profile-picture {
                width: 140px;
                height: 140px;
            }
        }

        @media (max-width: 480px) {
            body {
                padding-top: 70px;
            }

            .profile-container {
                padding: 0 0.5rem;
            }

            .profile-sidebar,
            .tabs-container,
            .alerts-container {
                padding: 1.5rem;
            }

            .tab-content {
                padding: 1.2rem;
            }

            .profile-picture {
                width: 120px;
                height: 120px;
            }

            .user-name {
                font-size: 1.5rem;
            }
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
            <span>Welcome, ${sessionScope.user.firstName}</span>
            <c:if test="${sessionScope.user.role == 'ADMIN'}">
                <a href="${pageContext.request.contextPath}/admin" class="btn btn-secondary">Admin</a>
            </c:if>
            <a href="${pageContext.request.contextPath}/auth?action=logout" class="btn btn-secondary">Logout</a>
        </div>
    </div>
</header>

<main class="main-content">
    <div class="profile-container">
        <div class="profile-grid">
            <!-- LEFT SIDEBAR - PROFILE SUMMARY -->
            <div class="profile-sidebar">
                <!-- Profile Image & Email Section -->
                <div class="profile-image-section">
                    <img src="${pageContext.request.contextPath}/profile-image?userId=${sessionScope.user.userId}"
                         alt="Profile Picture" class="profile-picture"
                         onerror="this.onerror=null; this.src='${pageContext.request.contextPath}/images/default-avatar.svg'">
                    <h2 class="user-name">${sessionScope.user.firstName} ${sessionScope.user.lastName}</h2>
                    <p class="user-email">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#666" stroke-width="2">
                            <path d="M4 4h16c1.1 0 2 .9 2 2v12c0 1.1-.9 2-2 2H4c-1.1 0-2-.9-2-2V6c0-1.1.9-2 2-2z"></path>
                            <polyline points="22,6 12,13 2,6"></polyline>
                        </svg>
                        ${sessionScope.user.email}
                    </p>
                </div>

                <!-- Profile Details Box -->
                <div class="profile-info-box">
                    <div class="info-item">
                        <div class="info-label">Gender</div>
                        <div class="info-value">${sessionScope.user.gender}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Country</div>
                        <div class="info-value">${sessionScope.user.country}</div>
                    </div>
                    <div class="info-item">
                        <div class="info-label">Date of Birth</div>
                        <div class="info-value">
                            <c:if test="${not empty sessionScope.user.dateOfBirth}">
                                <fmt:formatDate value="${sessionScope.user.dateOfBirth}" pattern="MMMM dd, yyyy" />
                                (Age:
                                <c:set var="today" value="<%=new java.util.Date()%>" />
                                <c:set var="birthDate" value="${sessionScope.user.dateOfBirth}" />
                                <c:if test="${not empty birthDate}">
                                    <c:set var="age" value="${(today.time - birthDate.time) / (1000*60*60*24*365.25)}" />
                                    <fmt:formatNumber value="${age}" maxFractionDigits="0" />
                                </c:if>)
                            </c:if>
                            <c:if test="${empty sessionScope.user.dateOfBirth}">Not specified</c:if>
                        </div>
                    </div>
                </div>
            </div>

            <!-- MAIN CONTENT AREA -->
            <div class="profile-main">
                <!-- Alerts -->
                <div class="alerts-container">
                    <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>
                    <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>
                </div>

                <!-- Tabs Container -->
                <div class="tabs-container">
                    <!-- Tab Buttons -->
                    <div class="profile-tabs">
                        <button class="tab-button active" onclick="showTab('info')">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"></path>
                                <circle cx="12" cy="7" r="4"></circle>
                            </svg>
                            Personal Info
                        </button>
                        <button class="tab-button" onclick="showTab('picture')">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="3" width="18" height="18" rx="2" ry="2"></rect>
                                <circle cx="8.5" cy="8.5" r="1.5"></circle>
                                <polyline points="21 15 16 10 5 21"></polyline>
                            </svg>
                            Profile Picture
                        </button>
                        <button class="tab-button" onclick="showTab('password')">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                                <rect x="3" y="11" width="18" height="11" rx="2" ry="2"></rect>
                                <path d="M7 11V7a5 5 0 0 1 10 0v4"></path>
                            </svg>
                            Change Password
                        </button>
                    </div>

                    <!-- Tab Contents -->
                    <!-- Personal Info Tab -->
                    <div id="info-tab" class="tab-content active">
                        <h2>Personal Information</h2>
                        <form action="${pageContext.request.contextPath}/profile" method="post">
                            <input type="hidden" name="action" value="updateInfo">
                            <div class="form-row">
                                <div class="form-group"><label for="firstName">First Name *</label><input type="text" id="firstName" name="firstName" value="${sessionScope.user.firstName}" required></div>
                                <div class="form-group"><label for="lastName">Last Name *</label><input type="text" id="lastName" name="lastName" value="${sessionScope.user.lastName}" required></div>
                            </div>
                            <div class="form-group"><label for="email">Email *</label><input type="email" id="email" name="email" value="${sessionScope.user.email}" required></div>
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="gender">Gender</label>
                                    <select id="gender" name="gender">
                                        <option value="">Select Gender</option>
                                        <option value="MALE" ${sessionScope.user.gender == 'MALE' ? 'selected' : ''}>Male</option>
                                        <option value="FEMALE" ${sessionScope.user.gender == 'FEMALE' ? 'selected' : ''}>Female</option>
                                        <option value="OTHER" ${sessionScope.user.gender == 'OTHER' ? 'selected' : ''}>Other</option>
                                        <option value="PREFER_NOT_TO_SAY" ${sessionScope.user.gender == 'PREFER_NOT_TO_SAY' ? 'selected' : ''}>Prefer not to say</option>
                                    </select>
                                </div>
                                <div class="form-group"><label for="country">Country</label><input type="text" id="country" name="country" value="${sessionScope.user.country}" placeholder="Enter your country"></div>
                            </div>
                            <div class="form-row">
                                <div class="form-group"><label for="phone">Phone</label><input type="tel" id="phone" name="phone" value="${sessionScope.user.phone}"></div>
                                <div class="form-group">
                                    <label for="dateOfBirth">Date of Birth</label>
                                    <input type="date" id="dateOfBirth" name="dateOfBirth" value="<fmt:formatDate value='${sessionScope.user.dateOfBirth}' pattern='yyyy-MM-dd' />" max="<fmt:formatDate value='<%=new java.util.Date()%>' pattern='yyyy-MM-dd' />">
                                </div>
                            </div>
                            <div class="form-group"><label for="address">Address</label><textarea id="address" name="address" rows="3">${sessionScope.user.address}</textarea></div>
                            <button type="submit" class="btn btn-primary">Update Information</button>
                        </form>
                    </div>

                    <!-- Profile Picture Tab -->
                    <div id="picture-tab" class="tab-content">
                        <h2>Profile Picture</h2>
                        <form action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data">
                            <div class="form-group">
                                <label for="profilePicture">Choose New Picture</label>
                                <input type="file" id="profilePicture" name="profilePicture" accept="image/*" required>
                                <small>Maximum file size: 5MB. Supported formats: JPG, PNG, GIF</small>
                            </div>
                            <button type="submit" class="btn btn-primary">Upload Picture</button>
                        </form>
                    </div>

                    <!-- Change Password Tab -->
                    <div id="password-tab" class="tab-content">
                        <h2>Change Password</h2>
                        <form action="${pageContext.request.contextPath}/profile" method="post">
                            <input type="hidden" name="action" value="changePassword">
                            <div class="form-group"><label for="currentPassword">Current Password *</label><input type="password" id="currentPassword" name="currentPassword" required></div>
                            <div class="form-group"><label for="newPassword">New Password *</label><input type="password" id="newPassword" name="newPassword" minlength="6" required></div>
                            <div class="form-group"><label for="confirmPassword">Confirm New Password *</label><input type="password" id="confirmPassword" name="confirmPassword" minlength="6" required></div>
                            <button type="submit" class="btn btn-primary">Change Password</button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</main>

<script>
    function showTab(tabName) {
        document.querySelectorAll('.tab-content').forEach(tab => tab.classList.remove('active'));
        document.querySelectorAll('.tab-button').forEach(btn => btn.classList.remove('active'));
        document.getElementById(tabName + '-tab').classList.add('active');
        event.target.classList.add('active');
    }
    document.getElementById('confirmPassword')?.addEventListener('input', function() {
        const newPassword = document.getElementById('newPassword').value;
        if (newPassword !== this.value) this.setCustomValidity('Passwords do not match');
        else this.setCustomValidity('');
    });
</script>
</body>
</html>