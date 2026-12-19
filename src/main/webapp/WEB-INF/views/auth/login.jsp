<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Travel Sri Lanka</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        /* VERY VISIBLE animated background */
        .animated-background {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            z-index: -1;
            overflow: hidden;
            background: linear-gradient(135deg, #e8f4f8 0%, #d4e9f2 100%);
        }

        /* LARGE, VERY VISIBLE floating circles */
        .floating-circle {
            position: absolute;
            border-radius: 50%;
            animation: float-circle 15s infinite linear;
            opacity: 0.4;
        }

        .floating-circle:nth-child(1) {
            width: 250px;
            height: 250px;
            top: 10%;
            left: 5%;
            background: rgba(52, 143, 80, 0.3);
            animation-delay: 0s;
            box-shadow: 0 0 60px rgba(52, 143, 80, 0.4);
        }

        .floating-circle:nth-child(2) {
            width: 200px;
            height: 200px;
            top: 65%;
            right: 5%;
            background: rgba(86, 180, 211, 0.3);
            animation-delay: 3s;
            box-shadow: 0 0 60px rgba(86, 180, 211, 0.4);
        }

        .floating-circle:nth-child(3) {
            width: 180px;
            height: 180px;
            bottom: 15%;
            left: 15%;
            background: rgba(52, 143, 80, 0.25);
            animation-delay: 6s;
            box-shadow: 0 0 50px rgba(52, 143, 80, 0.3);
        }

        .floating-circle:nth-child(4) {
            width: 220px;
            height: 220px;
            top: 20%;
            right: 15%;
            background: rgba(86, 180, 211, 0.25);
            animation-delay: 9s;
            box-shadow: 0 0 50px rgba(86, 180, 211, 0.3);
        }

        .floating-circle:nth-child(5) {
            width: 150px;
            height: 150px;
            top: 50%;
            left: 5%;
            background: rgba(52, 143, 80, 0.2);
            animation-delay: 12s;
            box-shadow: 0 0 40px rgba(52, 143, 80, 0.25);
        }

        @keyframes float-circle {
            0% {
                transform: translate(0, 0) rotate(0deg);
            }
            25% {
                transform: translate(80px, -60px) rotate(90deg);
            }
            50% {
                transform: translate(-60px, 80px) rotate(180deg);
            }
            75% {
                transform: translate(40px, 60px) rotate(270deg);
            }
            100% {
                transform: translate(0, 0) rotate(360deg);
            }
        }

        /* VISIBLE moving lines */
        .moving-line {
            position: absolute;
            height: 3px;
            background: linear-gradient(90deg, transparent, #348f50, #56b4d3, transparent);
            animation: move-line 12s linear infinite;
            opacity: 0.6;
            filter: blur(0.5px);
        }

        .moving-line:nth-child(6) {
            width: 400px;
            top: 25%;
            left: -400px;
            animation-delay: 0s;
        }

        .moving-line:nth-child(7) {
            width: 350px;
            top: 75%;
            left: -350px;
            animation-delay: 4s;
            background: linear-gradient(90deg, transparent, #56b4d3, #348f50, transparent);
        }

        .moving-line:nth-child(8) {
            width: 300px;
            top: 50%;
            left: -300px;
            animation-delay: 8s;
        }

        @keyframes move-line {
            0% {
                transform: translateX(0) rotate(0deg);
                opacity: 0;
            }
            10% {
                opacity: 0.7;
            }
            90% {
                opacity: 0.7;
            }
            100% {
                transform: translateX(calc(100vw + 500px)) rotate(0deg);
                opacity: 0;
            }
        }

        /* DOTS that are clearly visible */
        .dot-pattern {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-image: radial-gradient(#348f50 2px, transparent 2px),
            radial-gradient(#56b4d3 1px, transparent 1px);
            background-size: 60px 60px, 30px 30px;
            background-position: 0 0, 30px 30px;
            opacity: 0.15;
        }

        /* PULSING effect in center */
        .pulse-center {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 300px;
            height: 300px;
            border-radius: 50%;
            background: radial-gradient(circle, rgba(52, 143, 80, 0.2), transparent 70%);
            animation: pulse 8s infinite ease-in-out;
            opacity: 0.3;
        }

        @keyframes pulse {
            0%, 100% {
                transform: translate(-50%, -50%) scale(1);
                opacity: 0.3;
            }
            50% {
                transform: translate(-50%, -50%) scale(1.3);
                opacity: 0.5;
            }
        }

        /* Home button on left side */
        .home-btn-left {
            position: fixed;
            top: 110px;
            left: 40px;
            padding: 12px 28px;
            background: white;
            color: #348f50;
            border: 2px solid #348f50;
            border-radius: var(--border-radius);
            font-weight: 600;
            text-decoration: none;
            transition: var(--transition);
            box-shadow: 0 4px 20px rgba(52, 143, 80, 0.25);
            z-index: 100;
            font-size: 1rem;
        }

        .home-btn-left:hover {
            background: linear-gradient(135deg, #348f50, #56b4d3);
            color: white;
            transform: translateY(-3px);
            box-shadow: 0 8px 30px rgba(52, 143, 80, 0.35);
        }

        /* Create Account button on right side */
        .create-account-btn-right {
            position: fixed;
            top: 110px;
            right: 40px;
            padding: 12px 28px;
            background: linear-gradient(135deg, #348f50, #56b4d3);
            color: white;
            border: none;
            border-radius: var(--border-radius);
            font-weight: 600;
            text-decoration: none;
            transition: var(--transition);
            box-shadow: 0 4px 20px rgba(52, 143, 80, 0.25);
            z-index: 100;
            font-size: 1rem;
        }

        .create-account-btn-right:hover {
            background: linear-gradient(135deg, #2e7d46, #4ca2c1);
            transform: translateY(-3px);
            box-shadow: 0 8px 30px rgba(52, 143, 80, 0.35);
        }

        /* LARGER form container */
        .form-container {
            position: relative;
            background: rgba(255, 255, 255, 0.98);
            border: 2px solid rgba(52, 143, 80, 0.25);
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.2);
            border-radius: 20px;
            width: 480px;
            max-width: 90vw;
            padding: 50px;
            margin: 0 auto;
        }

        /* Larger form heading */
        .form-container h2 {
            font-size: 2.2rem;
            margin-bottom: 40px;
            color: #348f50;
            text-align: center;
            font-weight: 700;
        }

        /* Larger form groups */
        .form-group {
            margin-bottom: 30px;
        }

        .form-group label {
            display: block;
            margin-bottom: 12px;
            font-weight: 600;
            color: #2c3e50;
            font-size: 1.1rem;
        }

        /* Larger form inputs */
        .form-control {
            width: 100%;
            padding: 18px 20px;
            border: 2px solid rgba(52, 143, 80, 0.2);
            border-radius: 12px;
            font-size: 1.1rem;
            transition: all 0.3s ease;
            background: rgba(255, 255, 255, 0.95);
        }

        .form-control:focus {
            border-color: #348f50;
            box-shadow: 0 0 0 4px rgba(52, 143, 80, 0.15);
            background: white;
            outline: none;
        }

        /* Larger Sign In button */
        .btn-primary {
            width: 100%;
            padding: 18px;
            font-size: 1.2rem;
            font-weight: 600;
            border-radius: 12px;
            margin-top: 10px;
            background: linear-gradient(135deg, #348f50, #56b4d3);
            border: none;
            color: white;
            cursor: pointer;
            transition: all 0.3s ease;
            box-shadow: 0 8px 25px rgba(52, 143, 80, 0.3);
        }

        .btn-primary:hover {
            transform: translateY(-4px);
            box-shadow: 0 15px 35px rgba(52, 143, 80, 0.4);
            background: linear-gradient(135deg, #2e7d46, #4ca2c1);
        }

        /* Alert styles */
        .alert {
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 30px;
            border-left: 5px solid;
            font-size: 1rem;
        }

        .alert-error {
            background: rgba(255, 107, 107, 0.1);
            color: #dc3545;
            border-left-color: #dc3545;
        }

        .alert-success {
            background: rgba(40, 167, 69, 0.1);
            color: #28a745;
            border-left-color: #28a745;
        }

        /* Center the login section with MINIMAL padding */
        .section {
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 90px 20px 40px; /* Reduced top padding */
        }

        /* Header adjustments */
        .header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            z-index: 1000;
            height: 70px; /* Reduced height */
            display: flex;
            align-items: center;
        }

        .nav-container {
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            width: 100%;
        }

        /* Responsive adjustments */
        @media (max-width: 768px) {
            .form-container {
                width: 90%;
                padding: 40px 30px;
            }

            .form-container h2 {
                font-size: 1.8rem;
                margin-bottom: 30px;
            }

            .home-btn-left, .create-account-btn-right {
                top: 90px;
                padding: 10px 20px;
                font-size: 0.9rem;
            }

            .home-btn-left {
                left: 20px;
            }

            .create-account-btn-right {
                right: 20px;
            }

            .form-control,
            .btn-primary {
                padding: 16px;
                font-size: 1rem;
            }

            .section {
                padding: 80px 20px 40px;
            }

            .header {
                height: 60px;
            }
        }

        @media (max-width: 480px) {
            .form-container {
                width: 95%;
                padding: 30px 20px;
            }

            .form-container h2 {
                font-size: 1.6rem;
            }

            .home-btn-left, .create-account-btn-right {
                top: 80px;
                padding: 8px 16px;
                font-size: 0.85rem;
            }

            .home-btn-left {
                left: 15px;
            }

            .create-account-btn-right {
                right: 15px;
            }

            .section {
                padding: 70px 15px 30px;
            }

            .header {
                height: 50px;
            }
        }
    </style>
</head>
<body>
<!-- VERY VISIBLE animated background -->
<div class="animated-background">
    <div class="dot-pattern"></div>
    <div class="pulse-center"></div>
    <div class="floating-circle"></div>
    <div class="floating-circle"></div>
    <div class="floating-circle"></div>
    <div class="floating-circle"></div>
    <div class="floating-circle"></div>
    <div class="moving-line"></div>
    <div class="moving-line"></div>
    <div class="moving-line"></div>
</div>

<!-- Home button on left side -->
<a href="${pageContext.request.contextPath}/" class="home-btn-left">
    ← Return to Home
</a>

<!-- Create Account button on right side -->
<a href="${pageContext.request.contextPath}/auth?action=register" class="create-account-btn-right">
    Create Account →
</a>

<header class="header">
    <div class="nav-container">
        <a href="${pageContext.request.contextPath}/" class="logo">
            <img src="${pageContext.request.contextPath}/images/logo.png" alt="Travel Sri Lanka" style="height: 30px; margin-right: 10px; vertical-align: middle;">
            Travel Sri Lanka
        </a>
    </div>
</header>

<section class="section">
    <div class="form-container">
        <h2 class="text-center mb-3">Sign In</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <c:if test="${not empty success}">
            <div class="alert alert-success">${success}</div>
        </c:if>

        <form method="post" action="${pageContext.request.contextPath}/auth">
            <input type="hidden" name="action" value="login">

            <div class="form-group">
                <label for="email">Email Address</label>
                <input type="email" id="email" name="email" class="form-control" required
                       placeholder="Enter your email">
            </div>

            <div class="form-group">
                <label for="password">Password</label>
                <input type="password" id="password" name="password" class="form-control" required
                       placeholder="Enter your password">
            </div>

            <button type="submit" class="btn btn-primary">Sign In</button>
        </form>
    </div>
</section>
</body>
</html>