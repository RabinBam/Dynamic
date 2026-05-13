package com.DynamicPic.controller;

import java.io.*;
import java.nio.file.*;
import java.util.*;
import com.DynamicPic.dao.*;
import com.DynamicPic.model.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.*;
import jakarta.servlet.http.*;

@WebServlet("/upload")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize       = 500L * 1024 * 1024,
    maxRequestSize    = 1000L * 1024 * 1024
)
public class UploadServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User user = auth(req, res); if (user == null) return;
        AlbumDAO dao = new AlbumDAO();
        req.setAttribute("albums", dao.findAlbumsByUserId(user.getUserId()));
        req.setAttribute("page", "upload");
        req.getRequestDispatcher("/WEB-INF/Pages/upload.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User user = auth(req, res); if (user == null) return;

        String uploadBase = getServletContext().getRealPath("/uploads");
        Path userPath = Paths.get(uploadBase, String.valueOf(user.getUserId()));
        if (!Files.exists(userPath)) Files.createDirectories(userPath);

        int albumId = resolveAlbum(req, user);
        int success = 0, fail = 0;

        try {
            for (Part part : req.getParts()) {
                if (!"file".equals(part.getName())) continue;
                String name = extractName(part);
                if (name == null || name.isEmpty()) continue;
                if (!isValid(name)) { fail++; continue; }
                String safe = sanitize(name);
                try {
                    Files.copy(part.getInputStream(), userPath.resolve(safe), StandardCopyOption.REPLACE_EXISTING);
                    if (albumId > 0) {
                        Photo p = new Photo();
                        p.setTitle(stripExt(safe));
                        p.setFilePath(safe);
                        p.setAlbumId(albumId);
                        new PhotoDAO().addPhoto(p);
                        new UserDAO().logAction(user.getUserId(), "Uploaded: " + safe);
                    }
                    success++;
                } catch (Exception e) { e.printStackTrace(); fail++; }
            }
        } catch (Exception e) { e.printStackTrace(); }

        StringBuilder url = new StringBuilder(req.getContextPath()).append("/upload");
        if (success > 0) url.append("?success=").append(java.net.URLEncoder.encode(success + " file(s) uploaded.", java.nio.charset.StandardCharsets.UTF_8));
        if (fail > 0)    url.append(success > 0 ? "&" : "?").append("error=").append(java.net.URLEncoder.encode(fail + " file(s) failed.", java.nio.charset.StandardCharsets.UTF_8));
        res.sendRedirect(url.toString());
    }

    private int resolveAlbum(HttpServletRequest req, User user) {
        String p = req.getParameter("albumId");
        if (p != null && !p.isBlank()) {
            try { int id = Integer.parseInt(p.trim()); if (id > 0) return id; } catch (NumberFormatException ignored) {}
        }
        AlbumDAO dao = new AlbumDAO();
        for (Album a : dao.findAlbumsByUserId(user.getUserId()))
            if ("My Uploads".equalsIgnoreCase(a.getAlbumName())) return a.getAlbumId();
        Album def = new Album();
        def.setAlbumName("My Uploads"); def.setDescription("Auto-created album.");
        def.setUserId(user.getUserId());
        int id = dao.createAlbum(def); return id > 0 ? id : -1;
    }

    private String extractName(Part part) {
        String cd = part.getHeader("content-disposition");
        if (cd == null) return null;
        for (String seg : cd.split(";")) {
            String t = seg.trim();
            if (t.startsWith("filename")) {
                String raw = t.substring(t.indexOf('=') + 1).trim().replace("\"", "");
                int sep = Math.max(raw.lastIndexOf('/'), raw.lastIndexOf('\\'));
                return sep >= 0 ? raw.substring(sep + 1) : raw;
            }
        }
        return null;
    }

    private boolean isValid(String name) {
        String l = name.toLowerCase();
        for (String ext : new String[]{".jpg",".jpeg",".png",".gif",".mp4",".mov",".pdf"})
            if (l.endsWith(ext)) return true;
        return false;
    }

    private String sanitize(String name) { return name.replaceAll("[^a-zA-Z0-9.\\-_]", "_"); }
    private String stripExt(String name) { int d = name.lastIndexOf('.'); return d > 0 ? name.substring(0, d) : name; }

    private User auth(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        Object u = s.getAttribute("user");
        if (!(u instanceof User)) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        return (User) u;
    }
}
