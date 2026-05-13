package com.DynamicPic.controller;

import java.io.IOException;
import java.util.*;
import com.DynamicPic.dao.*;
import com.DynamicPic.model.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(urlPatterns = {"/gallery", "/albums"})
public class MainController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User user = authUser(req, res); if (user == null) return;
        String path = req.getServletPath();

        if ("/gallery".equals(path)) {
            PhotoDAO dao = new PhotoDAO();
            req.setAttribute("photos", dao.findPhotosByUserId(user.getUserId()));
            forward(req, res, "gallery.jsp", "gallery");

        } else if ("/albums".equals(path)) {
            AlbumDAO aDao = new AlbumDAO();
            PhotoDAO pDao = new PhotoDAO();
            List<Album> albums = aDao.findAlbumsByUserId(user.getUserId());
            Map<Integer, Integer> counts = new LinkedHashMap<>();
            for (Album a : albums) counts.put(a.getAlbumId(), pDao.findPhotosByAlbumId(a.getAlbumId()).size());
            req.setAttribute("albums", albums);
            req.setAttribute("photoCounts", counts);
            forward(req, res, "albums.jsp", "albums");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User user = authUser(req, res); if (user == null) return;
        if ("/albums".equals(req.getServletPath())) handleAlbumPost(req, res, user);
        else res.sendRedirect(req.getContextPath() + "/gallery");
    }

    private void handleAlbumPost(HttpServletRequest req, HttpServletResponse res, User user) throws IOException {
        String action = req.getParameter("action");
        AlbumDAO dao = new AlbumDAO(); UserDAO uDao = new UserDAO();

        if ("create".equalsIgnoreCase(action)) {
            Album a = new Album();
            a.setAlbumName(req.getParameter("albumName"));
            a.setDescription(req.getParameter("description"));
            a.setCoverImageUrl(req.getParameter("coverImageUrl"));
            a.setUserId(user.getUserId());
            int id = dao.createAlbum(a);
            if (id > 0) uDao.logAction(user.getUserId(), "Created album: " + a.getAlbumName());
        } else if ("delete".equalsIgnoreCase(action)) {
            try {
                int aid = Integer.parseInt(req.getParameter("albumId"));
                if (dao.deleteAlbum(aid, user.getUserId()))
                    uDao.logAction(user.getUserId(), "Deleted album ID: " + aid);
            } catch (NumberFormatException ignored) {}
        }
        res.sendRedirect(req.getContextPath() + "/albums");
    }

    private User authUser(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        Object u = s.getAttribute("user");
        if (!(u instanceof User)) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        return (User) u;
    }

    private void forward(HttpServletRequest req, HttpServletResponse res, String page, String active)
            throws ServletException, IOException {
        req.setAttribute("page", active);
        req.getRequestDispatcher("/WEB-INF/Pages/" + page).forward(req, res);
    }
}
