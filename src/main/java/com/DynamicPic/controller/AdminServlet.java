package com.DynamicPic.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import com.DynamicPic.dao.UserDAO;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/admin/dashboard")
public class AdminServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User admin = requireAdmin(req, res); if (admin == null) return;

        UserDAO dao = new UserDAO();
        String editId = req.getParameter("editId");
        if (editId != null && !editId.isBlank()) {
            try { req.setAttribute("editingUser", dao.findUserById(Integer.parseInt(editId))); }
            catch (NumberFormatException ignored) {}
        }

        req.setAttribute("users", dao.findAllUsers());
        if (req.getParameter("message") != null) req.setAttribute("message", req.getParameter("message"));
        if (req.getParameter("error")   != null) req.setAttribute("error",   req.getParameter("error"));

        req.getRequestDispatcher("/WEB-INF/Pages/adminDashboard.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User admin = requireAdmin(req, res); if (admin == null) return;
        String action = req.getParameter("action");
        UserDAO dao = new UserDAO();

        try {
            if ("create".equalsIgnoreCase(action)) {
                User u = new User();
                u.setFirstName(req.getParameter("firstName")); u.setLastName(req.getParameter("lastName"));
                u.setEmail(req.getParameter("email")); u.setPassword(req.getParameter("password"));
                u.setRole(req.getParameter("role"));
                boolean ok = dao.createUser(u);
                if (ok) dao.logAction(admin.getUserId(), "Admin created user: " + u.getEmail());
                msg(res, req, ok ? "User created." : "Failed to create user.", !ok);

            } else if ("update".equalsIgnoreCase(action)) {
                User u = new User();
                u.setUserId(Integer.parseInt(req.getParameter("userId")));
                u.setFirstName(req.getParameter("firstName")); u.setLastName(req.getParameter("lastName"));
                u.setEmail(req.getParameter("email")); u.setRole(req.getParameter("role"));
                String pw = req.getParameter("password");
                boolean changePw = pw != null && !pw.isBlank();
                if (changePw) u.setPassword(pw);
                boolean ok = dao.updateUser(u, changePw);
                if (ok) dao.logAction(admin.getUserId(), "Admin updated user ID: " + u.getUserId());
                msg(res, req, ok ? "User updated." : "Failed to update user.", !ok);

            } else if ("delete".equalsIgnoreCase(action)) {
                int uid = Integer.parseInt(req.getParameter("userId"));
                if (uid == admin.getUserId()) { msg(res, req, "Cannot delete your own account.", true); return; }
                boolean ok = dao.deleteUser(uid);
                if (ok) dao.logAction(admin.getUserId(), "Admin deleted user ID: " + uid);
                msg(res, req, ok ? "User deleted." : "Failed to delete user.", !ok);

            } else { msg(res, req, "Unknown action.", true); }
        } catch (Exception e) { e.printStackTrace(); msg(res, req, "Operation failed: " + e.getMessage(), true); }
    }

    private User requireAdmin(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        Object u = s.getAttribute("user");
        if (!(u instanceof User)) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        User user = (User) u;
        if (!"admin".equalsIgnoreCase(user.getRole())) {
            res.sendRedirect(req.getContextPath() + "/gallery?error=" +
                URLEncoder.encode("Admin access required.", StandardCharsets.UTF_8)); return null;
        }
        return user;
    }

    private void msg(HttpServletResponse res, HttpServletRequest req, String text, boolean isError) throws IOException {
        String key = isError ? "error" : "message";
        res.sendRedirect(req.getContextPath() + "/admin/dashboard?" + key + "=" +
            URLEncoder.encode(text, StandardCharsets.UTF_8));
    }
}
