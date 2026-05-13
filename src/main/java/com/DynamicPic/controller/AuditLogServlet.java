package com.DynamicPic.controller;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;
import com.DynamicPic.dao.UserDAO;
import com.DynamicPic.model.*;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/admin/audit-log")
public class AuditLogServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        User admin = requireAdmin(req, res); if (admin == null) return;

        UserDAO dao = new UserDAO();
        String filterParam = req.getParameter("userId");
        User filterUser = null;
        List<AuditLog> logs;

        if (filterParam != null && !filterParam.isBlank()) {
            try {
                int fid = Integer.parseInt(filterParam);
                filterUser = dao.findUserById(fid);
                logs = dao.findAuditLogsByUser(fid, 100);
            } catch (NumberFormatException e) { logs = dao.findAllAuditLogs(100); }
        } else {
            logs = dao.findAllAuditLogs(100);
        }

        req.setAttribute("logs",       logs);
        req.setAttribute("filterUser", filterUser);
        req.setAttribute("allUsers",   dao.findAllUsers());
        req.getRequestDispatcher("/WEB-INF/Pages/auditLog.jsp").forward(req, res);
    }

    private User requireAdmin(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s == null) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        Object u = s.getAttribute("user");
        if (!(u instanceof User)) { res.sendRedirect(req.getContextPath() + "/login"); return null; }
        User user = (User) u;
        if (!"admin".equalsIgnoreCase(user.getRole())) {
            res.sendRedirect(req.getContextPath() + "/gallery?error=" +
                URLEncoder.encode("Admin access required.", StandardCharsets.UTF_8));
            return null;
        }
        return user;
    }
}
