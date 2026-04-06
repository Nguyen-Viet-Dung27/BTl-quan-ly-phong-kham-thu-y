package com.petcare.controller.customer;

import com.petcare.dao.*;
import com.petcare.model.*;
import com.petcare.util.DiagnosisEngine;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class CustomerDashboardServlet extends HttpServlet {

    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final PetDAO petDAO = new PetDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();
    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User customer = (User) req.getSession().getAttribute("loggedUser");
        try {
            List<Appointment> appointments = apptDAO.findByCustomer(customer.getId());
            List<Pet> pets = petDAO.findByOwner(customer.getId());
            List<Invoice> invoices = invoiceDAO.findByCustomer(customer.getId());
            List<Notification> notifications = notifDAO.findByUser(customer.getId());

            long waiting = appointments.stream().filter(a -> a.getStatus() == Appointment.Status.WAITING).count();
            long pendingPay = invoices.stream().filter(i -> i.getStatus() == Invoice.Status.PENDING).count();

            req.setAttribute("appointments", appointments.stream().limit(5).collect(java.util.stream.Collectors.toList()));
            req.setAttribute("pets", pets);
            req.setAttribute("invoices", invoices.stream().limit(5).collect(java.util.stream.Collectors.toList()));
            req.setAttribute("notifications", notifications.stream().filter(n -> !n.isRead()).limit(5).collect(java.util.stream.Collectors.toList()));
            req.setAttribute("countWaiting", waiting);
            req.setAttribute("countPendingPay", pendingPay);
            req.setAttribute("loyaltyPoints", customer.getLoyaltyPoints());
            req.setAttribute("unreadCount", notifDAO.countUnread(customer.getId()));

            // Reminders
            List<Appointment> reminders = apptDAO.findUpcomingWithin24Hours(customer.getId(), false);
            req.setAttribute("reminders", reminders);

            // AI suggestions from medical history
            List<MedicalRecord> history = mrDAO.findByCustomer(customer.getId());
            if (!pets.isEmpty()) {
                List<String> suggestions = DiagnosisEngine.analyzeMedicalHistory(history, pets.get(0));
                req.setAttribute("aiSuggestions", suggestions);
            }

            req.getRequestDispatcher("/WEB-INF/views/customer/dashboard.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }
}
