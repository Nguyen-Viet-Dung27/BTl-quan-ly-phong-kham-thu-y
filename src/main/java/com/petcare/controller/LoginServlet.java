package com.petcare.controller;

import com.petcare.dao.UserDAO;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;

public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        // If already logged in, redirect to dashboard
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("loggedUser") != null) {
            redirectToDashboard((User) session.getAttribute("loggedUser"), req, resp);
            return;
        }
        req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username") != null ? req.getParameter("username").trim() : null;
        String password = req.getParameter("password");

        // Backend validation
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            req.setAttribute("error", "Vui lòng nhập đầy đủ thông tin.");
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = userDAO.findByUsername(username);

            if (user != null && password.equals(user.getPassword())) {
                HttpSession session = req.getSession(true);
                session.setAttribute("loggedUser", user);
                session.setAttribute("userId", user.getId());
                session.setAttribute("userRole", user.getRole().name());
                session.setMaxInactiveInterval(60 * 60); // 1 hour
                redirectToDashboard(user, req, resp);
            } else {
                req.setAttribute("error", "Tên đăng nhập hoặc mật khẩu không đúng.");
                req.setAttribute("username", username);
                req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            }
        } catch (Throwable e) {
            e.printStackTrace();
            String msg = e.getMessage();
            req.setAttribute("error", "Lỗi hệ thống: " + (msg != null ? msg : e.toString()));
            req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
        }
    }

    private void redirectToDashboard(User user, HttpServletRequest req, HttpServletResponse resp)
            throws IOException {
        String ctx = req.getContextPath();
        switch (user.getRole()) {
            case ADMIN:    resp.sendRedirect(ctx + "/admin/dashboard"); break;
            case DOCTOR:   resp.sendRedirect(ctx + "/doctor/dashboard"); break;
            case CUSTOMER: resp.sendRedirect(ctx + "/customer/dashboard"); break;
        }
    }
}
