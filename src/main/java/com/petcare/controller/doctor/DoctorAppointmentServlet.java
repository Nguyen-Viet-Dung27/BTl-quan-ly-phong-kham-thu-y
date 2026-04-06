package com.petcare.controller.doctor;

import com.petcare.dao.*;
import com.petcare.model.*;
import com.petcare.util.PaginationUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class DoctorAppointmentServlet extends HttpServlet {

    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final PrescriptionDAO prescDAO = new PrescriptionDAO();
    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();
    private static final int PAGE_SIZE = 10;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        try {
            int page = PaginationUtil.parsePage(req.getParameter("page"));
            int total = apptDAO.countByDoctor(doctor.getId());
            PaginationUtil pagination = new PaginationUtil(page, PAGE_SIZE, total);
            List<Appointment> appointments = apptDAO.findByDoctorPaginated(doctor.getId(), pagination.getOffset(), PAGE_SIZE);
            req.setAttribute("appointments", appointments);
            req.setAttribute("pagination", pagination);

            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/doctor/appointments.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = apptDAO.findById(apptId);

            if ("accept".equals(action)) {
                apptDAO.updateStatus(apptId, Appointment.Status.IN_PROGRESS);
                if (appt != null) {
                    Notification n = new Notification(appt.getCustomerId(), "Bác sĩ đã nhận lịch",
                        "BS. " + doctor.getFullName() + " đã nhận lịch khám của " + appt.getPetName(),
                        Notification.Type.APPOINTMENT, "/customer/appointments");
                    notifDAO.insert(n);
                }
                req.getSession().setAttribute("success", "Đã nhận lịch khám thành công!");
            } else if ("complete".equals(action)) {
                MedicalRecord mr = mrDAO.findByAppointmentId(apptId);
                if (mr == null) {
                    throw new Exception("Bác sĩ phải lập bệnh án trước khi hoàn thành ca khám.");
                }
                apptDAO.updateStatus(apptId, Appointment.Status.COMPLETED);
                
                // TODO: Generate PDF and link to notification
                Notification nPDF = new Notification(appt.getCustomerId(), "Bệnh án hoàn thành",
                        "Bệnh án của " + appt.getPetName() + " đã có kết quả. File PDF đính kèm.",
                        Notification.Type.SYSTEM, "/export-pdf?recordId=" + mr.getId());
                notifDAO.insert(nPDF);
                
                autoCreateInvoice(apptId, doctor.getId());
                req.getSession().setAttribute("success", "Hoàn thành khám và đã gửi bệnh án PDF cho khách hàng!");
            } else if ("cancel".equals(action)) {
                apptDAO.updateStatus(apptId, Appointment.Status.CANCELLED);
                req.getSession().setAttribute("success", "Đã hủy lịch khám.");
            }
            resp.sendRedirect(req.getContextPath() + "/doctor/appointments");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private void autoCreateInvoice(int appointmentId, int doctorId) throws Exception {
        if (invoiceDAO.findByAppointmentId(appointmentId) != null) return;
        Appointment appt = apptDAO.findById(appointmentId);
        if (appt == null) return;
        DoctorProfile dp = doctorDAO.findByUserId(doctorId);
        java.math.BigDecimal fee = dp != null ? dp.getConsultationFee() : java.math.BigDecimal.valueOf(200000);
        String doctorName = dp != null ? dp.getFullName() : appt.getDoctorName();
        MedicalRecord mr = mrDAO.findByAppointmentId(appointmentId);
        List<Prescription> presc = null;
        if (mr != null) presc = prescDAO.findByMedicalRecord(mr.getId());
        Invoice inv = invoiceDAO.createFromAppointment(appointmentId, appt.getCustomerId(), fee, doctorName, presc);
        if (inv != null) {
            Notification n = new Notification(appt.getCustomerId(), "Hóa đơn mới #" + inv.getId(),
                String.format("Hóa đơn khám %s: %,.0fđ", appt.getPetName(), inv.getTotal().doubleValue()),
                Notification.Type.INVOICE, "/customer/invoices");
            notifDAO.insert(n);
        }
    }
}
