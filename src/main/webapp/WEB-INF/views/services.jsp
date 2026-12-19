<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Services - Travel Sri Lanka</title>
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
            <h1 class="section-title">Our Travel Services</h1>
            
            <c:choose>
                <c:when test="${sessionScope.user != null}">
                    <div class="form-container">
                        <h2>Service Application</h2>
                        
                        <c:if test="${not empty message}">
                            <div class="alert alert-success">${message}</div>
                        </c:if>
                        
                        <c:if test="${not empty error}">
                            <div class="alert alert-error">${error}</div>
                        </c:if>
                        
                        <form method="post" action="${pageContext.request.contextPath}/services">
                            <div class="form-group">
                                <label for="serviceType">Service Type</label>
                                <select id="serviceType" name="serviceType" class="form-control" required>
                                    <option value="">Select a service</option>
                                    <option value="Cultural Heritage Tours">Cultural Heritage Tours</option>
                                    <option value="Coastal Experiences">Coastal Experiences</option>
                                    <option value="Hill Country Adventures">Hill Country Adventures</option>
                                    <option value="Wildlife Safaris">Wildlife Safaris</option>
                                    <option value="Culinary Experiences">Culinary Experiences</option>
                                    <option value="Adventure Activities">Adventure Activities</option>
                                </select>
                            </div>
                            
                            <div class="form-group">
                                <label for="travelDates">Preferred Travel Dates</label>
                                <input type="text" id="travelDates" name="travelDates" class="form-control" placeholder="e.g., March 15-25, 2024" required>
                            </div>
                            
                            <div class="form-row">
                                <div class="form-group">
                                    <label for="groupSize">Group Size</label>
                                    <select id="groupSize" name="groupSize" class="form-control" required>
                                        <option value="">Select group size</option>
                                        <option value="1">Solo Traveler</option>
                                        <option value="2">Couple</option>
                                        <option value="3-5">Small Group (3-5)</option>
                                        <option value="6-10">Medium Group (6-10)</option>
                                        <option value="10+">Large Group (10+)</option>
                                    </select>
                                </div>
                                
                                <div class="form-group">
                                    <label for="budget">Budget Range (USD)</label>
                                    <select id="budget" name="budget" class="form-control" required>
                                        <option value="">Select budget</option>
                                        <option value="500-1000">$500 - $1,000</option>
                                        <option value="1000-2500">$1,000 - $2,500</option>
                                        <option value="2500-5000">$2,500 - $5,000</option>
                                        <option value="5000+">$5,000+</option>
                                    </select>
                                </div>
                            </div>
                            
                            <div class="form-group">
                                <label for="specialRequests">Special Requests or Requirements</label>
                                <textarea id="specialRequests" name="specialRequests" class="form-control" rows="4" placeholder="Please describe any special requirements, dietary restrictions, accessibility needs, or specific interests..."></textarea>
                            </div>
                            
                            <button type="submit" class="btn btn-primary" style="width: 100%;">Submit Application</button>
                        </form>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="text-center">
                        <h2>Please Login to Apply for Services</h2>
                        <p>You must be registered and logged in to submit a service application.</p>
                        <a href="${pageContext.request.contextPath}/auth?action=login" class="btn btn-primary">Login</a>
                        <a href="${pageContext.request.contextPath}/auth?action=register" class="btn btn-secondary">Register</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </section>

    <footer class="footer">
        <div class="container">
            <p>&copy; 2026 Travel Sri Lanka 🛬. Professional travel services across Sri Lanka. Proudly presented by Abheetha Isuru. </p>
        </div>
    </footer>
</body>
</html>
