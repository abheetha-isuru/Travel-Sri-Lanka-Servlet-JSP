<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact Us - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
</head>
<body>
    <%@ include file="WEB-INF/includes/header.jsp" %>

    <section class="section">
        <div class="container">
            <h1 class="section-title">Contact Us</h1>
            <p class="text-center">Get in touch with us for any inquiries about our travel services.</p>
            
            <c:if test="${not empty success}">
                <div class="alert alert-success">${success}</div>
            </c:if>
            
            <c:if test="${not empty error}">
                <div class="alert alert-error">${error}</div>
            </c:if>
            
            <div class="contact-container">
                <div class="contact-info">
                    <h3>Get in Touch</h3>
                    <div class="contact-item">
                        <strong>📧 Email:</strong>
                        <p>info@travelsrilanka.com</p>
                    </div>
                    <div class="contact-item">
                        <strong>📞 Phone:</strong>
                        <p>+94 11 234 5678</p>
                    </div>
                    <div class="contact-item">
                        <strong>📍 Address:</strong>
                        <p>123 Galle Road, Colombo 03, Sri Lanka</p>
                    </div>
                    <div class="contact-item">
                        <strong>🕒 Business Hours:</strong>
                        <p>Monday - Friday: 9:00 AM - 6:00 PM<br>
                           Saturday: 9:00 AM - 4:00 PM<br>
                           Sunday: Closed</p>
                    </div>
                </div>
                
                <div class="contact-form">
                    <h3>Send us a Message</h3>
                    <form action="${pageContext.request.contextPath}/contact" method="post">
                        <div class="form-group">
                            <label for="name">Full Name *</label>
                            <input type="text" id="name" name="name" required class="form-control">
                        </div>
                        
                        <div class="form-group">
                            <label for="email">Email Address *</label>
                            <input type="email" id="email" name="email" required class="form-control">
                        </div>
                        
                        <div class="form-group">
                            <label for="phone">Phone Number</label>
                            <input type="tel" id="phone" name="phone" class="form-control">
                        </div>
                        
                        <div class="form-group">
                            <label for="subject">Subject *</label>
                            <select id="subject" name="subject" required class="form-control">
                                <option value="">Select a subject</option>
                                <option value="general-inquiry">General Inquiry</option>
                                <option value="booking-request">Booking Request</option>
                                <option value="service-information">Service Information</option>
                                <option value="feedback">Feedback</option>
                                <option value="complaint">Complaint</option>
                                <option value="other">Other</option>
                            </select>
                        </div>
                        
                        <div class="form-group">
                            <label for="message">Message *</label>
                            <textarea id="message" name="message" rows="5" required class="form-control" 
                                      placeholder="Please provide details about your inquiry..."></textarea>
                        </div>
                        
                        <button type="submit" class="btn btn-primary btn-full">Send Message</button>
                    </form>
                </div>
            </div>
        </div>
    </section>

    <%@ include file="WEB-INF/includes/footer.jsp" %>
    <script src="${pageContext.request.contextPath}/js/main.js"></script>
</body>
</html>
