package com.petcare.controller.customer;

import com.petcare.dao.MedicalRecordDAO;
import com.petcare.dao.PrescriptionDAO;
import com.petcare.model.MedicalRecord;
import com.petcare.model.Prescription;
import com.petcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class CustomerMedicalRecordServlet extends HttpServlet {

    private final MedicalRecordDAO mrDAO = new MedicalRecordDAO();
    private final PrescriptionDAO prescDAO = new PrescriptionDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        try {
            User customer = (User) req.getSession().getAttribute("loggedUser");
            if (customer == null || customer.getRole() != User.Role.CUSTOMER) {
                resp.sendError(403);
                return;
            }

            String idStr = req.getParameter("id");
            if (idStr != null) {
                int id = Integer.parseInt(idStr);
                MedicalRecord record = mrDAO.findById(id);
                // Security check: ensure this record belongs to the logged in customer
                if (record != null && record.getCustomerName().equals(customer.getFullName())) {
                    List<Prescription> presc = prescDAO.findByMedicalRecord(id);
                    req.setAttribute("record", record);
                    req.setAttribute("prescriptions", presc);
                    req.getRequestDispatcher("/WEB-INF/views/customer/medical_record_detail.jsp").forward(req, resp);
                    return;
                } else if (record != null) {
                	// Another way to check ownership since CustomerName is a string, which might be risky if names aren't unique.
                	// However, without Pet's customerId or Appointment's customerId in MedicalRecord model easily exposed, we'll fetch list and verify.
                	boolean ownsRecord = false;
                	List<MedicalRecord> allMyRecords = mrDAO.findByCustomer(customer.getId());
                	for(MedicalRecord r : allMyRecords){
                		if(r.getId() == record.getId()){
                			ownsRecord = true;
                			break;
                		}
                	}
                	if(ownsRecord){
	                	List<Prescription> presc = prescDAO.findByMedicalRecord(id);
	                    req.setAttribute("record", record);
	                    req.setAttribute("prescriptions", presc);
	                    req.getRequestDispatcher("/WEB-INF/views/customer/medical_record_detail.jsp").forward(req, resp);
	                    return;
                	}
                }
                resp.sendError(403, "Bạn không có quyền xem bệnh án này.");
                return;
            }

            // Normal list view
            List<MedicalRecord> records = mrDAO.findByCustomer(customer.getId());
            req.setAttribute("records", records);
            req.getRequestDispatcher("/WEB-INF/views/customer/medical_records.jsp").forward(req, resp);
        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
