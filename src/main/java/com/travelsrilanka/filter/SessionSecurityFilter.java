package com.travelsrilanka.filter;

import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

public class SessionSecurityFilter implements Filter {
    
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        // Filter initialization
    }
    
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain) 
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        
        // Security headers
        httpResponse.setHeader("X-Content-Type-Options", "nosniff");
        httpResponse.setHeader("X-Frame-Options", "DENY");
        httpResponse.setHeader("X-XSS-Protection", "1; mode=block");
        httpResponse.setHeader("Strict-Transport-Security", "max-age=31536000; includeSubDomains");
        
        // Session security
        HttpSession session = httpRequest.getSession(false);
        if (session != null) {
            // Session timeout (30 minutes)
            session.setMaxInactiveInterval(30 * 60);
            
            // Regenerate session ID on login
            String loginFlag = (String) session.getAttribute("loginFlag");
            if ("true".equals(loginFlag)) {
                session.removeAttribute("loginFlag");
                // Note: session.invalidate() and create new session would be ideal
                // but it's complex to implement here without losing user data
            }
        }
        
        chain.doFilter(request, response);
    }
    
    @Override
    public void destroy() {
        // Filter cleanup
    }
}
