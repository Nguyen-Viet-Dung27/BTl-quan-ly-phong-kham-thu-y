package com.petcare.controller.admin;

import com.petcare.dao.UserDAO;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

public class AdminUserServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            // Retrieve all users (doctors, customers, maybe admins)
            List<User> users = userDAO.findAll();
            req.setAttribute("users", users);
            
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) {
                req.setAttribute("success", msg);
                req.getSession().removeAttribute("success");
            }
            
            req.getRequestDispatcher("/WEB-INF/views/admin/users.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        
        try {
            if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                userDAO.delete(id);
                req.getSession().setAttribute("success", "Đã xóa tài khoản thành công!");
            } else if ("update".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                User user = userDAO.findById(id);
                if (user != null) {
                    user.setEmail(req.getParameter("email"));
                    user.setFullName(req.getParameter("fullName"));
                    user.setPhone(req.getParameter("phone"));
                    userDAO.update(user);
                    
                    String newPass = req.getParameter("password");
                    if (newPass != null && !newPass.isEmpty()) {
                        userDAO.updatePassword(id, newPass);
                    }
                    req.getSession().setAttribute("success", "Đã cập nhật thông tin tài khoản!");
                }
            }
            
            resp.sendRedirect(req.getContextPath() + "/admin/users");
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
