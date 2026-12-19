<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Travel Sri Lanka - Premium Travel Agency</title>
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
                                    <img src="${pageContext.request.contextPath}/profile-image?userId=${sessionScope.user.userId}" 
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

    <section class="hero">
        <div class="container">
            <h1>Welcome to Travel Sri Lanka</h1>
            <p>Experience authentic Sri Lankan culture, pristine landscapes, and exceptional hospitality through our carefully curated travel experiences. Discover the pearl of the Indian Ocean with our expert local guides.</p>
            <a href="${pageContext.request.contextPath}/services" class="btn btn-secondary">Explore Services</a>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <h2 class="section-title">Featured Travel Packages</h2>
            <div class="grid grid-3">
                <div class="card featured-package">
                    <div class="package-image" style="width: 100%; height: 200px; background: linear-gradient(135deg, #348f50, #56b4d3); border-radius: 8px; margin-bottom: 1rem; display: flex; align-items: center; justify-content: center; color: white; font-size: 1.2rem; font-weight: 600;">Cultural Heritage</div>
                    <h3>Cultural Heritage Tours</h3>
                    <p class="package-price">From $150/day</p>
                    <p>Explore ancient temples, historical sites, and UNESCO World Heritage locations with expert local guides.</p>
                    <ul class="package-features">
                        <li>Ancient city of Anuradhapura</li>
                        <li>Sigiriya Rock Fortress</li>
                        <li>Temple of the Tooth</li>
                        <li>Expert guide included</li>
                    </ul>
                    <a href="${pageContext.request.contextPath}/services" class="btn btn-primary">Book Now</a>
                </div>
                <div class="card featured-package">
                    <div class="package-image" style="width: 100%; height: 200px; background: linear-gradient(135deg, #56b4d3, #348f50); border-radius: 8px; margin-bottom: 1rem; display: flex; align-items: center; justify-content: center; color: white; font-size: 1.2rem; font-weight: 600;">Coastal Paradise</div>
                    <h3>Coastal Paradise</h3>
                    <p class="package-price">From $120/day</p>
                    <p>Discover pristine beaches, marine sanctuaries, and coastal communities along Sri Lanka's stunning shoreline.</p>
                    <ul class="package-features">
                        <li>Mirissa whale watching</li>
                        <li>Galle Fort exploration</li>
                        <li>Beach relaxation time</li>
                        <li>Seafood dining experience</li>
                    </ul>
                    <a href="${pageContext.request.contextPath}/services" class="btn btn-primary">Book Now</a>
                </div>
                <div class="card featured-package">
                    <div class="package-image" style="width: 100%; height: 200px; background: linear-gradient(135deg, #348f50, #2c5aa0); border-radius: 8px; margin-bottom: 1rem; display: flex; align-items: center; justify-content: center; color: white; font-size: 1.2rem; font-weight: 600;">Hill Country</div>
                    <h3>Hill Country Adventure</h3>
                    <p class="package-price">From $180/day</p>
                    <p>Journey through tea plantations, mountain trails, and scenic highlands in Sri Lanka's central region.</p>
                    <ul class="package-features">
                        <li>Nuwara Eliya tea estates</li>
                        <li>Train ride to Ella</li>
                        <li>Nine Arch Bridge visit</li>
                        <li>Mountain hiking trails</li>
                    </ul>
                    <a href="${pageContext.request.contextPath}/services" class="btn btn-primary">Book Now</a>
                </div>
            </div>
        </div>
    </section>

    <section class="section" style="background: #f8f9fa;">
        <div class="container">
            <h2 class="section-title">Latest Insights</h2>
            <div class="grid grid-2">
                <div class="card">
                    <h3>Ancient Wonders of Sigiriya</h3>
                    <p>Discover the archaeological significance and cultural importance of this remarkable ancient fortress.</p>
                    <a href="${pageContext.request.contextPath}/blog" class="btn btn-primary mt-2">Read More</a>
                </div>
                <div class="card">
                    <h3>Sri Lanka's Cultural Triangle</h3>
                    <p>Explore the historical cities that form the heart of Sri Lankan civilization and Buddhist heritage.</p>
                    <a href="${pageContext.request.contextPath}/blog" class="btn btn-primary mt-2">Read More</a>
                </div>
            </div>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
        </div>
    </footer>

    <script src="${pageContext.request.contextPath}/js/main.js"></script>
</body>
</html>
