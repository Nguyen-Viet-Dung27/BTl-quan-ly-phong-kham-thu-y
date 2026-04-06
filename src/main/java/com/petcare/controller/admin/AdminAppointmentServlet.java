package com.petcare.controller.admin;

import com.petcare.dao.AppointmentDAO;
import com.petcare.dao.InvoiceDAO;
import com.petcare.dao.NotificationDAO;
import com.petcare.dao.PrescriptionDAO;
import com.petcare.dao.MedicalRecordDAO;
import com.petcare.dao.DoctorDAO;
import com.petcare.model.*;
import com.petcare.util.PaginationUtil;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;

public class AdminAppointmentServlet extends HttpServlet {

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
        try {
            int page = PaginationUtil.parsePage(req.getParameter("page"));
            int total = apptDAO.countAll();
            PaginationUtil pagination = new PaginationUtil(page, PAGE_SIZE, total);
            List<Appointment> appointments = apptDAO.findPaginated(pagination.getOffset(), PAGE_SIZE);
            req.setAttribute("appointments", appointments);
            req.setAttribute("pagination", pagination);

            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/admin/appointments.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            if ("complete".equals(action)) {
                apptDAO.updateStatus(id, Appointment.Status.COMPLETED);
                autoCreateInvoice(id);
                req.getSession().setAttribute("success", "Đã hoàn thành lịch hẹn và tạo hóa đơn tự động.");
            } else if ("cancel".equals(action)) {
                apptDAO.updateStatus(id, Appointment.Status.CANCELLED);
                // Notify customer
                Appointment a = apptDAO.findById(id);
                if (a != null) {
                    Notification n = new Notification(a.getCustomerId(), "Lịch khám đã bị hủy",
                        "Lịch khám của " + a.getPetName() + " đã bị hủy bởi quản trị viên.",
                        Notification.Type.APPOINTMENT, "/customer/appointments");
                    notifDAO.insert(n);
                }
                req.getSession().setAttribute("success", "Đã hủy lịch hẹn.");
            } else if ("delete".equals(action)) {
                apptDAO.delete(id);
                req.getSession().setAttribute("success", "Đã xóa lịch hẹn.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/appointments");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private void autoCreateInvoice(int appointmentId) throws Exception {
        // Check if invoice already exists
        if (invoiceDAO.findByAppointmentId(appointmentId) != null) return;

        Appointment appt = apptDAO.findById(appointmentId);
        if (appt == null) return;

        DoctorProfile dp = doctorDAO.findByUserId(appt.getDoctorId());
        BigDecimal fee = dp != null ? dp.getConsultationFee() : BigDecimal.valueOf(200000);

        // Get prescriptions if medical record exists
        MedicalRecord mr = mrDAO.findByAppointmentId(appointmentId);
        List<Prescription> prescriptions = null;
        if (mr != null) prescriptions = prescDAO.findByMedicalRecord(mr.getId());

        Invoice invoice = invoiceDAO.createFromAppointment(
            appointmentId, appt.getCustomerId(), fee,
            appt.getDoctorName(), prescriptions);

        // Notify customer
        Notification n = new Notification(appt.getCustomerId(), "Hóa đơn mới",
            String.format("Hóa đơn #%d cho %s: %,.0fđ - Vui lòng thanh toán.",
                invoice.getId(), appt.getPetName(), invoice.getTotal().doubleValue()),
            Notification.Type.INVOICE, "/customer/invoices");
        notifDAO.insert(n);
    }
}
