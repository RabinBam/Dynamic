package com.DynamicPic.controller;

import java.io.IOException;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet(urlPatterns = {"/", "/index"})
public class IndexServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        noCache(res);
        HttpSession s = req.getSession(false);
        User u = s == null ? null : (User) s.getAttribute("user");
        if (u != null) {
            res.sendRedirect(req.getContextPath() + (isAdmin(u) ? "/admin/dashboard" : "/gallery"));
            return;
        }
        req.getRequestDispatcher("/WEB-INF/Pages/index.jsp").forward(req, res);
    }
    private boolean isAdmin(User u) { return "admin".equalsIgnoreCase(u.getRole()); }
    static void noCache(HttpServletResponse r) {
        r.setHeader("Cache-Control","no-cache,no-store,must-revalidate");
        r.setHeader("Pragma","no-cache"); r.setDateHeader("Expires",0);
    }
}
