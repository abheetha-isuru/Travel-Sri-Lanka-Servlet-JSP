package com.travelsrilanka.util;

import javax.servlet.http.Part;
import java.io.IOException;
import java.io.InputStream;
import java.util.Arrays;
import java.util.List;

public class FileUploadUtil {
    
    private static final long MAX_FILE_SIZE = 5 * 1024 * 1024; // 5MB
    private static final List<String> ALLOWED_MIME_TYPES = Arrays.asList(
        "image/jpeg", "image/jpg", "image/png", "image/gif", "image/webp"
    );
    
    public static class ValidationResult {
        private boolean valid;
        private String errorMessage;
        
        public ValidationResult(boolean valid, String errorMessage) {
            this.valid = valid;
            this.errorMessage = errorMessage;
        }
        
        public boolean isValid() { return valid; }
        public String getErrorMessage() { return errorMessage; }
    }
    
    public static ValidationResult validateImageUpload(Part filePart) {
        if (filePart == null) {
            return new ValidationResult(false, "No file selected");
        }
        
        // Check file size
        if (filePart.getSize() > MAX_FILE_SIZE) {
            return new ValidationResult(false, "File size exceeds 5MB limit");
        }
        
        if (filePart.getSize() == 0) {
            return new ValidationResult(false, "File is empty");
        }
        
        // Check MIME type
        String contentType = filePart.getContentType();
        if (contentType == null || !ALLOWED_MIME_TYPES.contains(contentType.toLowerCase())) {
            return new ValidationResult(false, "Invalid file type. Only JPEG, PNG, GIF, and WebP images are allowed");
        }
        
        // Check file extension
        String fileName = filePart.getSubmittedFileName();
        if (fileName == null || !hasValidImageExtension(fileName)) {
            return new ValidationResult(false, "Invalid file extension");
        }
        
        return new ValidationResult(true, null);
    }
    
    private static boolean hasValidImageExtension(String fileName) {
        String extension = fileName.substring(fileName.lastIndexOf(".") + 1).toLowerCase();
        return Arrays.asList("jpg", "jpeg", "png", "gif", "webp").contains(extension);
    }
    
    public static byte[] readFileBytes(Part filePart) throws IOException {
        try (InputStream inputStream = filePart.getInputStream()) {
            return inputStream.readAllBytes();
        }
    }
}
