package com.petcare.controller.doctor;

import com.petcare.dao.*;
import com.petcare.model.*;


import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class DoctorDashboardServlet extends HttpServlet {

    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();


    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        try {
            List<Appointment> upcoming = apptDAO.findByDoctor(doctor.getId());
            long waiting = upcoming.stream().filter(a -> a.getStatus() == Appointment.Status.WAITING).count();
            long inProgress = upcoming.stream().filter(a -> a.getStatus() == Appointment.Status.IN_PROGRESS).count();
            long completed = upcoming.stream().filter(a -> a.getStatus() == Appointment.Status.COMPLETED).count();

            req.setAttribute("appointments", upcoming);
            req.setAttribute("countWaiting", waiting);
            req.setAttribute("countInProgress", inProgress);
            req.setAttribute("countCompleted", completed);
            req.setAttribute("recentRecords", mrDAO.findByDoctor(doctor.getId()).stream().limit(5).collect(java.util.stream.Collectors.toList()));
            req.setAttribute("unreadCount", notifDAO.countUnread(doctor.getId()));

            List<Appointment> reminders = apptDAO.findUpcomingWithin24Hours(doctor.getId(), true);
            req.setAttribute("reminders", reminders);

            req.getRequestDispatcher("/WEB-INF/views/doctor/dashboard.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }
}
