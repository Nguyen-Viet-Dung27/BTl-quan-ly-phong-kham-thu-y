package com.petcare.controller;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;
import com.petcare.dao.*;
import com.petcare.model.*;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.OutputStream;
import java.time.format.DateTimeFormatter;
import java.util.List;

public class ExportPDFServlet extends HttpServlet {

    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final AppointmentDAO apptDAO = new AppointmentDAO();
    private final PrescriptionDAO prescDAO = new PrescriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("recordId");
        if (idStr == null) {
            resp.sendError(400, "Missing recordId parameter");
            return;
        }
        
        try {
            int recordId = Integer.parseInt(idStr);
            MedicalRecord mr = mrDAO.findById(recordId);
            if (mr == null) {
                resp.sendError(404, "Medical Record not found");
                return;
            }
            
            Appointment appt = apptDAO.findById(mr.getAppointmentId());
            if (appt == null) {
                resp.sendError(404, "Appointment not found");
                return;
            }
            
            List<Prescription> prescriptions = prescDAO.findByMedicalRecord(recordId);

            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition", "attachment; filename=\"medical_record_" + recordId + ".pdf\"");

            Document document = new Document();
            OutputStream out = resp.getOutputStream();
            PdfWriter.getInstance(document, out);
            
            document.open();
            
            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, BaseColor.BLUE);
            Font headerFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12);
            Font normalFont = FontFactory.getFont(FontFactory.HELVETICA, 12);
            
            Paragraph title = new Paragraph("PETCARE - KET QUA BENH AN", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            title.setSpacingAfter(20);
            document.add(title);
            
            document.add(new Paragraph("Ma ho so (Record ID): " + mr.getId(), headerFont));
            document.add(new Paragraph("Ngay kham (Date): " + mr.getCreatedAt().format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm")), normalFont));
            document.add(new Paragraph("Bac si (Doctor): " + appt.getDoctorName(), normalFont));
            document.add(new Paragraph("Thu cung (Pet): " + appt.getPetName(), normalFont));
            document.add(Chunk.NEWLINE);
            
            document.add(new Paragraph("Trieu chung (Symptoms):", headerFont));
            document.add(new Paragraph(mr.getSymptoms() != null ? mr.getSymptoms() : "Khong co", normalFont));
            document.add(Chunk.NEWLINE);
            
            document.add(new Paragraph("Chuan doan (Diagnosis):", headerFont));
            document.add(new Paragraph(mr.getDiagnosis() != null ? mr.getDiagnosis() : "Khong co", normalFont));
            document.add(Chunk.NEWLINE);
            
            document.add(new Paragraph("Ket luan / Ghi chu (Notes):", headerFont));
            document.add(new Paragraph(mr.getNotes() != null ? mr.getNotes() : "Khong co", normalFont));
            document.add(Chunk.NEWLINE);
            
            document.add(new Paragraph("Don thuoc (Prescriptions):", headerFont));
            if (prescriptions == null || prescriptions.isEmpty()) {
                document.add(new Paragraph("Khong co", normalFont));
            } else {
                for (Prescription p : prescriptions) {
                    document.add(new Paragraph("- Thuoc ID " + p.getMedicineId() + ", SL: " + p.getQuantity() + " " + p.getDosage(), normalFont));
                }
            }
            
            document.close();
            out.flush();
            out.close();

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(500, "Error generating PDF");
        }
    }
}
