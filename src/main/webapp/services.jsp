<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ page import="com.travelsrilanka.util.DatabaseUtil" %>
<%@ page import="java.sql.*" %>

<c:if test="${sessionScope.user == null}">
    <c:redirect url="/auth?action=login&redirect=services"/>
</c:if>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Services - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <%@ include file="WEB-INF/includes/header.jsp" %>

    <section class="section">
        <div class="container">
            <h1 class="section-title">Travel Services Application</h1>
            <p class="text-center">Apply for our premium travel services. Complete the form below to get started.</p>
            
            <c:if test="${not empty success}">
                <div class="alert alert-success">${success}</div>
            </c:if>
            
            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>
            
            <div class="form-container">
                <form action="${pageContext.request.contextPath}/services" method="post" class="service-form">
                    <div class="form-group">
                        <label for="serviceType">Service Type *</label>
                        <select id="serviceType" name="serviceType" required class="form-control">
                            <option value="">Select a service</option>
                            <option value="cultural-tours">Cultural Heritage Tours</option>
                            <option value="coastal-experiences">Coastal Experiences</option>
                            <option value="hill-country">Hill Country Adventures</option>
                            <option value="wildlife-safaris">Wildlife Safaris</option>
                            <option value="culinary-experiences">Culinary Experiences</option>
                            <option value="adventure-activities">Adventure Activities</option>
                        </select>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="startDate">Preferred Start Date *</label>
                            <input type="date" id="startDate" name="startDate" required class="form-control">
                        </div>
                        <div class="form-group">
                            <label for="duration">Duration (days) *</label>
                            <input type="number" id="duration" name="duration" min="1" max="30" required class="form-control">
                        </div>
                    </div>
                    
                    <div class="form-row">
                        <div class="form-group">
                            <label for="groupSize">Group Size *</label>
                            <input type="number" id="groupSize" name="groupSize" min="1" max="20" required class="form-control">
                        </div>
                        <div class="form-group">
                            <label for="budget">Budget Range *</label>
                            <select id="budget" name="budget" required class="form-control">
                                <option value="">Select budget range</option>
                                <option value="budget">Budget ($50-100/day)</option>
                                <option value="standard">Standard ($100-200/day)</option>
                                <option value="premium">Premium ($200-500/day)</option>
                                <option value="luxury">Luxury ($500+/day)</option>
                            </select>
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label for="specialRequests">Special Requests</label>
                        <textarea id="specialRequests" name="specialRequests" rows="4" class="form-control" 
                                  placeholder="Any special requirements, dietary restrictions, accessibility needs, etc."></textarea>
                    </div>
                    
                    <div class="form-group">
                        <label for="contactPreference">Preferred Contact Method *</label>
                        <select id="contactPreference" name="contactPreference" required class="form-control">
                            <option value="email">Email</option>
                            <option value="phone">Phone</option>
                            <option value="whatsapp">WhatsApp</option>
                        </select>
                    </div>
                    
                    <button type="submit" class="btn btn-primary btn-full">Submit Application</button>
                </form>
            </div>
        </div>
    </section>

    <%@ include file="WEB-INF/includes/footer.jsp" %>
    <script src="${pageContext.request.contextPath}/js/main.js"></script>
</body>
</html>
