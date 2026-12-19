package com.travelsrilanka.servlet;

import com.travelsrilanka.util.DatabaseUtil;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;

public class ProfileImageDisplayServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String userId = request.getParameter("userId");

        if (userId == null || userId.trim().isEmpty()) {
            sendDefaultImage(response);
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            PreparedStatement stmt = conn.prepareStatement(
                    "SELECT profile_image_data FROM users WHERE user_id = ?"
            );
            stmt.setInt(1, Integer.parseInt(userId.trim()));
            ResultSet rs = stmt.executeQuery();

            if (rs.next()) {
                byte[] imageData = rs.getBytes("profile_image_data");

                if (imageData != null && imageData.length > 0) {
                    response.setContentType("image/jpeg");
                    response.setContentLength(imageData.length);
                    response.getOutputStream().write(imageData);
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        sendDefaultImage(response);
    }

    private void sendDefaultImage(HttpServletResponse response) throws IOException {
        String svg = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>" +
                "<svg width=\"120\" height=\"120\" viewBox=\"0 0 120 120\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">" +
                "<circle cx=\"60\" cy=\"60\" r=\"60\" fill=\"url(#gradient)\"/>" +
                "<circle cx=\"60\" cy=\"45\" r=\"18\" fill=\"white\"/>" +
                "<path d=\"M30 90 Q60 120 90 90 L60 110 L30 90\" fill=\"white\"/>" +
                "<defs>" +
                "<linearGradient id=\"gradient\" x1=\"0\" y1=\"0\" x2=\"120\" y2=\"120\" gradientUnits=\"userSpaceOnUse\">" +
                "<stop stop-color=\"#348f50\"/>" +
                "<stop offset=\"1\" stop-color=\"#56b4d3\"/>" +
                "</linearGradient>" +
                "</defs>" +
                "</svg>";

        response.setContentType("image/svg+xml");
        response.getOutputStream().write(svg.getBytes());
    }
}