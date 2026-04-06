package com.petcare.controller.admin;

import com.petcare.dao.DoctorDAO;
import com.petcare.dao.DoctorScheduleDAO;
import com.petcare.model.DoctorProfile;
import com.petcare.model.DoctorSchedule;


import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalTime;
import java.util.List;

public class AdminScheduleServlet extends HttpServlet {

    private final DoctorScheduleDAO scheduleDAO = new DoctorScheduleDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            List<DoctorProfile> doctors = doctorDAO.findAllActive();
            req.setAttribute("doctors", doctors);
            String doctorIdStr = req.getParameter("doctorId");
            if (doctorIdStr != null) {
                int doctorId = Integer.parseInt(doctorIdStr);
                List<DoctorSchedule> schedules = scheduleDAO.findByDoctor(doctorId);
                req.setAttribute("schedules", schedules);
                req.setAttribute("selectedDoctorId", doctorId);
            }
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/admin/schedules.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("create".equals(action)) {
                DoctorSchedule ds = new DoctorSchedule();
                ds.setDoctorId(Integer.parseInt(req.getParameter("doctorId")));
                ds.setDayOfWeek(DoctorSchedule.DayOfWeek.valueOf(req.getParameter("dayOfWeek")));
                ds.setStartTime(LocalTime.parse(req.getParameter("startTime")));
                ds.setEndTime(LocalTime.parse(req.getParameter("endTime")));
                ds.setAvailable(true);
                scheduleDAO.insert(ds);
                req.getSession().setAttribute("success", "Đã thêm lịch làm việc!");
            } else if ("delete".equals(action)) {
                scheduleDAO.delete(Integer.parseInt(req.getParameter("id")));
                req.getSession().setAttribute("success", "Đã xóa lịch làm việc!");
            } else if ("toggle".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                boolean current = Boolean.parseBoolean(req.getParameter("current"));
                scheduleDAO.updateAvailability(id, !current);
                req.getSession().setAttribute("success", "Đã cập nhật trạng thái!");
            }
            String doctorId = req.getParameter("doctorId");
            resp.sendRedirect(req.getContextPath() + "/admin/schedules" + (doctorId != null ? "?doctorId=" + doctorId : ""));
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
