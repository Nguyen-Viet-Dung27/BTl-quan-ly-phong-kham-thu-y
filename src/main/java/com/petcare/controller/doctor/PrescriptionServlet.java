package com.petcare.controller.doctor;

import com.petcare.dao.MedicalRecordDAO;
import com.petcare.dao.PrescriptionDAO;
import com.petcare.model.*;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class PrescriptionServlet extends HttpServlet {

    private final PrescriptionDAO prescDAO = new PrescriptionDAO();
    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            String mrIdStr = req.getParameter("mrId");
            if (mrIdStr != null) {
                int mrId = Integer.parseInt(mrIdStr);
                MedicalRecord mr = mrDAO.findById(mrId);
                List<Prescription> presc = prescDAO.findByMedicalRecord(mrId);
                req.setAttribute("record", mr);
                req.setAttribute("prescriptions", presc);
            }
            req.getRequestDispatcher("/WEB-INF/views/doctor/prescriptions.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("delete".equals(action)) {
                prescDAO.delete(Integer.parseInt(req.getParameter("id")));
            }
            String mrId = req.getParameter("mrId");
            resp.sendRedirect(req.getContextPath() + "/doctor/prescriptions" + (mrId != null ? "?mrId=" + mrId : ""));
        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
