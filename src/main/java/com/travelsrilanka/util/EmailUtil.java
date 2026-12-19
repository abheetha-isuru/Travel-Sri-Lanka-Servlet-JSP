
package com.travelsrilanka.util;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;
import java.util.concurrent.CompletableFuture;

public class EmailUtil {
    
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";

    // Email username: Replace with your own email address.
    private static final String EMAIL_USERNAME = "YOUR_EMAIL_ADDRESS";

    // Email password: Replace with your own Gmail App Password.
    // Do not use your normal Gmail account password.
    private static final String EMAIL_PASSWORD = "YOUR_GMAIL_APP_PASSWORD";
    
    private static Session getEmailSession() {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        props.put("mail.smtp.ssl.trust", SMTP_HOST);
        
        return Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
    }
    
    // Async email sending
    public static CompletableFuture<Boolean> sendEmailAsync(String to, String subject, String body) {
        return CompletableFuture.supplyAsync(() -> {
            try {
                return sendEmail(to, subject, body);
            } catch (Exception e) {
                e.printStackTrace();
                return false;
            }
        });
    }
    
    public static boolean sendEmail(String to, String subject, String body) {
        try {
            Session session = getEmailSession();
            
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setContent(body, "text/html; charset=utf-8");
            
            Transport.send(message);
            return true;
            
        } catch (MessagingException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Email templates
    public static String getWelcomeEmailTemplate(String firstName) {
        return "<html>" +
               "<body style=\"font-family: Arial, sans-serif; line-height: 1.6; color: #333;\">" +
               "<div style=\"max-width: 600px; margin: 0 auto; padding: 20px;\">" +
               "<h2 style=\"color: #348f50;\">Welcome to Travel Sri Lanka!</h2>" +
               "<p>Dear " + firstName + ",</p>" +
               "<p>Thank you for registering with Travel Sri Lanka. We're excited to help you discover the beauty of Sri Lanka!</p>" +
               "<p>You can now:</p>" +
               "<ul>" +
               "<li>Browse our travel services</li>" +
               "<li>Apply for travel packages</li>" +
               "<li>Read and interact with our travel blog</li>" +
               "<li>Manage your profile</li>" +
               "</ul>" +
               "<p>Best regards,<br>Travel Sri Lanka Team</p>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
    
    public static String getPasswordResetTemplate(String firstName, String resetLink) {
        return "<html>" +
               "<body style=\"font-family: Arial, sans-serif; line-height: 1.6; color: #333;\">" +
               "<div style=\"max-width: 600px; margin: 0 auto; padding: 20px;\">" +
               "<h2 style=\"color: #348f50;\">Password Reset Request</h2>" +
               "<p>Dear " + firstName + ",</p>" +
               "<p>You requested a password reset for your Travel Sri Lanka account.</p>" +
               "<p>Click the link below to reset your password:</p>" +
               "<p><a href=\"" + resetLink + "\" style=\"background: #348f50; color: white; padding: 10px 20px; text-decoration: none; border-radius: 5px;\">Reset Password</a></p>" +
               "<p>If you didn't request this, please ignore this email.</p>" +
               "<p>Best regards,<br>Travel Sri Lanka Team</p>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
    
    public static String getContactFormTemplate(String name, String email, String subject, String message) {
        return "<html>" +
               "<body style=\"font-family: Arial, sans-serif; line-height: 1.6; color: #333;\">" +
               "<div style=\"max-width: 600px; margin: 0 auto; padding: 20px;\">" +
               "<h2 style=\"color: #348f50;\">New Contact Form Submission</h2>" +
               "<p><strong>Name:</strong> " + name + "</p>" +
               "<p><strong>Email:</strong> " + email + "</p>" +
               "<p><strong>Subject:</strong> " + subject + "</p>" +
               "<p><strong>Message:</strong></p>" +
               "<div style=\"background: #f8f9fa; padding: 15px; border-left: 4px solid #348f50;\">" +
               message.replace("\n", "<br>") +
               "</div>" +
               "</div>" +
               "</body>" +
               "</html>";
    }
}
