package com.DynamicPic.controller;

import java.io.IOException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws IOException {
        HttpSession s = req.getSession(false);
        if (s != null) s.invalidate();
        IndexServlet.noCache(res);
        res.setHeader("Clear-Site-Data", "\"cache\",\"cookies\",\"storage\"");
        res.sendRedirect(req.getContextPath() + "/login");
    }
}
