package com.DynamicPic.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import com.DynamicPic.dao.*;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/profile")
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User sessionUser = auth(req, res); if (sessionUser == null) return;

        UserDAO uDao   = new UserDAO();
        AlbumDAO aDao  = new AlbumDAO();
        PhotoDAO pDao  = new PhotoDAO();

        String uidParam = req.getParameter("userId");
        User profileUser = sessionUser;

        if (uidParam != null && !uidParam.isBlank()) {
            if (!"admin".equalsIgnoreCase(sessionUser.getRole())) {
                res.sendRedirect(req.getContextPath() + "/profile"); return;
            }
            try {
                User found = uDao.findUserById(Integer.parseInt(uidParam));
                if (found == null) { res.sendRedirect(req.getContextPath() + "/admin/dashboard"); return; }
                profileUser = found;
            } catch (NumberFormatException e) { res.sendRedirect(req.getContextPath() + "/admin/dashboard"); return; }
        }

        req.setAttribute("profileUser",  profileUser);
        req.setAttribute("isOwnProfile", profileUser.getUserId() == sessionUser.getUserId());
        req.setAttribute("albumCount",   aDao.countAlbumsByUser(profileUser.getUserId()));
        req.setAttribute("photoCount",   pDao.countPhotosByUser(profileUser.getUserId()));
        req.setAttribute("recentLogs",   uDao.findAuditLogsByUser(profileUser.getUserId(), 10));

        if (req.getParameter("message") != null) req.setAttribute("message", req.getParameter("message"));
        if (req.getParameter("error")   != null) req.setAttribute("error",   req.getParameter("error"));

        req.getRequestDispatcher("/WEB-INF/Pages/profile.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User sessionUser = auth(req, res); if (sessionUser == null) return;

        int targetId = sessionUser.getUserId();
        String tidParam = req.getParameter("targetUserId");
        if (tidParam != null && !tidParam.isBlank()) {
            if (!"admin".equalsIgnoreCase(sessionUser.getRole())) {
                redirect(res, req.getContextPath() + "/profile", "error", "Access denied."); return;
            }
            try { targetId = Integer.parseInt(tidParam); }
            catch (NumberFormatException e) { redirect(res, req.getContextPath() + "/profile", "error", "Invalid ID."); return; }
        }

        String fn    = safe(req.getParameter("firstName"));
        String ln    = safe(req.getParameter("lastName"));
        String email = safe(req.getParameter("email"));

        if (fn.isEmpty() || ln.isEmpty() || email.isEmpty()) {
            redirect(res, req.getContextPath() + "/profile", "error", "Name and email are required."); return;
        }

        UserDAO dao = new UserDAO();
        if (dao.emailExistsExcluding(email, targetId)) {
            redirect(res, req.getContextPath() + "/profile", "error", "Email already in use by another account."); return;
        }

        User updated = new User();
        updated.setUserId(targetId);
        updated.setFirstName(fn); updated.setLastName(ln); updated.setEmail(email);

        if ("admin".equalsIgnoreCase(sessionUser.getRole())) {
            String role = safe(req.getParameter("role"));
            updated.setRole(role.isEmpty() ? "user" : role);
        } else {
            User ex = dao.findUserById(targetId);
            updated.setRole(ex != null ? ex.getRole() : "user");
        }

        String np = safe(req.getParameter("newPassword"));
        String cp = safe(req.getParameter("confirmPassword"));
        boolean changePw = !np.isEmpty();
        if (changePw) {
            if (np.length() < 6) { redirect(res, req.getContextPath() + "/profile", "error", "Password must be at least 6 characters."); return; }
            if (!np.equals(cp))  { redirect(res, req.getContextPath() + "/profile", "error", "Passwords do not match."); return; }
            updated.setPassword(np);
        }

        boolean ok = dao.updateUser(updated, changePw);
        if (ok) {
            if (targetId == sessionUser.getUserId()) {
                User refreshed = dao.findUserById(targetId);
                if (refreshed != null) req.getSession().setAttribute("user", refreshed);
            }
            dao.logAction(sessionUser.getUserId(), "Updated profile for user ID: " + targetId);
            String dest = req.getContextPath() + "/profile" + (targetId != sessionUser.getUserId() ? "?userId=" + targetId : "");
            redirect(res, dest, "message", "Profile updated successfully.");
        } else {
            redirect(res, req.getContextPath() + "/profile", "error", "Update failed. Please try again.");
        }
    }

    private User auth(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        Object u = s.getAttribute("user");
        if (!(u instanceof User)) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        return (User) u;
    }

    private void redirect(HttpServletResponse res, String base, String key, String msg) throws IOException {
        res.sendRedirect(base + (base.contains("?") ? "&" : "?") + key + "=" + URLEncoder.encode(msg, StandardCharsets.UTF_8));
    }

    private String safe(String v) { return v == null ? "" : v.trim(); }
}
