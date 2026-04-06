package com.petcare.controller.customer;

import com.petcare.dao.*;
import com.petcare.model.*;
import com.petcare.util.EmailUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

public class CustomerAppointmentServlet extends HttpServlet {

    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final PetDAO petDAO = new PetDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();

    private static final DateTimeFormatter FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User customer = (User) req.getSession().getAttribute("loggedUser");
        try {
            List<Appointment> appointments = apptDAO.findByCustomer(customer.getId());
            List<Pet> pets = petDAO.findByOwner(customer.getId());
            List<DoctorProfile> doctors = doctorDAO.findAllActive();

            req.setAttribute("appointments", appointments);
            req.setAttribute("pets", pets);
            req.setAttribute("doctors", doctors);

            String msg = (String) req.getSession().getAttribute("success");
            String err = (String) req.getSession().getAttribute("error");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            if (err != null) { req.setAttribute("error", err); req.getSession().removeAttribute("error"); }
            req.getRequestDispatcher("/WEB-INF/views/customer/appointments.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User customer = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            if ("book".equals(action)) {
                bookAppointment(req, customer);
                req.getSession().setAttribute("success", "Đặt lịch thành công! Chờ bác sĩ xác nhận.");
            } else if ("cancel".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                Appointment a = apptDAO.findById(id);
                if (a != null && a.getCustomerId() == customer.getId()) {
                    apptDAO.updateStatus(id, Appointment.Status.CANCELLED);
                    req.getSession().setAttribute("success", "Đã hủy lịch hẹn.");
                } else {
                    req.getSession().setAttribute("error", "Không thể hủy lịch này.");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/customer/appointments");
        } catch (Exception e) {
            req.getSession().setAttribute("error", e.getMessage());
            resp.sendRedirect(req.getContextPath() + "/customer/appointments");
        }
    }

    private void bookAppointment(HttpServletRequest req, User customer) throws Exception {
        int petId    = Integer.parseInt(req.getParameter("petId"));
        int doctorId = Integer.parseInt(req.getParameter("doctorId"));
        String dateTimeStr = req.getParameter("appointmentDate");
        String reason = req.getParameter("reason");

        if (dateTimeStr == null || dateTimeStr.isEmpty())
            throw new Exception("Vui lòng chọn ngày giờ khám.");

        LocalDateTime dateTime = LocalDateTime.parse(dateTimeStr, FMT);

        // Backend time validation: must be in the future
        if (!dateTime.isAfter(LocalDateTime.now()))
            throw new Exception("Ngày giờ khám phải trong tương lai.");

        // Check conflict
        if (apptDAO.hasTimeConflict(doctorId, dateTime, 0))
            throw new Exception("Bác sĩ đã có lịch vào thời điểm này. Vui lòng chọn giờ khác.");

        Appointment a = new Appointment();
        a.setPetId(petId);
        a.setDoctorId(doctorId);
        a.setCustomerId(customer.getId());
        a.setAppointmentDate(dateTime);
        a.setTimeSlot(dateTime.toLocalTime().toString().substring(0, 5));
        a.setStatus(Appointment.Status.WAITING);
        a.setReason(reason);
        apptDAO.insert(a);

        // Notify doctor
        Notification doctorNotif = new Notification(doctorId, "Lịch khám mới",
            customer.getFullName() + " đã đặt lịch khám lúc " + dateTimeStr,
            Notification.Type.APPOINTMENT, "/doctor/appointments");
        notifDAO.insert(doctorNotif);

        // Send email (mock)
        Pet pet = petDAO.findById(petId);
        String petName = pet != null ? pet.getName() : "thú cưng";
        DoctorProfile dp = doctorDAO.findByUserId(doctorId);
        String docName = dp != null ? dp.getFullName() : "Bác sĩ";
        EmailUtil.sendEmail(customer.getEmail(), "Xác nhận đặt lịch - PetCare",
            EmailUtil.buildAppointmentConfirmationEmail(customer.getFullName(), petName, docName, dateTimeStr));
    }
}
