
package com.travelsrilanka.service;

import javax.mail.*;
import javax.mail.internet.*;
import java.util.Properties;

public class EmailService {
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";

    // Email username: Replace with your own email address.
    private static final String EMAIL_USERNAME = "YOUR_EMAIL_ADDRESS";

    // Email password: Replace with your own Gmail App Password.
    // Do not use your normal Gmail account password.
    private static final String EMAIL_PASSWORD = "YOUR_GMAIL_APP_PASSWORD";
    
    public static boolean sendEmail(String to, String subject, String body) {
        try {
            Properties props = new Properties();
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.host", SMTP_HOST);
            props.put("mail.smtp.port", SMTP_PORT);
            
            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
                }
            });
            
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(EMAIL_USERNAME));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));
            message.setSubject(subject);
            message.setText(body);
            
            Transport.send(message);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public static boolean sendApplicationConfirmation(String userEmail, String userName, String serviceType) {
        String subject = "Application Confirmation - Travel Sri Lanka";
        String body = "Dear " + userName + ",\n\n" +
                     "Thank you for your application for " + serviceType + ".\n" +
                     "We have received your request and will review it within 24-48 hours.\n" +
                     "You will receive an update once our team has processed your application.\n\n" +
                     "Best regards,\n" +
                     "Travel Sri Lanka Team";
        
        return sendEmail(userEmail, subject, body);
    }
    
    public static boolean sendContactConfirmation(String userEmail, String userName) {
        String subject = "Message Received - Travel Sri Lanka";
        String body = "Dear " + userName + ",\n\n" +
                     "Thank you for contacting Travel Sri Lanka.\n" +
                     "We have received your message and will respond within 24 hours.\n" +
                     "Our team will get back to you as soon as possible.\n\n" +
                     "Best regards,\n" +
                     "Travel Sri Lanka Team";
        
        return sendEmail(userEmail, subject, body);
    }
    
    public static boolean sendPasswordResetCode(String userEmail, String userName, String resetCode) {
        String subject = "Password Change Verification - Travel Sri Lanka";
        String body = "Dear " + userName + ",\n\n" +
                     "You have requested to change your password.\n" +
                     "Your verification code is: " + resetCode + "\n" +
                     "This code will expire in 15 minutes.\n\n" +
                     "If you did not request this change, please ignore this email.\n\n" +
                     "Best regards,\n" +
                     "Travel Sri Lanka Team";
        
        return sendEmail(userEmail, subject, body);
    }
}
