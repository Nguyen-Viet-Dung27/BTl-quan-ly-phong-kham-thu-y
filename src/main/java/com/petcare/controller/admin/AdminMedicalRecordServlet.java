package com.petcare.controller.admin;

import com.petcare.dao.MedicalRecordDAO;
import com.petcare.dao.PrescriptionDAO;
import com.petcare.model.MedicalRecord;
import com.petcare.model.Prescription;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public class AdminMedicalRecordServlet extends HttpServlet {

    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final PrescriptionDAO prescDAO = new PrescriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("view".equals(action) || "edit".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                MedicalRecord mr = mrDAO.findById(id);
                List<Prescription> presc = prescDAO.findByMedicalRecord(id);
                req.setAttribute("record", mr);
                req.setAttribute("prescriptions", presc);
                if ("edit".equals(action)) {
                    req.getRequestDispatcher("/WEB-INF/views/admin/medical_record_edit.jsp").forward(req, resp);
                } else {
                    req.getRequestDispatcher("/WEB-INF/views/doctor/medical_record_detail.jsp").forward(req, resp);
                }
                return;
            }

            // List all records
            List<MedicalRecord> records = mrDAO.findAll(); // Requires findAll() in MedicalRecordDAO
            req.setAttribute("records", records);
            String msg = (String) req.getSession().getAttribute("success");
            if (msg != null) { req.setAttribute("success", msg); req.getSession().removeAttribute("success"); }
            req.getRequestDispatcher("/WEB-INF/views/admin/medical_records.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        try {
            String action = req.getParameter("action");
            if ("update".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                MedicalRecord mr = mrDAO.findById(id);
                if (mr != null) {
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
                    mrDAO.update(mr);
                    req.getSession().setAttribute("success", "Cập nhật bệnh án thành công!");
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/medical-records");
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
