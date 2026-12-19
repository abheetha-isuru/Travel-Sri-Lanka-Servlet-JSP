<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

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
                                     alt="Profile" style="width: 30px; height: 30px; border-radius: 50%; object-fit: cover;"
                                     onerror="this.src='${pageContext.request.contextPath}/image/default-profile.svg'">
                            </c:when>
                            <c:otherwise>
                                <img src="${pageContext.request.contextPath}/image/default-profile.svg" 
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
