package com.petcare.controller;

import com.petcare.dao.UserDAO;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;

public class ProfileServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("loggedUser");
        try {
            User fresh = userDAO.findById(user.getId());
            req.setAttribute("profile", fresh);
            req.getRequestDispatcher("/WEB-INF/views/profile.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            if ("update".equals(action)) {
                user.setFullName(req.getParameter("fullName"));
                user.setEmail(req.getParameter("email"));
                user.setPhone(req.getParameter("phone"));
                userDAO.update(user);
                req.getSession().setAttribute("loggedUser", userDAO.findById(user.getId()));
                req.setAttribute("success", "Cập nhật hồ sơ thành công!");
            } else if ("password".equals(action)) {
                String current = req.getParameter("currentPassword");
                String newPass = req.getParameter("newPassword");
                User fresh = userDAO.findById(user.getId());
                if (!current.equals(fresh.getPassword())) {
                    req.setAttribute("error", "Mật khẩu hiện tại không đúng.");
                } else if (newPass == null || newPass.length() < 6) {
                    req.setAttribute("error", "Mật khẩu mới phải có ít nhất 6 ký tự.");
                } else {
                    userDAO.updatePassword(user.getId(), newPass);
                    req.setAttribute("success", "Đổi mật khẩu thành công!");
                }
            }
            doGet(req, resp);
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
