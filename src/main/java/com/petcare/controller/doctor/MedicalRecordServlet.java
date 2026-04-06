package com.petcare.controller.doctor;

import com.petcare.dao.*;
import com.petcare.model.*;
import com.petcare.util.DiagnosisEngine;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public class MedicalRecordServlet extends HttpServlet {

    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final PrescriptionDAO prescDAO = new PrescriptionDAO();
    private final MedicineDAO medDAO = new MedicineDAO();
    private final NotificationDAO notifDAO = new NotificationDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User doctor = (User) req.getSession().getAttribute("loggedUser");
        String action = req.getParameter("action");
        try {
            if ("new".equals(action)) {
                int apptId = Integer.parseInt(req.getParameter("appointmentId"));
                Appointment appt = apptDAO.findById(apptId);
                req.setAttribute("appointment", appt);
                req.setAttribute("medicines", medDAO.findAll());
                // AI suggestions from any symptoms
                if (appt != null && appt.getReason() != null) {
                    List<String> diagnoses = DiagnosisEngine.diagnose(appt.getReason());
                    req.setAttribute("aiDiagnoses", diagnoses);
                    req.setAttribute("aiServices", DiagnosisEngine.getAllRecommendedServices(diagnoses));
                }
                req.getRequestDispatcher("/WEB-INF/views/doctor/medical_record_form.jsp").forward(req, resp);
                return;
            }
            if ("view".equals(action)) {
                String idParam = req.getParameter("id");
                String apptIdParam = req.getParameter("appointmentId");
                MedicalRecord mr = null;
                
                if (idParam != null && !idParam.isEmpty()) {
                    mr = mrDAO.findById(Integer.parseInt(idParam));
                } else if (apptIdParam != null && !apptIdParam.isEmpty()) {
                    mr = mrDAO.findByAppointmentId(Integer.parseInt(apptIdParam));
                }
                
                if (mr == null) throw new ServletException("Không tìm thấy bệnh án hợp lệ.");
                
                List<Prescription> presc = prescDAO.findByMedicalRecord(mr.getId());
                req.setAttribute("record", mr);
                req.setAttribute("prescriptions", presc);
                req.getRequestDispatcher("/WEB-INF/views/doctor/medical_record_detail.jsp").forward(req, resp);
                return;
            }
            List<MedicalRecord> records = mrDAO.findByDoctor(doctor.getId());
            req.setAttribute("records", records);
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/doctor/medical_records.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            MedicalRecord mr = new MedicalRecord();
            mr.setAppointmentId(apptId);
            mr.setDiagnosis(req.getParameter("diagnosis"));
            mr.setSymptoms(req.getParameter("symptoms"));
            mr.setTreatment(req.getParameter("treatment"));
            String followUp = req.getParameter("followUpDate");
            if (followUp != null && !followUp.isEmpty()) mr.setFollowUpDate(LocalDate.parse(followUp));
            String weight = req.getParameter("weight");
            if (weight != null && !weight.isEmpty()) mr.setWeight(new BigDecimal(weight));
            String temp = req.getParameter("temperature");
            if (temp != null && !temp.isEmpty()) mr.setTemperature(new BigDecimal(temp));
            mr.setNotes(req.getParameter("notes"));
            int mrId = mrDAO.insert(mr);

            // Save prescriptions
            String[] medIds  = req.getParameterValues("medicineId");
            String[] qtys    = req.getParameterValues("quantity");
            String[] dosages = req.getParameterValues("dosage");
            if (medIds != null) {
                for (int i = 0; i < medIds.length; i++) {
                    if (medIds[i] == null || medIds[i].isEmpty()) continue;
                    Prescription p = new Prescription();
                    p.setMedicalRecordId(mrId);
                    p.setMedicineId(Integer.parseInt(medIds[i]));
                    p.setQuantity(parseInt(qtys != null && qtys.length > i ? qtys[i] : "1", 1));
                    p.setDosage(dosages != null && dosages.length > i ? dosages[i] : "");
                    prescDAO.insert(p);
                }
            }

            // Notify customer about the diagnosis
            Appointment appt = apptDAO.findById(apptId);
            if (appt != null) {
                Notification n = new Notification(appt.getCustomerId(), "Kết quả khám bệnh",
                    "Chuẩn đoán cho " + appt.getPetName() + ": " + mr.getDiagnosis(),
                    Notification.Type.APPOINTMENT, "/customer/appointments");
                notifDAO.insert(n);

                // AI suggestion notification
                List<String> suggestions = DiagnosisEngine.diagnose(mr.getSymptoms() != null ? mr.getSymptoms() : "");
                if (!suggestions.isEmpty()) {
                    Notification aiN = new Notification(appt.getCustomerId(), "🤖 Gợi ý chăm sóc",
                        "Dựa vào chẩn đoán, hệ thống gợi ý: " + String.join(", ", DiagnosisEngine.getAllRecommendedServices(suggestions)),
                        Notification.Type.AI_SUGGESTION, "/customer/appointments");
                    notifDAO.insert(aiN);
                }
            }

            req.getSession().setAttribute("success", "Đã lưu bệnh án thành công!");
            resp.sendRedirect(req.getContextPath() + "/doctor/medical-records");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s); } catch (Exception e) { return def; }
    }
}
