package com.petcare.controller.doctor;

import com.petcare.dao.DoctorScheduleDAO;
import com.petcare.model.DoctorSchedule;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalTime;
import java.util.List;

public class DoctorScheduleServlet extends HttpServlet {

    private final DoctorScheduleDAO schedDAO = new DoctorScheduleDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        try {
            List<DoctorSchedule> schedules = schedDAO.findByDoctor(doctor.getId());
            req.setAttribute("schedules", schedules);
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/doctor/schedule.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            if ("create".equals(action)) {
                DoctorSchedule ds = new DoctorSchedule();
                ds.setDoctorId(doctor.getId());
                ds.setDayOfWeek(DoctorSchedule.DayOfWeek.valueOf(req.getParameter("dayOfWeek")));
                ds.setStartTime(LocalTime.parse(req.getParameter("startTime")));
                ds.setEndTime(LocalTime.parse(req.getParameter("endTime")));
                ds.setAvailable(true);
                schedDAO.insert(ds);
                req.getSession().setAttribute("success", "Đã thêm lịch làm việc!");
            } else if ("toggle".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                boolean cur = Boolean.parseBoolean(req.getParameter("current"));
                schedDAO.updateAvailability(id, !cur);
                req.getSession().setAttribute("success", "Đã cập nhật trạng thái!");
            } else if ("delete".equals(action)) {
                schedDAO.delete(Integer.parseInt(req.getParameter("id")));
                req.getSession().setAttribute("success", "Đã xóa lịch làm việc!");
            }
            resp.sendRedirect(req.getContextPath() + "/doctor/schedule");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
