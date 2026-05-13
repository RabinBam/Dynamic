package com.DynamicPic.controller;

import java.io.IOException;
import com.DynamicPic.dao.UserDAO;
import com.DynamicPic.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/signup")
public class SignupServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        HttpSession s = req.getSession(false);
        if (s != null && s.getAttribute("user") != null) {
            res.sendRedirect(req.getContextPath() + "/gallery"); return;
        }
        req.getRequestDispatcher("/WEB-INF/Pages/signup.jsp").forward(req, res);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        IndexServlet.noCache(res);
        String firstName = safe(req.getParameter("firstName"));
        String lastName  = safe(req.getParameter("lastName"));
        String email     = safe(req.getParameter("email"));
        String password  = safe(req.getParameter("password"));

        if (firstName.isEmpty() || lastName.isEmpty() || email.isEmpty() || password.isEmpty()) {
            req.setAttribute("error", "Please fill in all fields.");
            req.getRequestDispatcher("/WEB-INF/Pages/signup.jsp").forward(req, res); return;
        }

        UserDAO dao = new UserDAO();
        if (dao.emailExists(email)) {
            req.setAttribute("error", "That email address is already registered.");
            req.getRequestDispatcher("/WEB-INF/Pages/signup.jsp").forward(req, res); return;
        }

        User user = new User();
        user.setFirstName(firstName); user.setLastName(lastName);
        user.setEmail(email); user.setPassword(password); user.setRole("user");

        if (dao.register(user)) {
            res.sendRedirect(req.getContextPath() + "/login?success=Account+created.+Please+log+in.");
        } else {
            req.setAttribute("error", "Could not create account. Please try again.");
            req.getRequestDispatcher("/WEB-INF/Pages/signup.jsp").forward(req, res);
        }
    }

    private String safe(String v) { return v == null ? "" : v.trim(); }
}
