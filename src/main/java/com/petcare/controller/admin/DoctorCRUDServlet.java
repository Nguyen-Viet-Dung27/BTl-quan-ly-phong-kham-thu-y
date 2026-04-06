package com.petcare.controller.admin;

import com.petcare.dao.DoctorDAO;
import com.petcare.dao.UserDAO;
import com.petcare.model.DoctorProfile;
import com.petcare.model.User;
import com.petcare.util.PaginationUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

public class DoctorCRUDServlet extends HttpServlet {

    private final UserDAO   userDAO   = new UserDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("edit".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                DoctorProfile dp = doctorDAO.findByUserId(id);
                User user = userDAO.findById(id);
                req.setAttribute("editDoctor", dp);
                req.setAttribute("editUser", user);
            }

            int page = PaginationUtil.parsePage(req.getParameter("page"));
            int total = doctorDAO.count();
            PaginationUtil pagination = new PaginationUtil(page, PAGE_SIZE, total);
            List<DoctorProfile> doctors = doctorDAO.findPaginated(pagination.getOffset(), PAGE_SIZE);
            req.setAttribute("doctors", doctors);
            req.setAttribute("pagination", pagination);
            req.getRequestDispatcher("/WEB-INF/views/admin/doctors.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");

        try {
            if ("create".equals(action)) {
                createDoctor(req);
                req.getSession().setAttribute("success", "Tạo bác sĩ thành công!");
            } else if ("update".equals(action)) {
                updateDoctor(req);
                req.getSession().setAttribute("success", "Cập nhật thành công!");
            } else if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                userDAO.deactivate(id);
                req.getSession().setAttribute("success", "Đã vô hiệu hóa bác sĩ.");
            } else if ("activate".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                User u = userDAO.findById(id);
                if (u != null) { u.setActive(true); userDAO.update(u); }
                req.getSession().setAttribute("success", "Đã kích hoạt bác sĩ.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/doctors");
        } catch (Exception e) {
            req.setAttribute("error", "Lỗi: " + e.getMessage());
            doGet(req, resp);
        }
    }

    private void createDoctor(HttpServletRequest req) throws Exception {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String email    = req.getParameter("email");
        String fullName = req.getParameter("fullName");
        String phone    = req.getParameter("phone");

        if (userDAO.existsByUsername(username))
            throw new Exception("Tên đăng nhập đã tồn tại: " + username);
        if (userDAO.existsByEmail(email))
            throw new Exception("Email đã được sử dụng: " + email);

        User user = new User();
        user.setUsername(username.trim());
        user.setPassword(password);
        user.setEmail(email.trim());
        user.setFullName(fullName.trim());
        user.setPhone(phone);
        user.setRole(User.Role.DOCTOR);
        user.setActive(true);
        int userId = userDAO.insert(user);

        DoctorProfile dp = new DoctorProfile();
        dp.setUserId(userId);
        dp.setSpecialization(req.getParameter("specialization"));
        dp.setBio(req.getParameter("bio"));
        dp.setExperienceYears(parseInt(req.getParameter("experienceYears"), 0));
        dp.setConsultationFee(parseBigDecimal(req.getParameter("consultationFee"), BigDecimal.valueOf(200000)));
        doctorDAO.insert(dp);
    }

    private void updateDoctor(HttpServletRequest req) throws Exception {
        int userId = Integer.parseInt(req.getParameter("userId"));
        User user = userDAO.findById(userId);
        if (user == null) throw new Exception("Không tìm thấy bác sĩ.");

        user.setEmail(req.getParameter("email"));
        user.setFullName(req.getParameter("fullName"));
        user.setPhone(req.getParameter("phone"));
        userDAO.update(user);

        // Update password if provided
        String newPass = req.getParameter("newPassword");
        if (newPass != null && !newPass.isEmpty()) {
            userDAO.updatePassword(userId, newPass);
        }

        DoctorProfile dp = doctorDAO.findByUserId(userId);
        if (dp == null) { dp = new DoctorProfile(); dp.setUserId(userId); }
        dp.setSpecialization(req.getParameter("specialization"));
        dp.setBio(req.getParameter("bio"));
        dp.setExperienceYears(parseInt(req.getParameter("experienceYears"), 0));
        dp.setConsultationFee(parseBigDecimal(req.getParameter("consultationFee"), BigDecimal.valueOf(200000)));
        if (dp.getId() == 0) doctorDAO.insert(dp); else doctorDAO.update(dp);
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }

    private BigDecimal parseBigDecimal(String s, BigDecimal def) {
        try { return new BigDecimal(s); } catch (Exception e) { return def; }
    }
}
