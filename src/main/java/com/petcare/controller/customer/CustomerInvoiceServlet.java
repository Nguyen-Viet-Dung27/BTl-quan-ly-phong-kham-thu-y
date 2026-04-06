package com.petcare.controller.customer;

import com.petcare.dao.InvoiceDAO;
import com.petcare.model.*;

import javax.servlet.ServletException;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

public class CustomerInvoiceServlet extends HttpServlet {

    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        User customer = (User) req.getSession().getAttribute("loggedUser");
        try {
            String idStr = req.getParameter("id");
            if (idStr != null) {
                Invoice inv = invoiceDAO.findById(Integer.parseInt(idStr));
                if (inv != null && inv.getCustomerId() == customer.getId()) {
                    req.setAttribute("invoice", inv);
                    req.getRequestDispatcher("/WEB-INF/views/common/invoice_detail.jsp").forward(req, resp);
                    return;
                }
            }
            List<Invoice> invoices = invoiceDAO.findByCustomer(customer.getId());
            req.setAttribute("invoices", invoices);
            req.getRequestDispatcher("/WEB-INF/views/customer/invoices.jsp").forward(req, resp);
        } catch (Exception e) { throw new ServletException(e); }
    }
}
