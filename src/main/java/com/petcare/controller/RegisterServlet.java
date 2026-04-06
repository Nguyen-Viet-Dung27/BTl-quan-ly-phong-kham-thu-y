package com.petcare.controller;

import com.petcare.dao.UserDAO;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;

public class RegisterServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username") != null ? req.getParameter("username").trim() : null;
        String password = req.getParameter("password");
        String confirm  = req.getParameter("confirmPassword");
        String email    = req.getParameter("email") != null ? req.getParameter("email").trim() : null;
        String fullName = req.getParameter("fullName") != null ? req.getParameter("fullName").trim() : null;
        String phone    = req.getParameter("phone") != null ? req.getParameter("phone").trim() : null;

        // Validations
        if (isEmpty(username) || isEmpty(password) || isEmpty(email) || isEmpty(fullName)) {
            req.setAttribute("error", "Vui lòng điền đầy đủ thông tin.");
            forward(req, resp); return;
        }
        if (!password.equals(confirm)) {
            req.setAttribute("error", "Mật khẩu xác nhận không khớp.");
            forward(req, resp); return;
        }
        if (password.length() < 6) {
            req.setAttribute("error", "Mật khẩu phải có ít nhất 6 ký tự.");
            forward(req, resp); return;
        }

        try {
            if (userDAO.existsByUsername(username)) {
                req.setAttribute("error", "Tên đăng nhập đã tồn tại.");
                forward(req, resp); return;
            }
            if (userDAO.existsByEmail(email)) {
                req.setAttribute("error", "Email đã được sử dụng.");
                forward(req, resp); return;
            }

            User user = new User();
            user.setUsername(username);
            user.setPassword(password);
            user.setEmail(email);
            user.setFullName(fullName);
            user.setPhone(phone);
            user.setRole(User.Role.CUSTOMER);
            user.setActive(true);

            int id = userDAO.insert(user);
            if (id > 0) {
                req.setAttribute("success", "Đăng ký thành công! Vui lòng đăng nhập.");
                req.getRequestDispatcher("/WEB-INF/views/login.jsp").forward(req, resp);
            } else {
                req.setAttribute("error", "Đăng ký thất bại. Vui lòng thử lại.");
                forward(req, resp);
            }
        } catch (Throwable e) {
            e.printStackTrace();
            String msg = e.getMessage();
            req.setAttribute("error", "Lỗi hệ thống: " + (msg != null ? msg : e.toString()));
            forward(req, resp);
        }
    }

    private boolean isEmpty(String s) { return s == null || s.trim().isEmpty(); }
    private void forward(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/register.jsp").forward(req, resp);
    }
}
