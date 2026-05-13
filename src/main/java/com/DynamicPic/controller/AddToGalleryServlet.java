package com.DynamicPic.controller;

import java.io.IOException;
import java.util.List;
import com.DynamicPic.dao.*;
import com.DynamicPic.model.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/addToGallery")
public class AddToGalleryServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        res.setContentType("application/json");
        res.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        if (session == null || !(session.getAttribute("user") instanceof User)) {
            res.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            res.getWriter().write("{\"success\":false,\"message\":\"Not logged in\"}"); return;
        }
        User user = (User) session.getAttribute("user");

        String imageUrl = req.getParameter("imageUrl");
        String title    = req.getParameter("title");
        if (imageUrl == null || imageUrl.isBlank()) {
            res.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            res.getWriter().write("{\"success\":false,\"message\":\"No image URL\"}"); return;
        }
        if (title == null || title.isBlank()) title = "Explore Import";

        AlbumDAO albumDAO = new AlbumDAO();
        int albumId = -1;
        for (Album a : albumDAO.findAlbumsByUserId(user.getUserId()))
            if ("Explore Imports".equalsIgnoreCase(a.getAlbumName())) { albumId = a.getAlbumId(); break; }

        if (albumId < 0) {
            Album nb = new Album();
            nb.setAlbumName("Explore Imports"); nb.setDescription("Saved from Explore.");
            nb.setUserId(user.getUserId());
            albumId = albumDAO.createAlbum(nb);
        }

        if (albumId < 0) {
            res.setStatus(500); res.getWriter().write("{\"success\":false,\"message\":\"Could not create album\"}"); return;
        }

        Photo photo = new Photo();
        photo.setTitle(title); photo.setFilePath(imageUrl); photo.setAlbumId(albumId);
        int newId = new PhotoDAO().addPhoto(photo);
        if (newId > 0) {
            new UserDAO().logAction(user.getUserId(), "Saved from Explore: " + title);
            res.getWriter().write("{\"success\":true,\"message\":\"Saved to gallery!\"}");
        } else {
            res.setStatus(500); res.getWriter().write("{\"success\":false,\"message\":\"DB error\"}");
        }
    }
}
