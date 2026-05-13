package com.DynamicPic.controller;

import java.io.IOException;
import java.security.SecureRandom;
import com.DynamicPic.dao.UserDAO;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {

    private static final long TTL_MS = 5 * 60 * 1000L;
    private static final SecureRandom RAND = new SecureRandom();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        req.getRequestDispatcher("/WEB-INF/Pages/forgot-password.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        String action = safe(req.getParameter("action"));
        if ("reset".equalsIgnoreCase(action)) { handleReset(req, res); return; }
        handleRequest(req, res);
    }

    private void handleRequest(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        String email = safe(req.getParameter("email"));
        if (email.isEmpty()) {
            req.setAttribute("error", "Please enter your email address.");
            forward(req, res); return;
        }
        UserDAO dao = new UserDAO();
        User user = dao.findUserByEmail(email);
        if (user == null) {
            req.setAttribute("error", "No account found with that email.");
            forward(req, res); return;
        }
        String code = String.format("%06d", RAND.nextInt(1_000_000));
        HttpSession s = req.getSession(true);
        s.setAttribute("resetCode",    code);
        s.setAttribute("resetUserId",  user.getUserId());
        s.setAttribute("resetEmail",   user.getEmail());
        s.setAttribute("resetExpires", System.currentTimeMillis() + TTL_MS);
        s.setMaxInactiveInterval(10 * 60);

        req.setAttribute("message",       "Code generated. Enter it below to reset your password.");
        req.setAttribute("generatedCode", code);
        req.setAttribute("email",         user.getEmail());
        forward(req, res);
    }

    private void handleReset(HttpServletRequest req, HttpServletResponse res) throws IOException, ServletException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("resetCode") == null) {
            req.setAttribute("error", "Session expired. Please request a new code.");
            forward(req, res); return;
        }
        long exp = (long) s.getAttribute("resetExpires");
        if (System.currentTimeMillis() > exp) {
            clearReset(s);
            req.setAttribute("error", "Code expired. Please request a new one.");
            forward(req, res); return;
        }
        String submitted = safe(req.getParameter("code"));
        String stored    = (String) s.getAttribute("resetCode");
        if (!stored.equals(submitted)) {
            req.setAttribute("error", "Invalid code.");
            req.setAttribute("generatedCode", stored);
            req.setAttribute("email", s.getAttribute("resetEmail"));
            forward(req, res); return;
        }
        String np = safe(req.getParameter("newPassword"));
        String cp = safe(req.getParameter("confirmPassword"));
        if (np.length() < 6) {
            req.setAttribute("error", "Password must be at least 6 characters.");
            req.setAttribute("generatedCode", stored);
            req.setAttribute("email", s.getAttribute("resetEmail"));
            forward(req, res); return;
        }
        if (!np.equals(cp)) {
            req.setAttribute("error", "Passwords do not match.");
            req.setAttribute("generatedCode", stored);
            req.setAttribute("email", s.getAttribute("resetEmail"));
            forward(req, res); return;
        }
        int uid = (int) s.getAttribute("resetUserId");
        UserDAO dao = new UserDAO();
        boolean ok = dao.updatePasswordById(uid, np);
        clearReset(s);
        if (ok) {
            dao.logAction(uid, "Password reset via forgot-password flow");
            res.sendRedirect(req.getContextPath() + "/login?success=Password+updated.+Please+log+in.");
        } else {
            req.setAttribute("error", "Could not update password. Please try again.");
            forward(req, res);
        }
    }

    private void clearReset(HttpSession s) {
        s.removeAttribute("resetCode"); s.removeAttribute("resetUserId");
        s.removeAttribute("resetEmail"); s.removeAttribute("resetExpires");
    }
    private void forward(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/Pages/forgot-password.jsp").forward(req, res);
    }
    private String safe(String v) { return v == null ? "" : v.trim(); }
}
