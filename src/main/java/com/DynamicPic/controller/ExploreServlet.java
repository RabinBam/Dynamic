package com.DynamicPic.controller;

import java.io.IOException;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/explore")
public class ExploreServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        HttpSession s = req.getSession(false);
        User user = s == null ? null : (User) s.getAttribute("user");
        if (user == null) { res.sendRedirect(req.getContextPath() + "/login"); return; }
        req.setAttribute("page", "explore");
        req.getRequestDispatcher("/WEB-INF/Pages/explore.jsp").forward(req, res);
    }
}
