package com.DynamicPic.controller;

import java.io.IOException;
import com.DynamicPic.dao.UserDAO;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        HttpSession s = req.getSession(false);
        User u = s == null ? null : (User) s.getAttribute("user");
        if (u != null) { res.sendRedirect(req.getContextPath() + dash(u)); return; }
        req.getRequestDispatcher("/WEB-INF/Pages/login.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        String email = safe(req.getParameter("email"));
        String password = req.getParameter("password");

        if (email.isEmpty() || password == null || password.isBlank()) {
            req.setAttribute("error", "Please enter both email and password.");
            req.getRequestDispatcher("/WEB-INF/Pages/login.jsp").forward(req, res);
            return;
        }

        UserDAO dao = new UserDAO();
        User user = dao.login(email, password);

        if (user != null) {
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);
            session.setMaxInactiveInterval(15 * 60);
            dao.logAction(user.getUserId(), "User logged in");
            res.sendRedirect(req.getContextPath() + dash(user));
        } else {
            req.setAttribute("error", "Invalid email or password.");
            req.getRequestDispatcher("/WEB-INF/Pages/login.jsp").forward(req, res);
        }
    }

    private String dash(User u) { return "admin".equalsIgnoreCase(u.getRole()) ? "/admin/dashboard" : "/gallery"; }
    private String safe(String v) { return v == null ? "" : v.trim(); }
}
